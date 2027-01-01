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

function rv_ease(_a, _b, _v) { _v = clamp((_v - _a) / (_b - _a), 0, 1); return _v * _v * _v * (_v * (6 * _v - 15) + 10); }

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

/// The dragon: a scene of one .riv file (gmrive_dragon.riv). The pointer leads its look, a click makes it spit fire.
/// Vectors have no pixels: the camera dives 62 times deep into its eye. And a wall of 25, each with its own state machine.
function RvDragon() : RvPage("") constructor
{
    dragon = add(rive_player_create(obj_rive_demo.file_dragon, "", ""));
    wall = [];              // the 24 others: { player, i, j }
    flames = 0;
    lit = 0;
    zoom = 1;               // how big it is now
    goal = 1;
    deepest = 62;
    ms = 0;
    many = 0;               // 0 to 1: how much of the wall's colours
    film_time = -1;
    cursor = undefined;
    u_wall = shader_get_uniform(shd_rive_colours, "u_wall");
    u_much = shader_get_uniform(shd_rive_colours, "u_much");
    // the film's pointer walks through these places: time, x, y
    path = [[8.6, 640, 330], [9.6, 300, 200], [10.8, 1010, 160], [11.8, 1100, 520], [12.8, 560, 620], [13.6, 330, 420], [14.4, 640, 250], [17.4, 640, 250], [18.4, 960, 300], [20, 640, 330], [21.6, 330, 200], [23, 980, 480], [24.6, 640, 330], [31, 640, 330]];
    rive_player_set_event_callback(dragon, method(self, function(_player, _name, _info) { if (_name == "Flame") flames++; else if (_name == "Lit") lit++; }));
    array_push(buttons, new RvButton(20, 634, 200, "Its eye", function() { obj_rive_demo.page.go(62); }));
    array_push(buttons, new RvButton(230, 634, 200, "25 dragons", function() { obj_rive_demo.page.go(0.2); }));
    array_push(buttons, new RvButton(1060, 634, 200, "Fire!", function() { obj_rive_demo.page.fire(); }));
    go = method(self, rv_dragon_go);
    fire = method(self, rv_dragon_fire);
    fill_wall = method(self, rv_dragon_fill_wall);
    move = method(self, rv_dragon_move);
    look = method(self, rv_dragon_look);
    step = method(self, rv_dragon_step);
    draw = method(self, rv_dragon_draw);
    draw_cursor = method(self, rv_dragon_draw_cursor);
    film = method(self, rv_dragon_film);
}

// The functions of the dragon's page. They run in its struct
function rv_dragon_go(_zoom) { goal = abs(goal - _zoom) < 0.01 ? 1 : _zoom; }
function rv_dragon_fire()
{
    rive_player_input_fire(dragon, "fire");
    for (var _i = 0; _i < array_length(wall); _i++) wall[_i].wait = 0.12 * point_distance(0, 0, wall[_i].i, wall[_i].j) + 0.05;
}

function rv_dragon_fill_wall()
{
    if (array_length(wall) > 0) return;
    for (var _j = -2; _j <= 2; _j++) for (var _i = -2; _i <= 2; _i++)
    {
        if (_i == 0 && _j == 0) continue;
        var _p = add(rive_player_create(obj_rive_demo.file_dragon, "", ""));
        rive_player_advance(_p, 0);
        rive_player_advance(_p, ((_i * 7 + _j * 13 + 60) mod 16) / 2);      // not all in step
        array_push(wall, { player: _p, i: _i, j: _j, wait: -1 });
    }
}

/// Everything but the pointer
function rv_dragon_move(_seconds)
{
    var _t = get_timer();
    rive_player_input_set(dragon, "stare", goal > 1.5 || zoom > 1.5);
    rive_player_advance(dragon, _seconds);
    if (zoom < 0.98 || goal < 0.98) fill_wall();
    many = clamp((0.9 - zoom) / 0.5, 0, 1);
    if (zoom < 0.98) for (var _i = 0; _i < array_length(wall); _i++)
    {
        var _w = wall[_i];
        if (_w.wait >= 0) { _w.wait -= _seconds; if (_w.wait < 0) rive_player_input_fire(_w.player, "fire"); }
        rive_player_advance(_w.player, _seconds);
    }
    ms = lerp(ms, (get_timer() - _t) / 1000, 0.05);
}

