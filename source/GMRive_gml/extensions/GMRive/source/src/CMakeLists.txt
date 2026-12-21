set(SRC_DIR ${CMAKE_CURRENT_LIST_DIR})

# GameMaker iOS integration (optional)
set(EXT_GM_XCODEPROJ_OVERRIDE "" CACHE STRING "" FORCE)
set(EXT_GM_APP_TARGET_OVERRIDE "" CACHE STRING "" FORCE)
set(EXT_PUBLIC_HEADERS_IOS
    "${CMAKE_SOURCE_DIR}/src/ios/${PROJECT_NAME}_ios.h;${CMAKE_SOURCE_DIR}/code_gen/ios/${PROJECT_NAME}Internal_ios.h"
    CACHE STRING "Semicolon-separated list of public headers to embed in the iOS xcframework")

file(GLOB TARGET_SRCS CONFIGURE_DEPENDS "${SRC_DIR}/native/*.cpp" "${SRC_DIR}/core/*.cpp")
if(WIN32)
  file(GLOB _DRAW CONFIGURE_DEPENDS "${SRC_DIR}/draw/win/*.cpp")
elseif(APPLE)
  file(GLOB _DRAW CONFIGURE_DEPENDS "${SRC_DIR}/draw/apple/*.mm")
else()
  file(GLOB _DRAW CONFIGURE_DEPENDS "${SRC_DIR}/draw/gl/*.cpp")
endif()
list(APPEND TARGET_SRCS ${_DRAW})
if(APPLE AND CMAKE_OSX_SYSROOT MATCHES "iphone")
  file(GLOB _IOS_SRCS CONFIGURE_DEPENDS "${SRC_DIR}/ios/*.mm")
  list(APPEND TARGET_SRCS ${_IOS_SRCS})
endif()
target_sources(${PROJECT_NAME} PRIVATE ${TARGET_SRCS})
target_include_directories(${PROJECT_NAME} PRIVATE "${SRC_DIR}" "${SRC_DIR}/native" "${SRC_DIR}/core" "${CMAKE_SOURCE_DIR}/code_gen/native" "${CMAKE_SOURCE_DIR}/code_gen/core")
target_compile_definitions(${PROJECT_NAME} PRIVATE GMRIVE_RUNTIME="0.1.998")
if(MSVC)
  # no folder of this computer in the library
  target_compile_options(${PROJECT_NAME} PRIVATE /O2 /Gy /bigobj /Zc:__cplusplus /wd4100 /wd4127 /wd4201 /wd4244 /wd4245 /wd4267 /wd4324 /wd4458 /experimental:deterministic /pathmap:${CMAKE_SOURCE_DIR}=.)
  target_link_options(${PROJECT_NAME} PRIVATE /OPT:REF /OPT:ICF /DEBUG:NONE)
else()
  target_compile_options(${PROJECT_NAME} PRIVATE "-ffile-prefix-map=${CMAKE_SOURCE_DIR}=." -ffunction-sections -fdata-sections -fvisibility-inlines-hidden)
endif()

# only the functions that GameMaker calls can be seen from outside
if(ANDROID OR (UNIX AND NOT APPLE))
  target_link_options(${PROJECT_NAME} PRIVATE "-Wl,--version-script=${SRC_DIR}/exports.map" "-Wl,--gc-sections" "-Wl,-z,defs" -s)
endif()
if(APPLE AND NOT CMAKE_OSX_SYSROOT MATCHES "iphone")
  file(WRITE "${CMAKE_BINARY_DIR}/rv_exports.txt" "___EXT_NATIVE__*\n")
  target_link_options(${PROJECT_NAME} PRIVATE "-Wl,-exported_symbols_list,${CMAKE_BINARY_DIR}/rv_exports.txt" "-Wl,-dead_strip" "-Wl,-x")
endif()

# Android 15+ devices with 16 KB memory pages (required by Google Play)
if(ANDROID)
  target_link_options(${PROJECT_NAME} PRIVATE "-Wl,-z,max-page-size=16384")
endif()

# iOS links every extension into the game itself: only the Objective-C classes may be seen there, not our copies of libpng, HarfBuzz...
if(APPLE AND CMAKE_OSX_SYSROOT MATCHES "iphone")
  set_target_properties(${PROJECT_NAME} PROPERTIES C_VISIBILITY_PRESET hidden CXX_VISIBILITY_PRESET hidden OBJCXX_VISIBILITY_PRESET default VISIBILITY_INLINES_HIDDEN ON)
  cmake_language(EVAL CODE "cmake_language(DEFER DIRECTORY [[${CMAKE_SOURCE_DIR}]] CALL add_custom_command TARGET ${PROJECT_NAME} POST_BUILD COMMAND bash [[${SRC_DIR}/ios/hide_symbols.sh]] [[$<TARGET_FILE:${PROJECT_NAME}>]] VERBATIM)")
endif()
