# GMRive: guide

## The idea

- A **file** is a .riv. It holds artboards, animations (timelines), state machines and view models.
- A **player** is one artboard of a file at work. Make as many players of one file as you like: ten heroes are ten players.
- Every step you move a player on by the time that has passed. In a Draw event you draw it. That is all it needs.

```gml
// Create
rive_init();
player = 0;
file = rive_file_load("hero.riv", function(_file, _ok)
{
    if (!_ok) { show_debug_message(rive_last_error()); return; }
    player = rive_player_create(_file, "", "");          // "": the artboard and state machine the file opens with
    rive_player_set_event_callback(player, function(_player, _name, _info) { if (_name == "Landed") audio_play_sound(snd_land, 0, false); });
});

// Step
if (player != 0)
{
    rive_player_input_set(player, "speed", speed);
    if (keyboard_check_pressed(vk_space)) rive_player_input_fire(player, "jump");
    rive_player_pointers(player);                         // only for files that listen to the mouse or fingers
    rive_player_advance(player, delta_time / 1000000);
}

// Draw
if (player != 0) rive_player_draw(player, x - 100, y - 200, 200, 200);

// Clean Up
rive_end();                                               // or rive_player_free(player) and rive_file_destroy(file)
```

**Files made with Rive's free plan** show a short Rive splash when they are played. That is in the file; GMRive leaves it as it is.

**Errors:** functions that change something return a `RiveError`: `Ok` is 0, everything else is below 0. `rive_last_error()` says it in words. Functions that make something return 0 when they fail. Wrong handles and names never stop the game.

## Start and end

| Function | |
|---|---|
| `rive_init([folder])` | Starts. HTML5: fetches Rive's runtime from `folder` ("" is the game's own folder) |
| `rive_end()` | Ends everything: files, players, surfaces. Afterwards `rive_init` works again |
| `rive_is_ready()` | Whether it can draw. Always true after `rive_init`, except on HTML5, where it takes a moment |
| `rive_last_error()` | What went wrong in the last call that failed |
| `rive_get_version()`, `rive_get_runtime_version()`, `rive_get_renderer()` | GMRive's version, Rive's, and who draws on which graphics card |
| `rive_shutdown()` | Used by `rive_end`. Call that one instead: it frees the surfaces as well |

## Files

| Function | |
|---|---|
| `rive_file_load(filename, [callback])` | Loads an Included File, or any file the game can read. Returns the file, 0 when it is not there or not a .riv |
| `rive_file_load_buffer(buffer, [offset], [size], [callback])` | The same from a buffer, for files that you download or keep in a pack. You may delete the buffer right after |
| `rive_file_get_state(file)` | A `RiveFileState`: `None`, `Loading`, `Ready`, `Failed` |
| `rive_file_get_info(file)` | A struct with everything in the file, see below |
| `rive_file_set_asset(file, name, source, [offset], [size])` | Gives the file a picture (PNG, JPEG, WebP) or a font (TTF, OTF) that was exported outside of it. `source`: a filename or a buffer |
| `rive_file_destroy(file)` | Players that use the file go on: it ends with the last of them |

The callback is `function(file, ok)`. It comes in the next step (HTML5: when the file is ready). Make players only then.

`rive_file_get_info` returns:

```
{ artboards:   [{ name, width, height,
                  animations:     [{ name, duration, fps, loop }],      // seconds; loop: 0 once, 1 again and again, 2 back and forth
                  state_machines: [{ name, inputs: [{ name, type }] }] }],   // type: "number", "bool", "trigger"
  view_models: [{ name, instances: [name], properties: [{ name, type }] }],  // type: a RiveData
  assets:      [{ name, file, type, inside }] }                              // type: "image", "font", "audio"
```

## Players

| Function | |
|---|---|
| `rive_player_create(file, artboard, state_machine)` | "" stands for the first or default one. An artboard without a state machine plays its first animation |
| `rive_player_create_animation(file, artboard, animation)` | Plays only this timeline |
| `rive_player_free(player)` | Ends it and frees its surface |
| `rive_player_destroy(player)` | Ends it, but leaves the surface until `rive_end`. Use `rive_player_free` |
| `rive_player_exists(player)` | |
| `rive_player_advance(player, seconds)` | Moves it on. Returns whether there is a new picture to draw. The result is the same at 30, 60 or 120 steps a second |
| `rive_player_get_width(player)`, `rive_player_get_height(player)` | Size of the artboard |
| `rive_player_set_size(player, width, height)`, `rive_player_reset_size(player)` | Another size, for artboards made with Rive's layouts |
| `rive_player_get_time(player)`, `rive_player_set_time(player, seconds)` | Only for players of one timeline |
| `rive_player_apply_animation(player, animation, seconds, mix)` | Lays a timeline over what the player does: call it after `rive_player_advance`. `mix` 0 to 1 |

## Inputs, events and text

| Function | |
|---|---|
| `rive_player_input_set(player, name, value, [path])` | A number, or true or false |
| `rive_player_input_fire(player, name, [path])` | A trigger |
| `rive_player_input_get(player, name, [path])` | |
| `rive_player_input_type(player, name, [path])` | A `RiveInput`: `None` (no such input), `Number`, `Bool`, `Trigger` |
| `rive_player_set_event_callback(player, callback)` | `function(player, name, info)` for every event of the state machine |
| `rive_player_text_set(player, name, text, [path])`, `rive_player_text_get(player, name, [path])` | A text run. In Rive's editor it needs a name, and "Export name" has to be on |

