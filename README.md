# GMRive

Plays [Rive](https://rive.app) animations and state machines (.riv) in GameMaker, drawn by Rive's own open source renderer.

![A spaceship's cabin: the first page of the demo](docs/pictures/cockpit.jpg)

A spaceship to fly. Every screen, both round buttons, the mark on the target and the robot co-pilot are players of one .riv file of 60 KB;
the game sets their inputs (speed, shield, danger) and draws their pictures into a 3D cabin of its own shaders. BOOST and SHIELD are pressed
in the 3D picture, by Rive's own state machine: see `RvCockpit` in `scr_rive_cockpit`.

![A dragon on its treasure: the dragon's page](docs/pictures/dragon.png)

The dragon, its treasure and the whole scene are one .riv file of 164 KB, made by a script in this repository. It follows the pointer and
breathes fire at a click. The demo's camera dives 62 times deep into its eye, and everything stays sharp.
Other pages: a crowd of small monsters, all of them live; monsters that follow a cookie and eat it; and cards whose names,
numbers and colours are set from code.

![The demo's character, health bars, button and loading ring](docs/pictures/demo.png)

**Not made, endorsed by or connected with Rive. "Rive" is a trademark of its owner.**

- **Animations and state machines:** artboards, timelines, inputs (number, bool, trigger), events with their values, artboards inside artboards.
- **The pointer:** the mouse and up to five fingers. Buttons made in Rive feel them by themselves.
- **Values from the game:** view models (data binding) with numbers, texts, colours, enums, triggers and pictures; and text runs.
- **Sharp at any size:** Rive draws on the graphics card, into a surface of the size you ask for. It draws again only when something moved.
- **Many at once:** many players of one file, and a layer that draws them all in one go.
- **Pictures and fonts** inside the file, or given by the game.

```gml
// Create
rive_init();
player = 0;
rive_file_load("hero.riv", function(_file, _ok) { if (_ok) player = rive_player_create(_file, "", ""); });

// Step
if (player != 0)
{
    rive_player_input_set(player, "speed", speed);
    rive_player_pointers(player);
    rive_player_advance(player, delta_time / 1000000);
}

// Draw
if (player != 0) rive_player_draw(player, 100, 100, 300, 300);

// Clean Up
rive_end();
```

The [guide](docs/GUIDE.md) has every function.

## When to use it

**A good choice for:**

- Animated characters, buttons and menus made in Rive, with their state machines and values set by the game.
- Animations that must stay sharp at any size, as Rive draws them again on the graphics card.
- Many moving characters: 50 took 9.1 ms a frame on an iPhone 13 and 12.2 ms on a Pixel 9.

**Better with something else:**

- Simple movement of sprites, such as a title that slides in: GameMaker's own Sequences need no other program or extension.
- Lottie or SVG files: GMVector plays those, and Rive files are a different format.
- Files from players or the internet: a few damaged test files still crashed Rive's code, so load only files you trust.

## Install

Copy `source/GMRive_gml/extensions/GMRive`, `extensions/ExtensionCore` and the scripts `GMRive_API`, `GMRive_Tools`, `ExtensionCore_api` and `ExtensionCore_exports` into your project (in the IDE: Tools, Create Local Package, from the demo project). For HTML5 also the Included Files `rive.js`, `rive.wasm` and `rive_fallback.wasm`.

## What it can't do

- **Rive's free plan:** files exported with it show a short Rive splash. That is in the file, not from GMRive.
- Lists and artboards as values of a view model, sound inside .riv files, and Rive's scripts are not supported.
- **Load only files that you trust.** A cut or wrong file gives an error. But of 12,000 test files with random damage inside, 7 still crashed in Rive's runtime (its hangs and most crashes are fixed here: `tools/vendor_patches.py`).
- iOS 15 or later, Android 6 or later, Windows with Direct3D 11, Linux with OpenGL 4.2. HTML5 needs a browser with WebGL 2.

## Status

The self-test (Windows, Linux and browser 2027-01-01; macOS 2026-12-31; iOS and Android 2026-12-20 and real phones 2026-12-22, before the dragon and spaceship pages) draws in GameMaker and reads the pixels back. Thirteen pictures are compared with the ones that Rive's own web runtime draws of the same files.

| | Checks passed, failed | On | Most different picture, on average |
|---|---|---|---|
| Windows | 458, 0 | Intel HD Graphics 630, Direct3D 11 | 0.73 of 255 |
| macOS | 458, 0 | Apple M1, Metal | 0.73 of 255 |
| Linux | 458, 0 | Ubuntu 24.04 in a virtual machine, with Mesa's software OpenGL 4.5. The machine's own card stops at 4.1, which is too old for Rive | 0.73 of 255 |
| iOS | 447, 0 | the simulator | 0.73 of 255 |
| iPhone 13 | 447, 0 | a real phone, Apple A15, Metal | 0.73 of 255 |
| HTML5 | 486, 0 | Edge without a window, Intel Iris Xe | 0.44 of 255 |
| Android | 447, 0 | Android 15 emulator, arm64, OpenGL ES 3.0 | 0.47 of 255 |
| Pixel 9 | 447, 0 | a real phone, Android 17, Mali-G715, OpenGL ES 3.2 | 0.73 of 255 |

The differences are at the edges of shapes, where every graphics card rounds a little differently.

**Speed** (50 characters in one layer, script and Rive): 4.5 ms a frame on Windows with an Intel HD 630, 4.2 ms on an Apple M1, 9.1 ms on an iPhone 13, 12.2 ms on a Pixel 9, 10.2 ms in Edge on a laptop with an Intel Iris Xe that was busy with other work. 200 characters take 2 to 4 ms to animate on a computer, 1.6 ms on the iPhone and 10.4 ms on the Pixel.

### Never tried

- A finger on a real screen: on the phones the self-test feeds the pointer in by code.
- Tablets, and phones other than an iPhone 13 and a Pixel 9.
- Linux with a real graphics card.
- Firefox and Safari.
- Files made in Rive's editor: the tests use our own files, written by a script.
- Losing the graphics device while the game runs (on Windows the code starts Rive again; an Android phone may do this when the game goes to the background).

## How it draws

Rive's renderer draws with the graphics card. The picture goes into a GameMaker surface without a trip through the processor, except where the table says so.

| | Rive draws with | How the picture gets to GameMaker |
|---|---|---|
| Windows | Direct3D 11 | the same device as GameMaker, with a state of its own |
| macOS, iOS | Metal | a picture that Metal and OpenGL share |
| Linux, Android | OpenGL / OpenGL ES, in a context of its own | a shared texture |
| HTML5 | WebGL 2, Rive's own web runtime | copied from Rive's canvas |

Rive's older renderers were not used: the one for Skia is not kept up, and a software renderer does not exist.

## Research (2026-12-20)

- **YoYo Games** has no Rive extension for GameMaker. Defold has one, made with Rive.
- **The name.** Rive publishes no rules for its name or logo that we could find: `rive.app/brand` does not exist, and its terms of service and acceptable use policy say nothing about it. So this extension only says what it works with, does not use the logo, and carries the line above.
- **The runtime** is under the MIT License: `rive-runtime` v0.1.998 (C++) and `@rive-app/webgl2-advanced` 2.61.0 (web). The libraries in it have licences of the same kind: [LICENSE-THIRD-PARTY.txt](LICENSE-THIRD-PARTY.txt) lists them all.
- **Sample files.** Files in Rive's Marketplace are CC BY 4.0. None is used here: `tools/riv/make_files.py` makes all .riv files of the demo and the tests, with our own drawings.

## Build it yourself

| | |
|---|---|
| Fetch the sources of Rive and its libraries | `tools/vendor.sh`, then `tools/make_d3d_shaders.py` on Windows; `tools/web/fetch_runtime.py` for HTML5 |
| Change the functions | edit `source/spec.gmidl`, then `tools/extgen.sh <ssh name of a Mac>` |
| Windows | `tools/windows/rv_build.ps1`, test with `rv_task.ps1` |
| macOS | `tools/mac/rv_mac_build.sh`, test with `rv_mac_run.sh` |
| iOS | `tools/mac/rv_ios_build.sh`, test in the simulator with `rv_ios_sim.sh` |
| Linux | `tools/linux/rv_build.sh` |
| Android | `tools/mac/rv_android.sh` or `tools/windows/rv_android.ps1`, the demo's APK with `rv_apk.ps1` |
| HTML5 | `tools/web/run_web.sh` builds the demo and tests it in Edge |
| The .riv files and the reference pictures | `tools/riv/make_files.py`, `tools/web/reference.mjs` |

[docs/HANDOFF.md](docs/HANDOFF.md) has the traps.

## Support

GMRive is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licence

Free, also in games that you sell. Your game's credits must have this line:

> Uses GMRive by Kaguva

Give [LICENSE-THIRD-PARTY.txt](LICENSE-THIRD-PARTY.txt) with your game as well, or show its text. See [LICENSE](LICENSE).
