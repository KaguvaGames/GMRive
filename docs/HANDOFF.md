# How it works, and the traps

`docs/GUIDE.md` is for users of the extension. This is for whoever changes it.

## The parts

| | |
|---|---|
| `source/spec.gmidl` | the functions. `tools/extgen.sh` makes the glue code from it. Change nothing in `code_gen` by hand |
| `source/src/native` | extgen's functions, one call each into the core |
| `source/src/core` | files, players, layers: no GameMaker types and no graphics API |
| `source/src/draw` | `rv_draw.h` is where Rive's renderer meets GameMaker. One implementation each in `win/`, `gl/`, `apple/` |
| `source/third_party` | Rive and its libraries, made by `tools/vendor.sh`, changed by `tools/vendor_patches.py` |
| `GMRive.js` | the same functions for HTML5 on Rive's web runtime. `tools/web/make_exports.py` writes its last part |
| `tools/riv` | writes .riv files from Python: the demo's and the tests' |
| `tools/fuzz` | thousands of damaged files, against the object files of the Mac build |

## Rive

- Rive's renderer needs OpenGL 4.2 on Linux. A machine without it can test with `LIBGL_ALWAYS_SOFTWARE=1`.
- **Events:** `customProperties()` of an event is only filled for scripts. The values are its children.
- **Events of the pointer** come between two steps and are gone after the next one: `tell_events` runs before and after `advanceAndApply`.
- **`didChange()`** stays true until the artboard is drawn. So a player that nobody draws always "has a new picture".
- **The step in which something comes to rest** says that nothing moves, but it has moved it: one more picture is due.
- **Damaged files.** Rive checks little. Two objects that are each other's parent hung the game: `vendor_patches.py` refuses them. See the README for what is left.
- Metal's shaders are compiled when the game starts, so that no Metal Toolchain is needed to build.

## Compilers

- Visual Studio needs C++20 for Rive's renderer and for Yoga (designated initializers).
- `third_party/CMakeLists.txt` turns user paths off (`-ffile-prefix-map`, `/pathmap`). Check a new library with `grep` before it goes out.
- The iOS simulator gets `RIVE_IOS_SIMULATOR`, a real iPhone `RIVE_IOS`: with both, the simulator draws nothing.
- iOS: `hide_symbols.sh` keeps zlib, libpng and the others from meeting GameMaker's own copies.

## GameMaker

- **All `static` functions of a constructor must stand together.** With other code between two groups, the VM never sets the second one.
- `[#57d977]` is not an array with a colour: `[#` reads a grid. The HTML5 compiler stops, the VM one doesn't.
- `health` is a built-in variable: `health = [...]` ends the game.
- Extgen's `any` arguments and the size of a surface: draw with a surface as the target, or in a Draw event.

- **HTML5:** `surface_set_target` only writes down what to do, and `draw_flush()` too. `__rive_target` in GMRive_Tools makes GameMaker do it with `surface_getpixel`; GMRive.js skips the reading itself.

## Tests

`scr_rive_tests` runs with `-autotest`, `GMRIVE_AUTOTEST=1` or `?autotest=1`; `-only=<part of a name>` for one group. The reference pictures come from Rive's web runtime in a browser (`tools/web/reference.mjs`): make them again when a .riv file changes.
