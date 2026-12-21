// The demo's pages. All pictures are .riv files made by tools/riv/make_files.py.
#macro RV_W 1280
#macro RV_H 720
#macro RV_AUTOTEST false   // the test scripts turn it on where a game gets no environment variables

function rv_text(_x, _y, _t, _colour = c_white, _size = 1.4, _align = fa_left)
{
    draw_set_halign(_align); draw_set_valign(fa_middle);
    draw_set_colour(_colour); draw_text_transformed(_x, _y, _t, _size, _size, 0);
    draw_set_halign(fa_left); draw_set_valign(fa_top); draw_set_colour(c_white);
}

/// A button made in Rive (gmrive_button.riv): it feels the pointer by itself, and tells when it was clicked
function RvButton(_x, _y, _w, _label, _action) constructor
{
    x = _x; y = _y; w = _w; h = _w * 110 / 320; action = _action; clicked = false;
    player = rive_player_create(obj_rive_demo.file_button, "", "");
    rive_player_text_set(player, "label", _label);
    rive_player_set_event_callback(player, method(self, function(_player, _name, _info) { if (_name == "Clicked") clicked = true; }));
    static step = function(_seconds)
    {
        rive_player_pointers(player, true);
        rive_player_advance(player, _seconds);
        if (!clicked) return;
        clicked = false;
        action();
    };
    static draw = function() { rive_player_draw(player, x, y, w, h); };
    static clean = function() { rive_player_free(player); };
}

