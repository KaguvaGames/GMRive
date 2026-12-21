cmake_minimum_required(VERSION 3.18)

# =============================================================================
# third_party: Rive's runtime and renderer, and the libraries that it uses. tools/vendor.sh fetches and trims them, docs/DOWNLOADS.md
# has versions and checksums, LICENSE-THIRD-PARTY.txt the licences. The lists of files and defines are those of Rive's premake files.
#  - OBJECT libraries whose objects go straight into our library (EXT_MAIN_TARGET): static libraries (iOS) do not absorb the static
#    libraries they link.
#  - left out: Lua scripting, sound, Vulkan, WebGPU, Direct3D 12.
# =============================================================================

enable_language(C)
if(APPLE)
  enable_language(OBJCXX)
endif()
add_library(ext_third_party INTERFACE)
set(TP "${CMAKE_CURRENT_LIST_DIR}")
set(RIVE "${TP}/rive")

set(_IOS OFF)
if(APPLE AND CMAKE_OSX_SYSROOT MATCHES "iphone")
  set(_IOS ON)
endif()

# What Rive's headers have to be told: the same for Rive and for our code
set(_RIVE_DEFINES WITH_RIVE_TEXT WITH_RIVE_LAYOUT RIVE_DECODERS RIVE_PNG RIVE_JPEG RIVE_WEBP RIVE_KTX2 _RIVE_INTERNAL_ YOGA_EXPORT= $<$<NOT:$<CONFIG:Debug>>:RELEASE> $<$<NOT:$<CONFIG:Debug>>:NDEBUG>)
if(WIN32)
  list(APPEND _RIVE_DEFINES RIVE_WINDOWS _USE_MATH_DEFINES NOMINMAX _CRT_SECURE_NO_WARNINGS WIN32_LEAN_AND_MEAN)
elseif(ANDROID)
  list(APPEND _RIVE_DEFINES RIVE_ANDROID)
elseif(_IOS)
  # one of them, never both: the simulator can't draw in the way of a real iPhone
  if(CMAKE_OSX_SYSROOT MATCHES "[Ss]imulator")
    list(APPEND _RIVE_DEFINES RIVE_IOS_SIMULATOR)
  else()
    list(APPEND _RIVE_DEFINES RIVE_IOS)
  endif()
elseif(APPLE)
  list(APPEND _RIVE_DEFINES RIVE_MACOSX)
else()
  list(APPEND _RIVE_DEFINES RIVE_LINUX RIVE_DESKTOP_GL)
endif()

set(_HB_DEFINES HB_ONLY_ONE_SHAPER HAVE_OT HB_DISABLE_DEPRECATED HB_NO_BUFFER_SERIALIZE HB_NO_BUFFER_VERIFY HB_NO_BUFFER_MESSAGE HB_NO_FALLBACK_SHAPE
    HB_NO_WIN1256 HB_NO_VERTICAL HB_NO_MATH HB_NO_BASE HB_NO_OT_SHAPE_FRACTIONS HB_NO_OT_SHAPE_FALLBACK HB_NO_LEGACY HB_NO_LAYOUT_COLLECT_GLYPHS
    HB_NO_LAYOUT_RARELY_USED HB_NO_LAYOUT_UNUSED HB_NO_OT_FONT_GLYPH_NAMES HB_NO_HINTING HB_NO_NAME HB_NO_META HB_NO_METRICS HB_NO_SVG HB_NO_AVAR2
    HB_NO_VAR_HVF HB_NO_VAR_COMPOSITES HB_NO_EXTERN_HELPERS HB_NO_SETLOCALE HB_NO_LANGUAGE_LONG HB_NO_MMAP HB_NO_ATEXIT HB_NO_ERRNO HB_NO_GETENV
    HB_NO_OPEN HB_OPTIMIZE_SIZE HB_NO_UCD_UNASSIGNED)
if(APPLE)
  list(APPEND _HB_DEFINES HAVE_CORETEXT)
endif()

function(tp_force target)   # a header in front of every file: Rive gives these libraries other names, so that a game can hold them twice
  foreach(_h ${ARGN})
    if(MSVC)
      target_compile_options(${target} PRIVATE "/FI${RIVE}/dependencies/${_h}")
    else()
      target_compile_options(${target} PRIVATE "SHELL:-include \"${RIVE}/dependencies/${_h}\"")
    endif()
  endforeach()