`path` is for inputs and texts of an artboard inside another one: "Menu/Button" is Button in Menu.

`info` of an event is `{ delay, properties: { ... } }`. Events that open a page also have `url` and `target`. GMRive never opens a page by itself: call `url_open(_info.url)` when you want that.

Events and other callbacks come in the step after the `rive_player_advance` that caused them.

## Values from the game: view models (data binding)

| Function | |
|---|---|
| `rive_player_bind(player, view_model, instance)` | First of all. "", "" is the artboard's own view model with its default values. Every player gets values of its own |
| `rive_player_data_set(player, path, value)` | A number, a text, true or false, or a choice of an enum by name or number |
| `rive_player_data_get(player, path)` | A number, text, bool or colour. `undefined` for things a game can't read |
| `rive_player_data_set_color(player, path, color, [alpha])` | |
| `rive_player_data_get_color(player, path)`, `rive_player_data_get_alpha(player, path)` | |
| `rive_player_data_set_image(player, path, source, [offset], [size])` | PNG, JPEG or WebP: a filename or a buffer |
| `rive_player_data_fire(player, path)` | A trigger |
| `rive_player_data_on_change(player, path, callback)` | `function(player, path, value)` every time the value changes, also when the state machine does it |
| `rive_player_data_type(player, path)` | A `RiveData`: `None`, `String`, `Number`, `Bool`, `Color`, `Enum`, `Trigger`, `Image`, and kinds that can't be set yet: `List`, `ViewModel`, `Integer`, `ListIndex`, `Artboard`, `Font` |

`path` is "health", or "weapon/name" for a view model inside another one. Changes are seen after the next `rive_player_advance`.

## Drawing

| Function | |
|---|---|
| `rive_player_draw(player, x, y, [width], [height], [fit], [halign], [valign], [alpha])` | In Draw and Draw GUI events. x, y: the top left corner. Without a size: the artboard's |
| `rive_layer_begin(width, height)`, `rive_layer_add(player, x, y, [width], [height], [fit], [halign], [valign])`, `rive_layer_end(x, y, [alpha])` | Many players in one picture. Draw nothing else in between |
| `rive_set_pixel_ratio(ratio)` | How many pixels go into one unit: 2 when the camera or the window makes everything twice as big. The shapes stay sharp |
| `rive_player_get_surface(player)` | The surface of the last `rive_player_draw`, or -1, for effects of your own. Don't free it |

`RiveFit`: `Contain` (all of it is seen), `Cover` (no empty space), `Fill` (stretched), `FitWidth`, `FitHeight`, `None` (its own size), `ScaleDown` (as `Contain`, never bigger than its own size), `Layout` (the artboard takes the size of the rectangle).

**Speed.** A player's picture is kept in a surface. Rive draws it again only when something changed, so a button that rests costs next to nothing. When many things move all the time, use one layer for all of them: one big picture is much faster than many small ones.

**Colours.** The picture's colours are already multiplied with its alpha. `rive_player_draw` takes care of that. When you draw the surface yourself: `gpu_set_blendmode_ext(bm_one, bm_inv_src_alpha)`.

## The mouse and fingers

| Function | |
|---|---|
| `rive_player_pointers(player, [gui])` | In every Step event, before `rive_player_advance`. Hands on the mouse and up to five fingers, where the player was drawn last. `gui`: true when it is drawn in Draw GUI |
| `rive_player_pointer(player, pointer, x, y, id)` | By hand. `RivePointer`: `Move`, `Down`, `Up`, `Exit`. x, y on the artboard; `id` 0 to 31: which finger |
| `rive_player_hit_test(player, x, y)` | Whether something at this place of the artboard listens to a press |
| `rive_player_to_artboard(player, x, y)` | From the room (or GUI) to the artboard: `{ x, y }` |

## Nodes and bones

| Function | |
|---|---|
| `rive_player_node_set(player, name, what, value)` | Moves a node or bone. After `rive_player_advance`: what the state machine animates is set again by the next one |
| `rive_player_node_get(player, name, what)` | |

`what` is a `RiveNode`: `X`, `Y`, `Rotation` (degrees, clockwise), `ScaleX`, `ScaleY`, and to read only `WorldX`, `WorldY`: the place on the artboard. Use those to put a sprite into a character's hand.

## HTML5

- Three Included Files belong to it: `rive.js`, `rive.wasm` and `rive_fallback.wasm` (for older browsers). Only one of the two .wasm files is loaded. They come with the extension's demo project; copy them into your own project's Included Files.
- They are fetched when you call `rive_init`: call it early. Files can be loaded at once, they wait for the runtime.
- Nothing is fetched from Rive's servers.
- The browser needs WebGL 2. Your game itself may run with WebGL 1.
- Pictures inside a .riv are decoded by the browser and appear a moment after the file is ready.

## Not in this version

Lists and artboards as values of a view model, sound inside .riv files, and Rive's scripts.