/// A slider from 0 to 100, without Rive
function RvSlider(_x, _y, _w, _label, _value) constructor
{
    x = _x; y = _y; w = _w; label = _label; value = _value; held = false;
    static step = function()
    {
        var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
        if (device_mouse_check_button_pressed(0, mb_left) && point_in_rectangle(_mx, _my, x - 20, y - 24, x + w + 20, y + 24)) held = true;
        if (!device_mouse_check_button(0, mb_left)) held = false;
        if (held) value = clamp((_mx - x) / w, 0, 1) * 100;
    };
    static draw = function()
    {
        rv_text(x, y - 36, $"{label}: {round(value)}");
        draw_set_colour(#3a4560); draw_roundrect(x, y - 5, x + w, y + 5, false);
        draw_set_colour(#9a7bff); draw_roundrect(x, y - 5, x + w * value / 100, y + 5, false); draw_circle(x + w * value / 100, y, 15, false);
        draw_set_colour(c_white);
    };
}

/// A page: its buttons, and what it adds. "< Back to menu" is on every one
function RvPage(_title) constructor
{
    title = _title;
    buttons = [new RvButton(20, 16, 230, "< Menu", function() { obj_rive_demo.want = "menu"; })];
    players = [];
    static add = function(_player) { array_push(players, _player); return _player; };
    static base_step = function(_seconds)
    {
        for (var _i = 0; _i < array_length(buttons); _i++) buttons[_i].step(_seconds);
    };
    static base_draw = function()
    {
        rv_text(RV_W / 2, 52, title, c_white, 2, fa_center);
        for (var _i = 0; _i < array_length(buttons); _i++) buttons[_i].draw();
    };
    static clean = function()
    {
        for (var _i = 0; _i < array_length(buttons); _i++) buttons[_i].clean();
        for (var _i = 0; _i < array_length(players); _i++) rive_player_free(players[_i]);
    };
}

function RvMenu() : RvPage("GMRive") constructor
{
    buttons[0].clean();
    buttons = [
        new RvButton(420, 130, 440, "Character", function() { obj_rive_demo.want = "hero"; }),
        new RvButton(420, 266, 440, "Health bars", function() { obj_rive_demo.want = "health"; }),
        new RvButton(420, 402, 440, "Loading", function() { obj_rive_demo.want = "loading"; }),
        new RvButton(420, 538, 440, "A crowd", function() { obj_rive_demo.want = "crowd"; })];
    static step = function(_seconds) { base_step(_seconds); };
    static draw = function()
    {
        base_draw();
        rv_text(RV_W / 2, 102, "Every button is a Rive state machine that feels the pointer by itself", #9fb0c0, 1.3, fa_center);
        rv_text(RV_W / 2, 704, $"GMRive {rive_get_version()}   Rive {rive_get_runtime_version()}   {rive_get_renderer()}", #6f8090, 1, fa_center);
    };
}

function RvHero() : RvPage("Character") constructor
{
    hero = add(rive_player_create(obj_rive_demo.file_hero, "", ""));
    landed = 0;
    happy = false;
    rive_player_set_event_callback(hero, method(self, function(_player, _name, _info) { if (_name == "Landed") landed++; }));
    speed_slider = new RvSlider(900, 300, 300, "Input \"speed\"", 0);
    array_push(buttons, new RvButton(890, 380, 320, "Jump", function() { rive_player_input_fire(obj_rive_demo.page.hero, "jump"); }));
    array_push(buttons, new RvButton(890, 500, 320, "Smile", function()
    {
        var _p = obj_rive_demo.page;
        _p.happy = !_p.happy;
        rive_player_input_set(_p.hero, "happy", _p.happy);
    }));
    static step = function(_seconds)
    {
        base_step(_seconds);
        speed_slider.step();
        rive_player_input_set(hero, "speed", speed_slider.value);
        rive_player_pointers(hero, true);
        rive_player_advance(hero, _seconds);
    };
    static draw = function()
    {
        base_draw();
        rive_player_draw(hero, 180, 110, 580, 580);
        speed_slider.draw();
        rv_text(900, 170, "The eyes follow the pointer.");
        rv_text(900, 200, $"Event \"Landed\": {landed} times");
    };
}

function RvHealth() : RvPage("Health bars (data binding)") constructor
{
    bars = [];
    wanted = [100, 70, 45];
    var _names = ["Ana", "Bruno", "Zoe"], _tints = [make_color_rgb(87, 217, 119), make_color_rgb(90, 176, 255), make_color_rgb(255, 138, 94)];
    for (var _i = 0; _i < 3; _i++)
    {
        var _p = add(rive_player_create(obj_rive_demo.file_health, "", ""));
        rive_player_bind(_p, "", "");
        rive_player_data_set(_p, "title", _names[_i]);
        rive_player_data_set_color(_p, "tint", _tints[_i]);
        rive_player_data_set(_p, "health", wanted[_i]);
        array_push(bars, _p);
    }
    shown = [100, 70, 45];
    array_push(buttons, new RvButton(800, 160, 300, "Hit", function() { obj_rive_demo.page.hit(0); }));
    array_push(buttons, new RvButton(800, 330, 300, "Hit", function() { obj_rive_demo.page.hit(1); }));
    array_push(buttons, new RvButton(800, 500, 300, "Hit", function() { obj_rive_demo.page.hit(2); }));
    // all static functions of a constructor in one place: GameMaker's VM skips a second group
    static hit = function(_i)
    {
        wanted[_i] = wanted[_i] <= 0 ? 100 : max(0, wanted[_i] - 20);
        rive_player_input_fire(bars[_i], "hit");
    };
    static step = function(_seconds)
    {
        base_step(_seconds);
        for (var _i = 0; _i < 3; _i++)
        {
            if (shown[_i] != wanted[_i])
            {
                shown[_i] += (wanted[_i] - shown[_i]) * (1 - exp(-9 * _seconds));
                if (abs(shown[_i] - wanted[_i]) < 0.1) shown[_i] = wanted[_i];
                rive_player_data_set(bars[_i], "health", shown[_i]);
            }
            rive_player_advance(bars[_i], _seconds);
        }
    };
    static draw = function()
    {
        base_draw();
        for (var _i = 0; _i < 3; _i++) rive_player_draw(bars[_i], 180, 140 + _i * 170, 540, 142);
    };
}

function RvLoading() : RvPage("Loading") constructor
{
    ring = add(rive_player_create(obj_rive_demo.file_loading, "", ""));
    progress = 0;
    static step = function(_seconds)
    {
        base_step(_seconds);
        progress += _seconds * 25;
        if (progress > 130) progress = 0;
        rive_player_input_set(ring, "progress", min(progress, 100));
        rive_player_advance(ring, _seconds);
    };
    static draw = function()
    {
        base_draw();
        rive_player_draw(ring, 440, 130, 400, 400);
        rv_text(RV_W / 2, 600, progress < 100 ? $"{floor(min(progress, 100))} %" : "Ready!", c_white, 3, fa_center);
    };
}

function RvCrowd(_count = 60) : RvPage("A crowd: many players in one layer") constructor
{
    crowd = [];
    ms = 0;
    for (var _i = 0; _i < _count; _i++)
    {
        var _p = add(rive_player_create(obj_rive_demo.file_hero, "", ""));
        rive_player_input_set(_p, "speed", (_i * 37) mod 101);
        rive_player_input_set(_p, "happy", _i mod 3 == 0);
        rive_player_advance(_p, (_i * 13 mod 50) / 100);
        array_push(crowd, _p);
    }
    static step = function(_seconds)
    {
        base_step(_seconds);
        var _t = get_timer(), _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
        for (var _i = 0; _i < array_length(crowd); _i++)
        {
            var _at = rive_player_to_artboard(crowd[_i], _mx, _my - 130);
            rive_player_pointer(crowd[_i], RivePointer.Move, clamp(_at.x, 1, 399), clamp(_at.y, 1, 399), 0);
            rive_player_advance(crowd[_i], _seconds);
        }
        ms = lerp(ms, (get_timer() - _t) / 1000, 0.05);
    };
    static draw = function()
    {
        base_draw();
        if (rive_layer_begin(RV_W, 570) == RiveError.Ok)
        {
            for (var _i = 0; _i < array_length(crowd); _i++) rive_layer_add(crowd[_i], 40 + _i mod 12 * 100, floor(_i / 12) * 112, 100, 112);
            rive_layer_end(0, 130);
        }
        rv_text(RV_W - 20, 700, $"{array_length(crowd)} characters, {fps} frames per second, {string_format(ms, 0, 2)} ms to animate them", #9fb0c0, 1.2, fa_right);
    };
}