/// Where the pointer is, on the middle dragon's artboard, for all of them
function rv_dragon_look(_x, _y)
{
    rive_player_pointer(dragon, RivePointer.Move, clamp(_x, 1, 1279), clamp(_y, 1, 719), 0);
    for (var _i = 0; _i < array_length(wall); _i++)
    {
        var _w = wall[_i];
        rive_player_pointer(_w.player, RivePointer.Move, clamp(_x - _w.i * 1310, 1, 1279), clamp(_y - _w.j * 750, 1, 719), 0);
    }
}

function rv_dragon_step(_seconds)
{
    if (film_time >= 0) return;
    base_step(_seconds);
    zoom *= exp(clamp(ln(goal / zoom), -1.3 * _seconds, 1.3 * _seconds));
    var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
    if (zoom > 1.5 || goal > 1.5) look(640, 330);
    else
    {
        var _at = rive_player_to_artboard(dragon, _mx, _my);
        look(_at.x, _at.y);
        var _free = true;
        for (var _i = 0; _i < array_length(buttons); _i++) if (point_in_rectangle(_mx, _my, buttons[_i].x, buttons[_i].y, buttons[_i].x + buttons[_i].w, buttons[_i].y + buttons[_i].h)) _free = false;
        if (_free && device_mouse_check_button_pressed(0, mb_left)) fire();
    }
    move(_seconds);
}

