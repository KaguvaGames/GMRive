// The autotest: every function, pictures compared with those of Rive's own web runtime (gmrive_ref_*.png, made by
// tools/web/reference.mjs), and the demo's pages to look at. All of it runs in the Draw event.

function RvAutotest() constructor
{
    global.rv_run = self;
    only = "";
    for (var _i = 0; _i <= parameter_count(); _i++) if (string_pos("-only=", parameter_string(_i)) == 1) only = string_replace_all(string_delete(parameter_string(_i), 1, 6), "_", " ");
    web = os_browser != browser_not_a_browser;
    passed = 0; failed = 0; bad_here = 0; lines = []; part = "start";
    plan = []; at = 0; frames = 0; ended = false; before = 0; time = 0;
    file = 0; told = []; events = []; changes = []; refs = {}; surface = -1; worst = 0;

    static log = function(_line)
    {
        array_push(lines, _line);
        show_debug_message("RV: " + _line);
        // at once into a file as well: after a crash it says how far it came
        if (web) return;
        var _f = array_length(lines) == 1 ? file_text_open_write("gmrive_autotest_trace.txt") : file_text_open_append("gmrive_autotest_trace.txt");
        file_text_write_string(_f, _line + "\n");
        file_text_close(_f);
    };
    static ok = function(_good, _what)
    {
        if (_good) { passed++; return true; }
        failed++; bad_here++;
        if (bad_here <= 15) log($"  FAILED {part}: {_what}   [{rive_last_error()}]");
        return false;
    };
    static same = function(_a, _b, _what) { return ok(_a == _b, $"{_what}: {_a}, not {_b}"); };
    static near = function(_a, _b, _what, _by = 0.01) { return ok(is_real(_a) && abs(_a - _b) <= _by, $"{_what}: {_a}, not {_b}"); };
    static write = function(_end)
    {
        if (web) return;
        var _f = file_text_open_write("gmrive_autotest_log.txt");
        for (var _i = 0; _i < array_length(lines); _i++) file_text_write_string(_f, lines[_i] + "\n");
        file_text_write_string(_f, _end);
        file_text_close(_f);
    };
    // each step of the plan is [name, function(frame)]: called every frame until it returns true
    static add = function(_name, _f, _always = false) { if (_always || only == "" || string_pos(only, _name) > 0) array_push(plan, [_name, _f]); };

    static step = function()
    {
        if (ended) return;
        if (at >= array_length(plan))
        {
            ended = true;
            var _result = failed == 0 && (passed > 300 || only != "") ? "PASS" : "FAIL";
            log($"{passed} passed, {failed} failed");
            write($"RESULT={_result}\n");
            show_debug_message($"RV: RESULT={_result}");
            if (!web) game_end();
            return;
        }
        var _p = plan[at];
        if (frames == 0) { part = _p[0]; log(part + "..."); before = passed + failed; bad_here = 0; time = get_timer(); }
        frames++;
        var _f = _p[1];
        if (!_f(frames))
        {
            if (frames < 1800) return;
            ok(false, "this never ended");
        }
        log($"{part}: {passed + failed - before} checks, {bad_here} failed, {(get_timer() - time) div 1000} ms");
        at++; frames = 0;
    };
    static draw = function()
    {
        for (var _i = max(0, array_length(lines) - 28), _y = 16; _i < array_length(lines); _i++) { rv_text(16, _y, lines[_i], #c9d6e2, 1); _y += 24; }
    };

    // --- helpers
    // a player of the test file; what is asked for is moved on by 0 seconds, as a game's first step does
    static make = function(_artboard, _scene = "") { var _p = rive_player_create(file, _artboard, _scene); rive_player_advance(_p, 0); return _p; };
    // draws a player over a colour into `surface`
    static look = function(_player, _w, _h, _back = c_black, _fit = RiveFit.Contain, _halign = fa_center, _valign = fa_middle, _alpha = 1)
    {
        if (surface_exists(surface) && (surface_get_width(surface) != _w || surface_get_height(surface) != _h)) surface_free(surface);
        if (!surface_exists(surface)) surface = surface_create(_w, _h);
        surface_set_target(surface);
        draw_clear(_back);
        var _r = rive_player_draw(_player, 0, 0, _w, _h, _fit, _halign, _valign, _alpha);
        surface_reset_target();
        return _r;
    };
    static pixel = function(_x, _y, _colour, _what, _by = 6)
    {
        var _c = surface_getpixel(surface, _x, _y);
        var _d = max(abs(color_get_red(_c) - color_get_red(_colour)), abs(color_get_green(_c) - color_get_green(_colour)), abs(color_get_blue(_c) - color_get_blue(_colour)));
        return ok(_d <= _by, $"{_what}: at {_x},{_y} is {color_get_red(_c)},{color_get_green(_c)},{color_get_blue(_c)}, not {color_get_red(_colour)},{color_get_green(_colour)},{color_get_blue(_colour)}");
    };
    // how far `surface` is from another picture: { mean (0 to 255), bad (share of pixels that are clearly different) }
    static differ = function(_other)
    {
        var _w = surface_get_width(surface), _h = surface_get_height(surface), _n = _w * _h * 4;
        var _a = buffer_create(_n, buffer_fixed, 1), _b = buffer_create(_n, buffer_fixed, 1), _sum = 0, _bad = 0;
        buffer_get_surface(_a, surface, 0);
        buffer_get_surface(_b, _other, 0);
        for (var _i = 0; _i < _n; _i += 4)
        {
            if (buffer_peek(_a, _i, buffer_u32) == buffer_peek(_b, _i, buffer_u32)) continue;
            var _d = max(abs(buffer_peek(_a, _i, buffer_u8) - buffer_peek(_b, _i, buffer_u8)), abs(buffer_peek(_a, _i + 1, buffer_u8) - buffer_peek(_b, _i + 1, buffer_u8)),
                         abs(buffer_peek(_a, _i + 2, buffer_u8) - buffer_peek(_b, _i + 2, buffer_u8)));
            _sum += _d;
            if (_d > 40) _bad++;
        }
        buffer_delete(_a);
        buffer_delete(_b);
        return { mean: _sum / (_w * _h), bad: _bad / (_w * _h) };
    };
    // how much is on the surface that look() drew on black
    static differ_empty = function()
    {
        var _s = surface_create(surface_get_width(surface), surface_get_height(surface));
        surface_set_target(_s); draw_clear(c_black); surface_reset_target();
        var _d = differ(_s);
        surface_free(_s);
        return _d.mean;
    };
    static compare = function(_name, _player, _w, _h, _fit = RiveFit.Contain)
    {
        same(look(_player, _w, _h, c_black, _fit), RiveError.Ok, _name + ": drawing");
        var _s = surface_create(_w, _h);
        surface_set_target(_s);
        draw_clear(c_black);
        draw_sprite(refs[$ _name], 0, 0, 0);
        surface_reset_target();
        var _d = differ(_s);
        log($"  {_name}: {string_format(_d.mean, 0, 3)} of 255 different on average, {string_format(_d.bad * 100, 0, 3)} % of the pixels clearly");
        worst = max(worst, _d.mean);
        if (!ok(_d.mean < 1 && _d.bad < 0.006, _name + " looks different from Rive's own picture") && !web && os_type != os_android)
        {
            surface_save(surface, $"gmrive_autotest_bad_{_name}.png");
            surface_save(_s, $"gmrive_autotest_bad_{_name}_ref.png");
        }
        surface_free(_s);
    };

    // ------------------------------------------------------------------------------------------------------- the plan
    add("start", function(_n)
    {
        if (_n == 1)
        {
            ok(string_length(rive_get_version()) > 0, "version");
            ok(string_length(rive_get_runtime_version()) > 0, "runtime version");
            same(rive_is_ready(), false, "ready before rive_init");
            same(rive_file_load("gmrive_test.riv"), 0, "a file before rive_init");
            same(rive_player_create(1, "", ""), 0, "a player without a file");
            same(rive_player_exists(1), false, "player 1");
            same(rive_shutdown(), RiveError.Ok, "shutdown before rive_init");
            if (!same(rive_init(), RiveError.Ok, "rive_init")) return true;
            same(rive_init(), RiveError.Ok, "rive_init again");
            told = [];
            // a file may be asked for at once, also where the runtime is still on its way
            file = rive_file_load("gmrive_test.riv", function(_file, _good) { array_push(told, [_file, _good]); });
            ok(file > 0, "the test file");
            same(array_length(told), 0, "the callback comes later");
            return false;
        }
        if (array_length(told) == 0) return false;
        same(told[0][0], file, "the callback's file");
        same(told[0][1], true, "the callback's result");
        same(rive_is_ready(), true, "ready");
        same(rive_file_get_state(file), RiveFileState.Ready, "the file's state");
        same(rive_file_get_state(file + 1000), RiveFileState.None, "no file's state");
        log($"  GMRive {rive_get_version()}, Rive {rive_get_runtime_version()}, {rive_get_renderer()}");
        ok(string_length(rive_get_renderer()) > 0, "the renderer's name");
        return true;
    }, true);

    add("file info", function(_n)
    {
        var _i = rive_file_get_info(file), _names = "";
        for (var _k = 0; _k < array_length(_i.artboards); _k++) _names += _i.artboards[_k].name + " ";
        same(_names, "Shapes Text Data Pictures Nested Bones ", "artboards");
        var _a = _i.artboards[0];
        same(_a.width, 200, "width"); same(_a.height, 200, "height");
        same(array_length(_a.animations), 7, "animations");
        same(_a.animations[1].name, "Slide", "animation 1");
        near(_a.animations[1].duration, 1, "its length");
        same(_a.animations[1].loop, 1, "it loops");
        same(_a.animations[0].loop, 0, "Rest does not");
        near(_a.animations[2].duration, 0.5, "Once's length", 0.02);
        ok(_a.animations[1].fps > 0, "frames per second");
        same(array_length(_a.state_machines), 1, "state machines");
        same(_a.state_machines[0].name, "Main", "its name");
        var _in = _a.state_machines[0].inputs;
        same(array_length(_in), 4, "inputs");
        same(_in[0].name + _in[0].type, "speednumber", "input 0");
        same(_in[1].name + _in[1].type, "onbool", "input 1");
        same(_in[2].name + _in[2].type, "gotrigger", "input 2");
        same(array_length(_i.view_models), 1, "view models");
        var _v = _i.view_models[0], _want = { health: RiveData.Number, title: RiveData.String, alive: RiveData.Bool, tint: RiveData.Color, hit: RiveData.Trigger, mood: RiveData.Enum, face: RiveData.Image };
        same(_v.name, "Player", "view model");
        same(array_length(_v.instances), 2, "instances");
        same(array_length(_v.properties), 7, "values");
        for (var _k = 0; _k < array_length(_v.properties); _k++) same(_v.properties[_k].type, _want[$ _v.properties[_k].name], "type of " + _v.properties[_k].name);
        same(array_length(_i.assets), 3, "assets");
        same(_i.assets[0].name + _i.assets[0].type, "Notofont", "asset 0");
        same(_i.assets[0].inside, true, "the font is inside");
        same(_i.assets[1].name + _i.assets[1].type, "tilesimage", "asset 1");
        same(_i.assets[2].name, "later", "asset 2");
        same(_i.assets[2].inside, false, "the last picture is not inside");
        same(array_length(rive_file_get_info(9999).artboards), 0, "no file's artboards");
        return true;
    });

    add("damaged files", function(_n)
    {
        if (_n == 1)
        {
            same(rive_file_load("gmrive_nothing.riv"), 0, "no such file");
            var _b = buffer_create(100, buffer_fixed, 1);
            buffer_fill(_b, 0, buffer_u8, 65, 100);
            same(rive_file_load_buffer(_b), 0, "not a Rive file");
            ok(string_length(rive_last_error()) > 0, "the error in words");
            same(rive_file_load_buffer(_b, 90, 20), 0, "outside of the buffer");
            same(rive_file_load_buffer(_b, -5, 20), 0, "before the buffer");
            same(rive_file_load_buffer(_b, 0, 0), 0, "no bytes");
            buffer_delete(_b);
            // cut off, and with wrong bytes: whatever happens, the game goes on
            told = [];
            _b = buffer_load("gmrive_test.riv");
            if (!buffer_exists(_b)) return ok(false, "gmrive_test.riv");
            for (var _i = 0; _i < 12; _i++)
            {
                var _size = floor(buffer_get_size(_b) * (_i + 1) / 13), _f = rive_file_load_buffer(_b, 0, _size, function(_file, _good) { array_push(told, [_file, _good]); });
                if (_f == 0) array_push(told, [0, false]);
            }
            random_set_seed(7);
            for (var _i = 0; _i < 12; _i++)
            {
                var _c = buffer_create(buffer_get_size(_b), buffer_fixed, 1);
                buffer_copy(_b, 0, buffer_get_size(_b), _c, 0);
                repeat (3) buffer_poke(_c, 200 + irandom(buffer_get_size(_b) - 300), buffer_u8, irandom(255));
                var _f = rive_file_load_buffer(_c, 0, -1, function(_file, _good) { array_push(told, [_file, _good]); });
                if (_f == 0) array_push(told, [0, false]);
                buffer_delete(_c);
            }
            // in the middle of a buffer
            var _c = buffer_create(buffer_get_size(_b) + 500, buffer_fixed, 1);
            buffer_copy(_b, 0, buffer_get_size(_b), _c, 123);
            middle = rive_file_load_buffer(_c, 123, buffer_get_size(_b), function(_file, _good) { array_push(told, [_file, _good]); });
            ok(middle > 0, "a file in the middle of a buffer");
            buffer_delete(_c);
            buffer_delete(_b);
            return false;
        }
        if (array_length(told) < 25) return false;
        var _bad = 0;
        for (var _i = 0; _i < array_length(told); _i++)
        {
            if (!told[_i][1]) { _bad++; if (told[_i][0] != 0) same(rive_file_get_state(told[_i][0]), RiveFileState.Failed, "a damaged file's state"); }
            if (told[_i][0] == middle) same(told[_i][1], true, "the file in the middle of a buffer");
            if (told[_i][0] != 0) same(rive_file_destroy(told[_i][0]), RiveError.Ok, "destroy");
        }
        ok(_bad >= 10, $"only {_bad} files were refused");
        same(rive_file_get_state(middle), RiveFileState.None, "a destroyed file's state");
        same(rive_file_destroy(middle), RiveError.InvalidHandle, "destroy twice");
        return true;
    });

    add("animations", function(_n)
    {
        // the same place at every frame rate
        for (var _rate = 30; _rate <= 120; _rate *= 2)
        {
            var _p = rive_player_create_animation(file, "Shapes", "Slide");
            repeat (_rate / 2) rive_player_advance(_p, 1 / _rate);
            near(rive_player_get_time(_p), 0.5, $"time after half a second at {_rate}");
            near(rive_player_node_get(_p, "box", RiveNode.X), 100, $"place at {_rate}", 0.1);
            repeat (_rate) rive_player_advance(_p, 1 / _rate);
            near(rive_player_node_get(_p, "box", RiveNode.X), 100, $"one round later at {_rate}", 0.3);
            rive_player_free(_p);
        }
        var _p = rive_player_create_animation(file, "Shapes", "Once");
        same(rive_player_advance(_p, 0.25), true, "Once moves");
        near(rive_player_node_get(_p, "box", RiveNode.X), 75, "Once in its middle", 0.5);
        rive_player_advance(_p, 1);
        rive_player_advance(_p, 0.1);
        look(_p, 50, 50);   // a picture that was never drawn is always a new one
        same(rive_player_advance(_p, 0.1), false, "Once has ended");
        near(rive_player_node_get(_p, "box", RiveNode.X), 100, "Once at its end");
        same(rive_player_set_time(_p, 0.25), RiveError.Ok, "set time");
        rive_player_advance(_p, 0);
        near(rive_player_node_get(_p, "box", RiveNode.X), 75, "after setting the time", 0.5);
        rive_player_free(_p);

        _p = rive_player_create_animation(file, "Shapes", "Ease");
        rive_player_advance(_p, 0.25);
        ok(rive_player_node_get(_p, "box", RiveNode.X) < 68, "Ease starts slowly");
        rive_player_advance(_p, 0.25);
        near(rive_player_node_get(_p, "box", RiveNode.X), 100, "Ease in its middle", 1);
        rive_player_free(_p);

        _p = make("Shapes");
        near(rive_player_node_get(_p, "ball", RiveNode.ScaleX), 1, "scale");
        same(rive_player_apply_animation(_p, "Grow", 1, 1), RiveError.Ok, "lay an animation over it");
        near(rive_player_node_get(_p, "ball", RiveNode.ScaleX), 2, "scale then");
        same(rive_player_apply_animation(_p, "Grow", 0, 0.5), RiveError.Ok, "half of it");
        near(rive_player_node_get(_p, "ball", RiveNode.ScaleX), 1.5, "scale with half of it");
        same(rive_player_apply_animation(_p, "Nothing here", 0, 1), RiveError.NotFound, "no such animation");
        same(rive_player_set_time(_p, 1), RiveError.WrongType, "a state machine has no time");
        same(rive_player_get_time(_p), 0, "its time");
        rive_player_free(_p);
        same(rive_player_create_animation(file, "Shapes", "Nothing here"), 0, "a player of no animation");
        same(rive_player_create(file, "Nothing here", ""), 0, "a player of no artboard");
        same(rive_player_create(file, "Shapes", "Nothing here"), 0, "a player of no state machine");
        return true;
    });

    add("state machine", function(_n)
    {
        if (_n == 1)
        {
            events = [];
            player = rive_player_create(file, "", "");
            ok(player > 0, "the default player");
            same(rive_player_exists(player), true, "it exists");
            same(rive_player_get_width(player), 200, "width");
            rive_player_set_event_callback(player, function(_p, _name, _info) { array_push(events, [_p, _name, _info]); });
            same(rive_player_advance(player, 0), true, "the first step");
            repeat (12) rive_player_advance(player, 0.1);   // its first animation takes a second
            look(player, 50, 50);
            same(rive_player_advance(player, 0.1), false, "nothing moves");
            var _was = __rive_player_picture(player);
            rive_player_advance(player, 0.1);
            same(__rive_player_picture(player), _was, "the picture stays");

            same(rive_player_input_type(player, "speed"), RiveInput.Number, "speed");
            same(rive_player_input_type(player, "on"), RiveInput.Bool, "on");
            same(rive_player_input_type(player, "go"), RiveInput.Trigger, "go");
            same(rive_player_input_type(player, "none"), RiveInput.None, "none");
            same(rive_player_input_get(player, "speed"), 0, "speed at first");
            same(rive_player_input_get(player, "on"), false, "on at first");
            same(rive_player_input_set(player, "speed", 2), RiveError.Ok, "set speed");
            same(rive_player_input_get(player, "speed"), 2, "speed");
            same(rive_player_input_set(player, "on", true), RiveError.Ok, "set on");
            same(rive_player_input_get(player, "on"), true, "on");
            same(rive_player_input_set(player, "none", 1), RiveError.NotFound, "set none");
            same(rive_player_input_set(player, "speed", NaN), RiveError.InvalidArgument, "set to no number");
            same(rive_player_input_set(9999, "speed", 1), RiveError.InvalidHandle, "of no player");
            same(rive_player_advance(player, 0), true, "a changed input is a change");
            rive_player_advance(player, 0.5);
            near(rive_player_node_get(player, "box", RiveNode.X), 100, "it slides", 0.5);
            rive_player_input_set(player, "speed", 0);
            rive_player_advance(player, 0);
            rive_player_advance(player, 0.1);
            near(rive_player_node_get(player, "box", RiveNode.X), 50, "and rests again");

            same(array_length(events), 0, "no events so far");
            same(rive_player_input_fire(player, "go"), RiveError.Ok, "fire");
            repeat (8) rive_player_advance(player, 0.1);
            near(rive_player_node_get(player, "box", RiveNode.X), 50, "back again");
            return false;
        }
        if (_n < 4) return false;
        if (same(array_length(events), 1, "events"))
        {
            var _e = events[0];
            log("  " + json_stringify(_e));
            same(_e[0], player, "the event's player");
            same(_e[1], "Done", "its name");
            near(_e[2].properties.num, 2.5, "its number");
            same(_e[2].properties.text, "hi \"there\"", "its text");
            ok(_e[2].properties.yes == true, "its bool");
            ok(is_real(_e[2].delay), "its delay");
            ok(_e[2][$ "url"] == undefined, "it opens nothing");
        }
        same(rive_player_free(player), RiveError.Ok, "free");
        same(rive_player_free(player), RiveError.InvalidHandle, "free twice");
        same(rive_player_advance(player, 0.1), false, "a freed player");
        return true;
    });

    add("pointer", function(_n)
    {
        if (_n == 1)
        {
            events = [];
            player = make("Shapes");
            rive_player_set_event_callback(player, function(_p, _name, _info) { array_push(events, [_p, _name, _info]); });
            same(rive_player_hit_test(player, 150, 50), true, "on the ball");
            same(rive_player_hit_test(player, 175, 25), false, "beside the ball: its corner");
            same(rive_player_hit_test(player, 50, 50), false, "on the box, which does not listen");
            look(player, 200, 200);
            pixel(150, 50, c_lime, "the ball");
            pixel(50, 50, c_red, "the box");
            same(rive_player_pointer(player, RivePointer.Down, 150, 50, 0), RiveError.Ok, "press");
            rive_player_advance(player, 0.02);
            rive_player_advance(player, 0.02);
            same(rive_player_input_get(player, "pressed"), true, "it was felt");
            look(player, 200, 200);
            pixel(150, 50, c_blue, "the pressed ball");
            rive_player_pointer(player, RivePointer.Up, 150, 50, 0);
            rive_player_advance(player, 0.02);
            rive_player_advance(player, 0.02);
            same(rive_player_input_get(player, "pressed"), false, "and the end of it");
            look(player, 200, 200);
            pixel(150, 50, c_lime, "the ball again");
            // another finger, and one beside it
            rive_player_pointer(player, RivePointer.Down, 20, 190, 1);
            rive_player_advance(player, 0.02);
            same(rive_player_input_get(player, "pressed"), false, "a press beside it");
            rive_player_pointer(player, RivePointer.Down, 145, 55, 3);
            rive_player_advance(player, 0.02);
            same(rive_player_input_get(player, "pressed"), true, "another finger");
            rive_player_pointer(player, RivePointer.Exit, 145, 55, 3);
            same(rive_player_pointer(player, 9, 1, 1, 0), RiveError.InvalidArgument, "an unknown kind");
            same(rive_player_pointer(player, RivePointer.Move, NaN, 1, 0), RiveError.InvalidArgument, "no place");
            // where it was drawn: 200 x 200 in 400 x 200 is in the middle
            look(player, 400, 200);
            var _a = rive_player_to_artboard(player, 250, 50);
            near(_a.x, 150, "x on the artboard"); near(_a.y, 50, "y on the artboard");
            return false;
        }
        if (_n < 4) return false;
        if (same(array_length(events), 1, "clicks"))
        {
            same(events[0][1], "Page", "the click's event");
            same(events[0][2].url, "https://example.com/", "its page");
            ok(is_string(events[0][2].target), "where it opens");
        }
        rive_player_free(player);
        return true;
    });

    add("text", function(_n)
    {
        var _p = make("Text");
        same(rive_player_text_get(_p, "label"), "Hello", "text");
        look(_p, 300, 100);
        var _before = differ_empty();
        ok(_before > 0.5, "something is written");
        same(rive_player_text_set(_p, "label", "Hello, Zoé ñ!"), RiveError.Ok, "set text");
        same(rive_player_text_get(_p, "label"), "Hello, Zoé ñ!", "the new text");
        same(rive_player_advance(_p, 0), true, "a change");
        look(_p, 300, 100);
        ok(differ_empty() > _before * 1.5, "more is written");
        rive_player_text_set(_p, "label", "");
        rive_player_advance(_p, 0);
        look(_p, 300, 100);
        near(differ_empty(), 0, "nothing is written");
        same(rive_player_text_set(_p, "none", "x"), RiveError.NotFound, "no such text");
        same(rive_player_text_get(_p, "none"), "", "no such text's words");
        rive_player_text_set(_p, "label", 12);
        same(rive_player_text_get(_p, "label"), "12", "a number as text");
        rive_player_free(_p);
        return true;
    });
    add("nested artboards", function(_n)
    {
        var _p = make("Nested");
        same(rive_player_input_type(_p, "speed", "inner"), RiveInput.Number, "an inner input");
        same(rive_player_input_type(_p, "speed"), RiveInput.None, "it is not outside");
        same(rive_player_input_set(_p, "on", true, "inner"), RiveError.Ok, "set an inner input");
        same(rive_player_input_get(_p, "on", "inner"), true, "read it");
        repeat (3) rive_player_advance(_p, 0.05);
        look(_p, 200, 200);
        pixel(150, 50, c_blue, "the inner ball");
        same(rive_player_hit_test(_p, 150, 50), true, "the inner ball feels the pointer");
        same(rive_player_input_set(_p, "on", true, "nowhere"), RiveError.NotFound, "no such inner artboard");
        rive_player_free(_p);
        return true;
    });

    add("nodes and bones", function(_n)
    {
        var _p = make("Bones");
        near(rive_player_node_get(_p, "hand", RiveNode.WorldX), 150, "the hand's x", 0.1);
        near(rive_player_node_get(_p, "hand", RiveNode.WorldY), 100, "the hand's y", 0.1);
        same(rive_player_node_set(_p, "arm", RiveNode.Rotation, 90), RiveError.Ok, "turn the arm");
        near(rive_player_node_get(_p, "arm", RiveNode.Rotation), 90, "its rotation");
        rive_player_advance(_p, 0);
        near(rive_player_node_get(_p, "hand", RiveNode.WorldX), 100, "the hand's x then", 0.1);
        near(rive_player_node_get(_p, "hand", RiveNode.WorldY), 150, "the hand's y then", 0.1);
        look(_p, 200, 200);
        pixel(100, 150, c_fuchsia, "what the hand holds");
        pixel(150, 100, c_black, "where it was");
        same(rive_player_node_set(_p, "arm", RiveNode.X, 50), RiveError.Ok, "move the root bone");
        near(rive_player_node_get(_p, "arm", RiveNode.X), 50, "its x");
        same(rive_player_node_set(_p, "hand", RiveNode.X, 50), RiveError.WrongType, "a bone's place follows from the others");
        same(rive_player_node_set(_p, "hand", RiveNode.ScaleX, 2), RiveError.Ok, "but it can be stretched");
        same(rive_player_node_set(_p, "arm", RiveNode.WorldX, 1), RiveError.InvalidArgument, "world places are read only");
        same(rive_player_node_set(_p, "none", RiveNode.X, 1), RiveError.NotFound, "no such node");
        same(rive_player_node_get(_p, "none", RiveNode.X), 0, "no such node's x");
        rive_player_free(_p);
        return true;
    });

    add("data binding", function(_n)
    {
        if (_n == 1)
        {
            changes = [];
            player = make("Data");
            same(rive_player_data_set(player, "health", 5), RiveError.NotReady, "before rive_player_bind");
            same(rive_player_bind(player, "", ""), RiveError.Ok, "bind");
            same(rive_player_data_type(player, "health"), RiveData.Number, "health");
            same(rive_player_data_type(player, "title"), RiveData.String, "title");
            same(rive_player_data_type(player, "alive"), RiveData.Bool, "alive");
            same(rive_player_data_type(player, "tint"), RiveData.Color, "tint");
            same(rive_player_data_type(player, "mood"), RiveData.Enum, "mood");
            same(rive_player_data_type(player, "hit"), RiveData.Trigger, "hit");
            same(rive_player_data_type(player, "face"), RiveData.Image, "face");
            same(rive_player_data_type(player, "none"), RiveData.None, "none");
            same(rive_player_data_type(player, "none/none"), RiveData.None, "none in none");
            same(rive_player_data_get(player, "none"), undefined, "none's value");
            same(rive_player_bind(player, "Player", "Villain"), RiveError.Ok, "bind another");
            same(rive_player_data_get(player, "health"), 40, "the villain's health");
            same(rive_player_data_get(player, "title"), "Villain", "title");
            same(rive_player_data_get(player, "alive"), true, "alive");
            same(rive_player_data_get(player, "mood"), "angry", "mood");
            same(rive_player_data_get_color(player, "tint"), c_red, "tint");
            near(rive_player_data_get_alpha(player, "tint"), 1, "its alpha");
            same(rive_player_bind(player, "Player", "Nobody"), RiveError.NotFound, "bind nobody");
            same(rive_player_bind(player, "Nothing", ""), RiveError.NotFound, "bind nothing");
            same(rive_player_data_on_change(player, "health", function(_p, _path, _value) { array_push(changes, [_path, _value]); }), RiveError.Ok, "watch health");
            same(rive_player_data_on_change(player, "hit", function(_p, _path, _value) { array_push(changes, [_path, _value]); }), RiveError.Ok, "watch hit");
            same(rive_player_data_on_change(player, "none", function() {}), RiveError.NotFound, "watch none");
            rive_player_advance(player, 0);
            look(player, 200, 100);
            pixel(100, 25, c_red, "the bar, 40 wide");
            pixel(125, 25, c_black, "beside it");
            same(rive_player_data_set(player, "health", 90), RiveError.Ok, "set health");
            same(rive_player_data_set(player, "title", "Zoe"), RiveError.Ok, "set title");
            same(rive_player_data_set(player, "alive", false), RiveError.Ok, "set alive");
            same(rive_player_data_set(player, "mood", "asleep"), RiveError.Ok, "set mood");
            same(rive_player_data_get(player, "mood"), "asleep", "the new mood");
            same(rive_player_data_set(player, "mood", 0), RiveError.Ok, "set mood by number");
            same(rive_player_data_get(player, "mood"), "calm", "the mood again");
            same(rive_player_data_set(player, "mood", "hungry"), RiveError.InvalidArgument, "no such mood");
            same(rive_player_data_set(player, "mood", 7), RiveError.InvalidArgument, "no such number");
            same(rive_player_data_set_color(player, "tint", c_aqua, 0.5), RiveError.Ok, "set tint");
            same(rive_player_data_get_color(player, "tint"), c_aqua, "the new tint");
            near(rive_player_data_get_alpha(player, "tint"), 0.5, "its new alpha");
            same(rive_player_data_set(player, "title", 5), RiveError.WrongType, "a number for a text");
            same(rive_player_data_set(player, "health", "five"), RiveError.WrongType, "a text for a number");
            same(rive_player_data_get(player, "alive"), false, "alive then");
            same(rive_player_data_get(player, "title"), "Zoe", "title then");
            same(rive_player_data_fire(player, "hit"), RiveError.Ok, "fire hit");
            same(rive_player_advance(player, 0), true, "that is a change");
            look(player, 200, 100);
            pixel(125, 25, make_color_rgb(0, 128, 128), "the longer bar in half a colour");
            return false;
        }
        if (_n < 4) return false;
        var _health = 0, _hit = 0;
        for (var _i = 0; _i < array_length(changes); _i++)
        {
            if (changes[_i][0] == "health") { _health++; same(changes[_i][1], 90, "the watched health"); }
            if (changes[_i][0] == "hit") _hit++;
        }
        same(_health, 1, "changes of health");
        same(_hit, 1, "changes of hit");
        rive_player_free(player);
        // two players with values of their own
        var _a = make("Data"), _b = make("Data");
        rive_player_bind(_a, "", ""); rive_player_bind(_b, "", "");
        rive_player_data_set(_a, "health", 11); rive_player_data_set(_b, "health", 22);
        same(rive_player_data_get(_a, "health"), 11, "one player's health");
        same(rive_player_data_get(_b, "health"), 22, "the other's");
        rive_player_free(_a); rive_player_free(_b);
        return true;
    });

    add("pictures and fonts", function(_n)
    {
        var _kinds = ["png", "jpg", "webp"], _round = (_n - 1) div 20;
        if (_n == 1)
        {
            player = make("Pictures");
            look(player, 128, 64);
            pixel(96, 32, c_black, "nothing there yet");
            same(rive_file_set_asset(file, "none", "gmrive_test.png"), RiveError.NotFound, "no such picture");
            same(rive_file_set_asset(file, "later", "gmrive_nothing.png"), RiveError.NotFound, "no such file");
            same(rive_file_set_asset(file, "later", "gmrive_test.riv"), RiveError.InvalidData, "not a picture");
            same(rive_file_set_asset(file, "Noto", "gmrive_test.png"), RiveError.InvalidData, "not a font");
        }
        if (_round < 3)
        {
            var _in = (_n - 1) mod 20;
            if (_in == 0) same(rive_file_set_asset(file, "later", "gmrive_test." + _kinds[_round]), RiveError.Ok, _kinds[_round]);
            if (_in < 19) { rive_player_advance(player, 0); return false; }   // browsers take a moment to decode it
            same(look(player, 128, 64), RiveError.Ok, "draw it");
            for (var _i = 0; _i < 2; _i++)
            {
                var _x = 16 + _i * 64;
                pixel(_x + 8, 24, c_red, $"{_kinds[_round]} {_i}: red", 12);
                pixel(_x + 24, 24, c_lime, $"{_kinds[_round]} {_i}: green", 12);
                pixel(_x + 8, 40, c_blue, $"{_kinds[_round]} {_i}: blue", 12);
                pixel(_x + 24, 40, c_yellow, $"{_kinds[_round]} {_i}: yellow", 12);
            }
            return false;
        }
        rive_player_free(player);
        var _p = make("Data");
        rive_player_bind(_p, "", "");
        same(rive_player_data_set_image(_p, "face", "gmrive_test.png"), RiveError.Ok, "a picture for a view model");
        same(rive_player_data_set_image(_p, "health", "gmrive_test.png"), RiveError.WrongType, "a picture for a number");
        same(rive_player_data_set_image(_p, "face", "gmrive_test.riv"), RiveError.InvalidData, "no picture for a view model");
        rive_player_free(_p);
        return true;
    });

    add("fits", function(_n)
    {
        // where the artboard's corners go, 200 x 200 in 300 x 100: [fit, x and y of 0,0, x and y of 200,200]
        var _p = make("Shapes");
        var _want = [[RiveFit.Fill, 0, 0, 300, 100], [RiveFit.Contain, 100, 0, 200, 100], [RiveFit.Cover, 0, -100, 300, 200], [RiveFit.FitWidth, 0, -100, 300, 200],
                     [RiveFit.FitHeight, 100, 0, 200, 100], [RiveFit.None, 50, -50, 250, 150], [RiveFit.ScaleDown, 100, 0, 200, 100]];
        for (var _i = 0; _i < array_length(_want); _i++)
        {
            var _w = _want[_i];
            same(look(_p, 300, 100, c_black, _w[0]), RiveError.Ok, $"fit {_w[0]}");
            var _a = rive_player_to_artboard(_p, _w[1], _w[2]), _b = rive_player_to_artboard(_p, _w[3], _w[4]);
            near(_a.x, 0, $"fit {_w[0]} left"); near(_a.y, 0, $"fit {_w[0]} top"); near(_b.x, 200, $"fit {_w[0]} right"); near(_b.y, 200, $"fit {_w[0]} bottom");
            // the ball is at 150, 50: is it really drawn there?
            var _bx = _w[1] + (_w[3] - _w[1]) * 0.75, _by = _w[2] + (_w[4] - _w[2]) * 0.25;
            if (_by > 2) pixel(_bx, _by, c_lime, $"fit {_w[0]}: the ball");
        }
        look(_p, 300, 100, c_black, RiveFit.Contain, fa_left);
        pixel(75, 25, c_lime, "to the left");
        look(_p, 300, 100, c_black, RiveFit.Contain, fa_right);
        pixel(275, 25, c_lime, "to the right");
        look(_p, 300, 100, c_black, RiveFit.None, fa_left, fa_top);
        pixel(150, 50, c_lime, "to the top left");
        // a size of its own
        same(rive_player_set_size(_p, 400, 200), RiveError.Ok, "set size");
        same(rive_player_get_width(_p), 400, "the new width");
        same(rive_player_set_size(_p, 0, 200), RiveError.InvalidArgument, "no size");
        same(rive_player_reset_size(_p), RiveError.Ok, "reset size");
        same(rive_player_get_width(_p), 200, "the old width");
        look(_p, 320, 120, c_black, RiveFit.Layout);
        same(rive_player_get_width(_p), 320, "a layout takes the rectangle's width");
        same(rive_player_get_height(_p), 120, "and height");
        rive_player_free(_p);
        return true;
    });

    add("reference pictures", function(_n)
    {
        var _all = { shapes: 200, slide: 200, pressed: 300, text: 600, data: 400, pictures: 128, nested: 200, bones: 200, button: 640, hero: 512, run: 300, health: 420, loading: 240 };
        var _names = variable_struct_get_names(_all);
        if (_n == 1)
        {
            told = [];
            for (var _i = 0; _i < array_length(_names); _i++) refs[$ _names[_i]] = sprite_add($"gmrive_ref_{_names[_i]}.png", 1, false, false, 0, 0);
            var _done = function(_file, _good) { array_push(told, _good); };
            more = [rive_file_load("gmrive_button.riv", _done), rive_file_load("gmrive_hero.riv", _done), rive_file_load("gmrive_health.riv", _done), rive_file_load("gmrive_loading.riv", _done)];
            // the pictures artboard as it is in the file: without the picture that an earlier test gave
            clean_file = rive_file_load("gmrive_test.riv", _done);
            return false;
        }
        if (array_length(told) < 5 || _n < 20) return false;
        for (var _i = 0; _i < array_length(_names); _i++) if (!sprite_exists(refs[$ _names[_i]]) || sprite_get_width(refs[$ _names[_i]]) != _all[$ _names[_i]]) return false;
        var _p = make("Shapes");
        compare("shapes", _p, 200, 200);
        rive_player_input_set(_p, "speed", 2); rive_player_advance(_p, 0); rive_player_advance(_p, 0.25);
        compare("slide", _p, 200, 200);
        rive_player_free(_p);
        _p = make("Shapes");
        rive_player_pointer(_p, RivePointer.Down, 150, 50, 0); rive_player_advance(_p, 0.1); rive_player_advance(_p, 0.1);
        compare("pressed", _p, 300, 200);
        rive_player_free(_p);
        _p = make("Text");
        compare("text", _p, 600, 200);
        rive_player_free(_p);
        _p = make("Data");
        rive_player_bind(_p, "", ""); rive_player_data_set(_p, "health", 60); rive_player_data_set(_p, "title", "Zoe"); rive_player_advance(_p, 0); rive_player_advance(_p, 0.1);
        compare("data", _p, 400, 200);
        rive_player_free(_p);
        _p = rive_player_create(clean_file, "Pictures", ""); rive_player_advance(_p, 0);
        compare("pictures", _p, 128, 64);
        rive_player_free(_p);
        _p = make("Nested"); rive_player_advance(_p, 0.1);
        compare("nested", _p, 200, 200);
        rive_player_free(_p);
        _p = make("Bones");
        compare("bones", _p, 200, 200);
        rive_player_free(_p);
        _p = rive_player_create(more[0], "", ""); rive_player_advance(_p, 0);
        rive_player_pointer(_p, RivePointer.Move, 160, 50, 0); rive_player_advance(_p, 0.1); rive_player_advance(_p, 0.2);
        compare("button", _p, 640, 220);
        rive_player_free(_p);
        _p = rive_player_create(more[1], "", ""); rive_player_advance(_p, 0);
        rive_player_input_set(_p, "happy", true); rive_player_pointer(_p, RivePointer.Move, 390, 100, 0); rive_player_advance(_p, 0.05); rive_player_advance(_p, 0.5);
        compare("hero", _p, 512, 512);
        rive_player_free(_p);
        _p = rive_player_create(more[1], "", ""); rive_player_advance(_p, 0);
        rive_player_input_set(_p, "speed", 100); rive_player_advance(_p, 0.05); rive_player_advance(_p, 0.6);
        compare("run", _p, 300, 400, RiveFit.Cover);
        rive_player_free(_p);
        _p = rive_player_create(more[2], "", "");
        rive_player_bind(_p, "", ""); rive_player_data_set(_p, "health", 45); rive_player_data_set(_p, "title", "Hero"); rive_player_advance(_p, 0); rive_player_advance(_p, 0.1);
        compare("health", _p, 420, 110);
        rive_player_free(_p);
        _p = rive_player_create(more[3], "", ""); rive_player_advance(_p, 0);
        rive_player_input_set(_p, "progress", 70); rive_player_advance(_p, 0.05); rive_player_advance(_p, 0.4);
        compare("loading", _p, 240, 240);
        rive_player_free(_p);
        for (var _i = 0; _i < 4; _i++) rive_file_destroy(more[_i]);
        rive_file_destroy(clean_file);
        for (var _i = 0; _i < array_length(_names); _i++) sprite_delete(refs[$ _names[_i]]);
        log($"  worst: {string_format(worst, 0, 3)} of 255");
        return true;
    });

    add("beside the game's drawing", function(_n)
    {
        // see-through shapes over a colour. The triangle is half white, its line opaque yellow
        var _p = make("Shapes");
        look(_p, 200, 200, c_red);
        pixel(150, 155, make_color_rgb(255, 128, 128), "half white over red");
        pixel(100, 100, c_red, "nothing over red");
        pixel(150, 50, c_lime, "green over red");
        look(_p, 200, 200, c_red, RiveFit.Contain, fa_center, fa_middle, 0.5);
        pixel(150, 50, make_color_rgb(128, 128, 0), "half green over red");
        same(rive_player_get_surface(_p) != -1, true, "its surface");
        // the game's settings and target are as before
        gpu_push_state();
        gpu_set_blendmode(bm_add); gpu_set_colorwriteenable(true, true, false, true); gpu_set_tex_filter(false); gpu_set_scissor(0, 0, 50, 50);
        var _old = gpu_get_scissor(), _s = surface_create(100, 100);
        surface_set_target(_s);
        draw_clear_alpha(c_black, 1);
        gpu_set_colorwriteenable(true, true, false, true);
        rive_player_advance(_p, 0.1);
        rive_player_input_set(_p, "on", true); rive_player_advance(_p, 0.1);   // so that it is really drawn again
        rive_player_draw(_p, 0, 0, 100, 100);
        same(surface_get_target(), _s, "the target");
        var _w = gpu_get_colorwriteenable();
        same(_w[2], false, "the colour mask");
        same(gpu_get_tex_filter(), false, "the filter");
        draw_set_color(c_white); draw_rectangle(0, 80, 20, 100, false);
        gpu_set_colorwriteenable(true, true, true, true);
        surface_reset_target();
        gpu_pop_state();
        near(color_get_red(surface_getpixel(_s, 10, 90)), 255, "the game's rectangle: red");
        near(color_get_blue(surface_getpixel(_s, 10, 90)), 0, "its blue is masked");
        surface_free(_s);
        // GameMaker's own drawing still works afterwards
        if (surface_exists(surface)) surface_free(surface);
        surface = surface_create(64, 64);
        surface_set_target(surface);
        draw_clear(c_black);
        draw_set_color(c_orange); draw_rectangle(8, 8, 40, 40, false); draw_set_color(c_white);
        draw_primitive_begin(pr_trianglelist);
        draw_vertex_color(44, 44, c_aqua, 1); draw_vertex_color(64, 44, c_aqua, 1); draw_vertex_color(44, 64, c_aqua, 1);
        draw_primitive_end();
        surface_reset_target();
        pixel(20, 20, c_orange, "a rectangle of the game");
        pixel(48, 48, c_aqua, "a triangle of the game");
        rive_player_free(_p);
        return true;
    });

    add("layers", function(_n)
    {
        var _a = make("Shapes"), _b = make("Bones");
        same(rive_layer_add(_a, 0, 0), RiveError.InvalidArgument, "add without a layer");
        same(rive_layer_end(0, 0), RiveError.InvalidArgument, "end without a layer");
        if (surface_exists(surface)) surface_free(surface);
        surface = surface_create(400, 200);
        surface_set_target(surface);
        draw_clear(c_black);
        same(rive_layer_begin(400, 200), RiveError.Ok, "begin");
        same(rive_layer_begin(400, 200), RiveError.InvalidArgument, "begin twice");
        same(rive_layer_add(_a, 0, 0, 100, 100), RiveError.Ok, "add");
        same(rive_layer_add(_b, 200, 0), RiveError.Ok, "add another");
        same(rive_layer_add(_a, 100, 100, 50, 100, RiveFit.Cover), RiveError.Ok, "the first again, cut off");
        same(rive_layer_add(9999, 0, 0), RiveError.InvalidHandle, "add no player");
        same(rive_layer_end(0, 0), RiveError.Ok, "end");
        surface_reset_target();
        pixel(75, 25, c_lime, "the small ball");
        pixel(25, 25, c_red, "the small box");
        pixel(350, 100, c_fuchsia, "the bones' box");
        pixel(300, 50, c_black, "between them");
        pixel(98, 125, c_black, "cut off on the left");
        pixel(152, 125, c_black, "cut off on the right");
        near(rive_player_to_artboard(_b, 350, 100).x, 150, "a place in the layer");
        rive_player_free(_a); rive_player_free(_b);
        return true;
    });

    add("lost surfaces and sizes", function(_n)
    {
        var _p = make("Shapes");
        look(_p, 200, 200);
        surface_free(rive_player_get_surface(_p));
        same(rive_player_get_surface(_p), -1, "the surface is gone");
        same(look(_p, 200, 200), RiveError.Ok, "draw again");
        pixel(150, 50, c_lime, "it is there again");
        // big, small, odd
        var _sizes = [[1, 1], [33, 17], [1000, 700], [64, 64], [777, 333], [2048, 1024], [200, 200]];
        for (var _i = 0; _i < array_length(_sizes); _i++)
        {
            var _w = _sizes[_i][0], _h = _sizes[_i][1], _k = min(_w, _h) / 200;
            same(look(_p, _w, _h), RiveError.Ok, $"{_w} x {_h}");
            if (_w > 10) pixel((_w - 200 * _k) / 2 + 150 * _k, (_h - 200 * _k) / 2 + 50 * _k, c_lime, $"the ball in {_w} x {_h}");
        }
        rive_set_pixel_ratio(2);
        look(_p, 100, 100);
        same(surface_get_width(rive_player_get_surface(_p)), 200, "twice the pixels");
        pixel(75, 25, c_lime, "in the same place");
        rive_set_pixel_ratio(1);
        same(rive_player_draw(_p, 0, 0, 0, 0), RiveError.InvalidArgument, "no size");
        same(rive_player_draw(9999, 0, 0), RiveError.InvalidHandle, "no player");
        rive_player_free(_p);
        return true;
    });

    add("many of them", function(_n)
    {
        // files that end before their players
        if (_n == 1) { told = []; made = []; var _done = function(_file, _good) { array_push(told, _good); }; repeat (20) array_push(made, rive_file_load("gmrive_hero.riv", _done)); return false; }
        if (array_length(told) < 20) return false;
        var _all = [];
        for (var _i = 0; _i < 20; _i++) { repeat (10) array_push(_all, rive_player_create(made[_i], "", "")); rive_file_destroy(made[_i]); }
        var _good = 0, _drawn = 0;
        for (var _i = 0; _i < 200; _i++) if (rive_player_advance(_all[_i], 0.1)) _good++;
        same(_good, 200, "players of files that are gone");
        for (var _i = 0; _i < 200; _i += 20) if (look(_all[_i], 64, 64) == RiveError.Ok) _drawn++;
        same(_drawn, 10, "drawn");
        var _t = get_timer();
        repeat (20) for (var _i = 0; _i < 200; _i++) rive_player_advance(_all[_i], 1 / 60);
        log($"  200 characters: {(get_timer() - _t) / 20000} ms a step");
        for (var _i = 0; _i < 200; _i++) rive_player_free(_all[_i]);
        same(rive_player_create(made[0], "", ""), 0, "a player of a file that is gone");
        same(array_length(variable_struct_get_names(__rive().players)), 0, "nothing is left");
        return true;
    });

    add("speed", function(_n)
    {
        if (_n == 1) { told = []; crowd = []; speed_file = rive_file_load("gmrive_hero.riv", function(_file, _good) { array_push(told, _good); }); return false; }
        if (array_length(told) < 1) return false;
        if (array_length(crowd) == 0)
        {
            repeat (50) { var _p = rive_player_create(speed_file, "", ""); rive_player_input_set(_p, "speed", 80); array_push(crowd, _p); }
            spent = 0; first = _n; if (surface_exists(surface)) surface_free(surface); surface = surface_create(1000, 500);
        }
        var _t = get_timer();
        surface_set_target(surface);
        rive_layer_begin(1000, 500);
        for (var _i = 0; _i < 50; _i++) { rive_player_advance(crowd[_i], 1 / 60); rive_layer_add(crowd[_i], _i mod 10 * 100, (_i div 10) * 100, 100, 100); }
        var _r = rive_layer_end(0, 0);
        surface_reset_target();
        if (_n > first + 5) spent += get_timer() - _t;
        if (_n < first + 45) return false;
        same(_r, RiveError.Ok, "a crowd");
        log($"  50 characters in a layer: {string_format(spent / 40000, 0, 2)} ms a frame for the script and Rive");
        for (var _i = 0; _i < 50; _i++) rive_player_free(crowd[_i]);
        rive_file_destroy(speed_file);
        return true;
    });

    add("start again", function(_n)
    {
        if (_n == 1) { rounds = 0; told = [true]; }
        if (array_length(told) < 1) return false;
        var _p = make("Shapes");
        same(look(_p, 200, 200), RiveError.Ok, "draw");
        pixel(150, 50, c_lime, "the ball");
        pixel(50, 50, c_red, "the box");
        if (rounds == 3) { rive_player_free(_p); return true; }
        rounds++;
        same(rive_end(), RiveError.Ok, "end");
        same(rive_player_exists(_p), false, "the player is gone");
        same(rive_file_get_state(file), RiveFileState.None, "the file too");
        same(look(_p, 100, 100), RiveError.InvalidHandle, "it can't be drawn");
        same(rive_init(), RiveError.Ok, "start");
        told = [];
        file = rive_file_load("gmrive_test.riv", function(_file, _good) { array_push(told, _good); });
        ok(file > 0, "the file");
        return false;
    });

    add("the demo", function(_n)
    {
        // a page every 100 frames
        var _pages = ["menu", "hero", "health", "loading", "crowd", "dragon", "dragon_eye", "dragon_wall", "cockpit"], _k = (_n - 1) div 100, _in = (_n - 1) mod 100, _d = obj_rive_demo;
        if (_n == 1) { if (surface_exists(surface)) surface_free(surface); rive_end(); _d.start(); _d.want = ""; }
        if (_d.waiting > 0) { frames = 1; return false; }
        if (_k < 9)
        {
            if (_in == 1 && (_k < 6 || _k == 8)) _d.want = _pages[_k];
            if (_in > 4 && _d.page != undefined)
            {
                if (_k == 1 && _in == 6) { _d.page.speed_slider.value = 90; _d.page.happy = true; rive_player_input_set(_d.page.hero, "happy", true); }
                if (_k == 2 && _in == 80) { _d.page.hit(0); _d.page.hit(1); }
                if (_in == 6 && _k < 5) ok(_d.page.title != "", "page " + _pages[_k]);
                if (_k == 5 && _in == 30) _d.page.fire();
                if (_k == 5 && _in == 92) same(_d.page.flames, 1, "the dragon spits fire");
                if (_k == 6 && _in == 5) { _d.page.go(62); _d.page.zoom = 58; }
                if (_k == 7 && _in == 5) { _d.page.go(0.2); _d.page.zoom = 0.25; }
                if (_k == 7 && _in == 92) same(array_length(_d.page.wall), 24, "the wall");
                if (_k == 8)
                {
                    var _p = _d.page;
                    if (_in == 10) { _p.struck({ r: 2, x: 0, y: 2, z: 0 }); ok(_p.shield < 80, "a hit costs shield"); }
                    if (_in == 20 || _in == 22)
                    {
                        // SHIELD, a button of Rive, is pressed through the 3D picture
                        var _at = _p.on_picture(_p.s_charge.at.o);
                        ok(_p.touch(_at[0] / RV_W * 2 - 1, 1 - _at[1] / RV_H * 2, _in == 20, _in == 22), "the pointer is on the button");
                    }
                    if (_in == 40) ok(_p.charge_ready < 1, "the button was clicked");
                    if (_in == 41) { _p.wait = 0; _p.lock = _p.new_rock(0, 50, 6, 1.5); _p.fire(); }
                    if (_in == 90) ok(_p.kills > 0, "the shot hits the rock");
                }
            }
            if (_in == 92) { ok(_d.page != undefined, "page " + _pages[_k]); _d.shot = _pages[_k]; shot_time = get_timer(); }
            // browsers and phones: somebody outside takes the picture when the line "shot" comes
            if (_in == 95 && (web || os_type == os_android) && get_timer() - shot_time < 4000000) frames--;
            return false;
        }
        _d.open("");
        same(rive_end(), RiveError.Ok, "end");
        return true;
    });
}