endfunction()

# ---- Rive
file(GLOB_RECURSE _SRC "${RIVE}/src/*.cpp")
set(_DEC bitmap_decoder bitmap_decoder_thirdparty decode_png decode_jpeg decode_webp decode_ktx2 texture_decoder)
list(TRANSFORM _DEC PREPEND "${RIVE}/decoders/src/")
list(TRANSFORM _DEC APPEND ".cpp")
if(APPLE)
  file(GLOB _MM "${RIVE}/src/text/*.mm")
  list(APPEND _SRC ${_MM})
endif()
add_library(tp_rive OBJECT ${_SRC})
add_library(tp_decoders OBJECT ${_DEC})
tp_force(tp_rive rive_harfbuzz_renames.h rive_yoga_renames.h)
tp_force(tp_decoders rive_png_renames.h rive_libjpeg_renames.h)

# ---- its renderer
set(_R "${RIVE}/renderer")
file(GLOB _SRC "${_R}/src/*.cpp" "${_R}/src/ore/*.cpp")
if(NOT APPLE AND NOT WIN32)
  foreach(_f gl_state gl_utils load_store_actions_ext render_buffer_gl_impl render_context_gl_impl render_target_gl)
    list(APPEND _SRC "${_R}/src/gl/${_f}.cpp")
  endforeach()
  if(ANDROID)
    list(APPEND _SRC "${_R}/src/gl/load_gles_extensions.cpp" "${_R}/src/gl/pls_impl_ext_native.cpp")
  else()
    list(APPEND _SRC "${_R}/src/gl/pls_impl_webgl.cpp" "${_R}/src/gl/pls_impl_rw_texture.cpp" "${_R}/glad/src/gles2.c" "${_R}/glad/glad_custom.c")
  endif()
elseif(APPLE)
  file(GLOB _MM "${_R}/src/metal/*.mm")
  set_source_files_properties(${_MM} PROPERTIES COMPILE_OPTIONS -fobjc-arc)
  list(APPEND _SRC ${_MM})
else()
  file(GLOB _D3D "${_R}/src/d3d/*.cpp" "${_R}/src/d3d11/*.cpp")
  list(APPEND _SRC ${_D3D})
endif()
add_library(tp_renderer OBJECT ${_SRC})

# ---- HarfBuzz, SheenBidi, Yoga
# all of it in one file, without the parts for other systems that vendor.sh left out
file(STRINGS "${TP}/harfbuzz/src/harfbuzz.cc" _LINES REGEX "^#include")
set(_ONE "")
foreach(_l ${_LINES})
  string(REGEX REPLACE "^#include \"(.*)\"$" "\\1" _f "${_l}")
  if(EXISTS "${TP}/harfbuzz/src/${_f}")
    string(APPEND _ONE "#include \"${_f}\"\n")
  endif()
endforeach()
file(CONFIGURE OUTPUT "${CMAKE_BINARY_DIR}/rv_harfbuzz.cc" CONTENT "${_ONE}" @ONLY)
add_library(tp_harfbuzz OBJECT "${CMAKE_BINARY_DIR}/rv_harfbuzz.cc")
target_compile_definitions(tp_harfbuzz PRIVATE ${_HB_DEFINES})
tp_force(tp_harfbuzz rive_harfbuzz_renames.h)
add_library(tp_bidi OBJECT "${TP}/sheenbidi/Source/SheenBidi.c")
target_compile_definitions(tp_bidi PRIVATE SB_CONFIG_UNITY)
file(GLOB _SRC "${TP}/yoga/yoga/*.cpp" "${TP}/yoga/yoga/event/*.cpp" "${TP}/yoga/yoga/grid/*.cpp")
add_library(tp_yoga OBJECT ${_SRC})
tp_force(tp_yoga rive_yoga_renames.h)

# ---- pictures
file(GLOB _SRC "${TP}/zlib/*.c")
add_library(tp_zlib OBJECT ${_SRC})
target_compile_definitions(tp_zlib PRIVATE ZLIB_IMPLEMENTATION)
if(NOT WIN32)
  target_compile_definitions(tp_zlib PRIVATE HAVE_UNISTD_H)