function rv_dragon_draw()
{
    // the place in the eye that stays in the middle when the camera has arrived
    var _k = zoom <= 1 ? 1 : (1 / zoom - 1 / deepest) / (1 - 1 / deepest);
    var _cx = lerp(585.5, 640, _k), _cy = lerp(277, 360, _k);
    var _x = RV_W / 2 - _cx * zoom, _y = RV_H / 2 - _cy * zoom, _w = 1280 * zoom, _h = 720 * zoom;
    draw_clear(#0a0a1c);
    if (many > 0)
    {
        // before the layer begins: on Linux the values didn't arrive when they were set after Rive had drawn
        shader_set(shd_rive_colours);
        shader_set_uniform_f(u_wall, (_x - 15 * zoom) / RV_W, (_y - 15 * zoom) / RV_H, 1310 * zoom / RV_W, 750 * zoom / RV_H);
        shader_set_uniform_f(u_much, many);
    }
    if (rive_layer_begin(RV_W, RV_H) == RiveError.Ok)
    {
        if (zoom < 0.98) for (var _i = 0; _i < array_length(wall); _i++)
        {
            var _o = wall[_i], _ox = _x + _o.i * 1310 * zoom, _oy = _y + _o.j * 750 * zoom;
            if (_ox < RV_W && _oy < RV_H && _ox + _w > 0 && _oy + _h > 0) rive_layer_add(_o.player, _ox, _oy, _w, _h, RiveFit.Fill);
        }
        rive_layer_add(dragon, _x, _y, _w, _h, RiveFit.Fill);
        rive_layer_end(0, 0);
    }
    if (many > 0) shader_reset();
    if (film_time >= 0)
    {
        if (cursor != undefined) draw_cursor();
        return;
    }
    base_draw();
    var _say = "Move the pointer. Click!";
    // no ? : inside another one: GameMaker's VM then loses the functions that come after
    if (zoom > 1.01) _say = string_format(zoom, 0, 1) + " times bigger, and still sharp";
    if (zoom < 0.98) _say = "25 state machines: " + string_format(ms, 0, 2) + " ms, " + string(fps) + " frames per second";
    draw_set_alpha(0.6);
    draw_set_colour(#14102c);
    draw_roundrect_ext(RV_W - 36 - string_width(_say) * 1.3, 10, RV_W - 8, 46, 18, 18, false);
    draw_set_alpha(1);
    rv_text(RV_W - 20, 28, _say, c_white, 1.3, fa_right);
}

function rv_dragon_draw_cursor()
{
    var _s = 1.5 - 0.3 * cursor.press, _f = [[0, 0], [0, 17], [4, 13.2], [7, 19.6], [9.8, 18.4], [7, 12.2], [12.4, 12]];
    for (var _pass = 0; _pass < 2; _pass++)
    {
        draw_set_colour(_pass == 0 ? #14102c : c_white);
        if (_pass == 0) for (var _i = 0; _i < 7; _i++) { var _a = _f[_i], _b = _f[(_i + 1) mod 7]; draw_line_width(cursor.x + _a[0] * _s, cursor.y + _a[1] * _s, cursor.x + _b[0] * _s, cursor.y + _b[1] * _s, 5); draw_circle(cursor.x + _a[0] * _s, cursor.y + _a[1] * _s, 2.4, false); }
        else
        {
            draw_primitive_begin(pr_trianglelist);
            var _t = [0, 1, 2, 0, 2, 5, 0, 5, 6, 2, 3, 4, 2, 4, 5];
            for (var _i = 0; _i < 15; _i++) draw_vertex(cursor.x + _f[_t[_i]][0] * _s, cursor.y + _f[_t[_i]][1] * _s);
            draw_primitive_end();
        }
    }
    draw_set_colour(c_white);
}

/// The film: 30 seconds, in steps of 1/30. The end is the beginning again
function rv_dragon_film(_t)
{
    var _first = film_time < 0;
    film_time = _t;
    var _deep = ln(deepest), _far = ln(0.2);
    zoom = exp(_deep * (1 - rv_ease(2.2, 8.6, _t)) + _far * rv_ease(18.6, 21.4, _t) - _far * rv_ease(24.6, 26.6, _t) + _deep * rv_ease(26, 30, _t));
    goal = 1;
    if (_t < 8 || _t > 25.6) goal = 62;
    else if (_t > 18) goal = 0.2;
    var _x = 640, _y = 330;
    for (var _i = 0; _i < array_length(path) - 1; _i++) if (_t >= path[_i][0] && _t < path[_i + 1][0])
    {
        var _e = rv_ease(path[_i][0], path[_i + 1][0], _t);
        _x = lerp(path[_i][1], path[_i + 1][1], _e);
        _y = lerp(path[_i][2], path[_i + 1][2], _e);
    }
    cursor = undefined;
    if (_t > 9 && _t < 24.4) cursor = { x: _x, y: _y, press: max(0, 1 - abs(_t - 14.7) * 6, 1 - abs(_t - 21.6) * 6) };
    if (_t > 18.6 && zoom < 1) look(640 + (_x - 640) / zoom, 360 + (_y - 360) / zoom); else look(_x, _y);
    if (abs(_t - 14.7) < obj_rive_demo.film_step * 0.5 || abs(_t - 21.6) < obj_rive_demo.film_step * 0.5) fire();
    if (_first) for (var _i = 0; _i < 40; _i++) move(1 / 30);
    move(obj_rive_demo.film_step);
}

function RvMenu() : RvPage("GMRive") constructor
{
    buttons[0].clean();
    buttons = [
        new RvButton(255, 150, 370, "Spaceship", function() { obj_rive_demo.want = "cockpit"; }),
        new RvButton(655, 470, 370, "Dragon", function() { obj_rive_demo.want = "dragon"; }),
        new RvButton(655, 150, 370, "Cookies", function() { obj_rive_demo.want = "monster"; }),
        new RvButton(255, 310, 370, "Health bars", function() { obj_rive_demo.want = "health"; }),
        new RvButton(655, 310, 370, "Cards", function() { obj_rive_demo.want = "cards"; }),
        new RvButton(255, 470, 370, "A crowd", function() { obj_rive_demo.want = "party"; }),
        new RvButton(300, 606, 250, "Character", function() { obj_rive_demo.want = "hero"; }),
        new RvButton(730, 606, 250, "Loading", function() { obj_rive_demo.want = "loading"; })];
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