endif()
file(GLOB _SRC "${TP}/libpng/png*.c" "${TP}/libpng/arm/*_intrinsics.c" "${TP}/libpng/arm/arm_init.c")
add_library(tp_png OBJECT ${_SRC})
file(GLOB _SRC "${TP}/libjpeg/j*.c")
add_library(tp_jpeg OBJECT ${_SRC})
tp_force(tp_jpeg rive_libjpeg_renames.h)
# only reading
file(GLOB _SRC "${TP}/libwebp/src/dec/*.c" "${TP}/libwebp/src/demux/*.c" "${TP}/libwebp/src/dsp/*.c" "${TP}/libwebp/src/utils/*.c")
add_library(tp_webp OBJECT ${_SRC})
foreach(_t tp_zlib tp_png)
  tp_force(${_t} rive_png_renames.h)
endforeach()

set(_INCLUDES "${RIVE}/include" "${RIVE}/decoders/include" "${_R}/include" "${_R}" "${TP}/harfbuzz/src" "${TP}/sheenbidi/Headers" "${TP}/yoga")
if(NOT APPLE AND NOT WIN32)
  list(APPEND _INCLUDES "${_R}/glad" "${_R}/glad/include")
endif()
set(_ALL tp_rive tp_decoders tp_renderer tp_harfbuzz tp_bidi tp_yoga tp_zlib tp_png tp_jpeg tp_webp)
if(NOT EXT_MAIN_TARGET)
  set(EXT_MAIN_TARGET "${PROJECT_NAME}")
endif()
foreach(_t ${_ALL})
  target_include_directories(${_t} PRIVATE ${_INCLUDES} "${_R}/src" "${RIVE}/dependencies" "${TP}/zlib" "${TP}/libpng" "${TP}/libjpeg" "${TP}/libwebp" "${TP}/libwebp/src")
  target_compile_definitions(${_t} PRIVATE ${_RIVE_DEFINES} WEBP_EXTERN=extern)
  set_target_properties(${_t} PROPERTIES POSITION_INDEPENDENT_CODE ON C_VISIBILITY_PRESET hidden CXX_VISIBILITY_PRESET hidden OBJCXX_VISIBILITY_PRESET hidden
                        VISIBILITY_INLINES_HIDDEN ON C_STANDARD 11 CXX_STANDARD 17 CXX_STANDARD_REQUIRED ON)
  # no folder of the computer that builds may stay in the library
  if(MSVC)
    target_compile_options(${_t} PRIVATE /W0 /O2 /Gy /bigobj /MP4 /Zc:__cplusplus /experimental:deterministic "/pathmap:${CMAKE_SOURCE_DIR}=.")
  else()
    target_compile_options(${_t} PRIVATE -w -O2 -ffunction-sections -fdata-sections "-ffile-prefix-map=${CMAKE_SOURCE_DIR}=.")
  endif()
  target_sources(${EXT_MAIN_TARGET} PRIVATE $<TARGET_OBJECTS:${_t}>)
endforeach()
if(MSVC)
  # Rive's renderer and Yoga name the fields of their structs, which Visual Studio only allows from C++20 on
  set_target_properties(tp_renderer tp_yoga PROPERTIES CXX_STANDARD 20)
else()
  target_compile_options(tp_renderer PRIVATE -ffp-contract=on -fassociative-math -Wno-psabi)
  target_compile_options(tp_harfbuzz PRIVATE $<$<COMPILE_LANGUAGE:CXX>:-fno-exceptions -fno-rtti -fno-threadsafe-statics>)
endif()

target_compile_definitions(ext_third_party INTERFACE ${_RIVE_DEFINES})
# SYSTEM: our strict build must not see warnings from the headers
target_include_directories(ext_third_party SYSTEM INTERFACE ${_INCLUDES})
if(WIN32)
  target_link_libraries(ext_third_party INTERFACE d3d11 dxgi d3dcompiler)
elseif(ANDROID)
  target_link_libraries(ext_third_party INTERFACE EGL GLESv3 log android)
elseif(APPLE)
  target_link_libraries(ext_third_party INTERFACE "-framework Metal" "-framework QuartzCore" "-framework CoreText" "-framework CoreGraphics" "-framework CoreVideo" "-framework IOSurface" "-framework ImageIO" "-framework Foundation")
  if(NOT CMAKE_OSX_SYSROOT MATCHES "iphone")
    target_link_libraries(ext_third_party INTERFACE "-framework OpenGL")
  endif()
else()
  target_link_libraries(ext_third_party INTERFACE GL X11 m pthread dl)
endif()
