// Three pages with one file, gmrive_monsters.riv (made by tools/riv/monsters.py): monsters that want a cookie, a crowd with a ball, playing cards.
// The colours, names and numbers come from here, through data binding.

function rv_pairs() { static _l = [[ #8a5cff, #43e8c8], [ #ff7a2e, #ffd23c], [ #22b8f0, #ff6aa8], [ #ff4f8a, #ffe066], [ #5ccf4a, #ff9c3a], [ #ffc01e, #f0506a], [ #16b8a0, #ffb0e0], [ #e8403c, #7ae0ff], [ #5a6cff, #a8ff6a], [ #c04ce0, #ffb43c]]; return _l; }

/// A player of an artboard of the file, in the page's list
function rv_monster_new(_page, _board, _pair = undefined, _kind = 0)
{
    var _p = _page.add(rive_player_create(obj_rive_demo.file_monsters, _board, ""));
    if (_pair != undefined)
    {
        rive_player_bind(_p, "", "");
        rive_player_data_set_color(_p, "tint", _pair[0]);
        rive_player_data_set_color(_p, "trim", _pair[1]);
        rive_player_input_set(_p, "kind", _kind);
    }
    rive_player_advance(_p, 0);
    return _p;
}

/// A monster that looks at a place of the picture. m: { player, x, y (where it stands), s (its size) }
function rv_monster_look(_m, _x, _y, _touched)
{
    var _dx = (_x - _m.x) / _m.s, _dy = (_y - _m.y) / _m.s + 255, _d = max(1, point_distance(0, 0, _dx, _dy)), _k = min(_d, 285) / _d;
    rive_player_pointer(_m.player, RivePointer.Move, 380 + _dx * _k, 465 + _dy * _k, 0);
    // its listener says "over" when that place is on its fur; here only a real touch counts
    rive_player_input_set(_m.player, "over", _touched);
}

function rv_monster_draw(_m, _hop = 0) { rive_layer_add(_m.player, _m.x - 380 * _m.s, _m.y - 720 * _m.s - _hop, 760 * _m.s, 760 * _m.s); }

/// A picture of the file that turns. Its middle at x, y
function rv_turned(_player, _x, _y, _size, _angle)
{
    var _old = matrix_get(matrix_world);
    matrix_set(matrix_world, matrix_build(_x, _y, 0, 0, 0, _angle, 1, 1, 1));
    rive_player_draw(_player, -_size / 2, -_size / 2, _size, _size);
    matrix_set(matrix_world, _old);
}

// ---------------------------------------------------------------------------------------------------- the cookie

/// Three monsters. They look at the cookie in your hand, open their mouths when it comes near, and eat it. Without one the hand tickles
function RvMonster() : RvPage("") constructor
{
    wall = rv_monster_new(self, "Room");
    cookie = rv_monster_new(self, "Cookie");
    hand = rv_monster_new(self, "Hand");
    var _c = rv_pairs();
    three = [
        { player: rv_monster_new(self, "Monster", _c[1], 1), x: 262, y: 618, s: 0.80, full: 0 },
        { player: rv_monster_new(self, "Monster", _c[2], 2), x: 1018, y: 618, s: 0.80, full: 0 },
        { player: rv_monster_new(self, "Monster", _c[0], 0), x: 640, y: 676, s: 1.06, full: 0 }];
    for (var _i = 0; _i < 3; _i++) rive_player_advance(three[_i].player, _i * 0.7);
    crumbs = [];
    at = [640, 200]; has = true; bare = 0; spin = 0;
    film_time = -1;
    // the film's hand: time, x, y
    path = [[0, 120, 250], [0.9, 420, 130], [1.7, 900, 150], [2.5, 642, 488], [3.0, 660, 250], [3.3, 560, 120], [4.3, 262, 470], [4.8, 400, 250], [5.2, 800, 130], [6.2, 1018, 470], [6.8, 900, 330], [7.5, 660, 420], [7.8, 600, 440], [8.1, 690, 430], [8.4, 610, 445], [8.7, 680, 430], [9.3, 760, 300], [11, 1000, 200]];
    array_push(buttons, new RvButton(1060, 634, 200, "Jump", function() { with (obj_rive_demo.page) for (var _i = 0; _i < 3; _i++) rive_player_input_fire(three[_i].player, "jump"); }));
    play = method(self, rv_cookie_play);
    step = method(self, rv_cookie_step);
    draw = method(self, rv_cookie_draw);
    film = method(self, rv_cookie_film);
}

/// _down: the hand pokes now
function rv_cookie_play(_s, _x, _y, _down)
{
    at = [_x, _y];
    spin += _s * 40;
    bare = max(0, bare - _s);
    if (bare <= 0 && !has && film_time < 6.5) has = true;
    for (var _i = 2; _i >= 0; _i--)
    {
        var _m = three[_i], _mx = _m.x, _my = _m.y - 150 * _m.s, _d = point_distance(_x, _y, _mx, _my) / _m.s;
        var _on = !has && point_distance(_x, _y, _m.x, _m.y - 192 * _m.s) < 190 * _m.s;
        _m.full = max(0, _m.full - _s);
        rv_monster_look(_m, _x, _y, _on && _m.full <= 0);
        var _want = has && _m.full <= 0 ? 100 * clamp(1 - (_d - 70) / 330, 0, 1) : 0;
        _m.open = lerp(variable_struct_exists(_m, "open") ? _m.open : 0, _want, 1 - exp(-_s * 14));
        rive_player_input_set(_m.player, "mouth", _m.full > 0.3 ? 14 : _m.open);
        rive_player_input_set(_m.player, "cheer", (has && _d < 420 && _m.full <= 0) || (_on && _m.full <= 0));
        if (has && _d < 58 && _m.full <= 0)
        {
            has = false; bare = 0.75; _m.full = 1.5; _m.open = 0;
            rive_player_input_fire(_m.player, "eat");
            repeat (26) array_push(crumbs, { x: _mx + random_range(-40, 40), y: _my + random_range(-10, 30), vx: random_range(-260, 260), vy: random_range(-420, -60), r: random_range(3, 9), age: 0, tint: choose(#c87a34, #eaa24c, #5a2c18) });
        }
        if (_down && _on) { rive_player_input_fire(_m.player, "poke"); _down = false; }
        rive_player_advance(_m.player, _s);
    }
    rive_player_advance(wall, _s);
    for (var _i = array_length(crumbs) - 1; _i >= 0; _i--)
    {
        var _c = crumbs[_i];
        _c.age += _s; _c.vy += 1300 * _s; _c.x += _c.vx * _s; _c.y += _c.vy * _s;
        if (_c.age > 1.1) array_delete(crumbs, _i, 1);
    }
}

function rv_cookie_step(_s)
{
    if (film_time >= 0) return;
    base_step(_s);
    play(_s, device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), device_mouse_check_button_pressed(0, mb_left));
}

function rv_cookie_draw()
{
    draw_clear(#4a2474);
    if (rive_layer_begin(RV_W, RV_H) == RiveError.Ok)
    {
        rive_layer_add(wall, 0, 0, RV_W, RV_H, RiveFit.Cover);
        for (var _i = 0; _i < 3; _i++) rv_monster_draw(three[_i]);
        rive_layer_end(0, 0);
    }
    for (var _i = 0; _i < array_length(crumbs); _i++) { var _c = crumbs[_i]; draw_set_colour(_c.tint); draw_circle(_c.x, _c.y, _c.r * (1 - _c.age * 0.7), false); }
    draw_set_colour(c_white);
    if (has) rv_turned(cookie, at[0], at[1], 132, spin);
    rive_player_draw(hand, at[0] + (has ? 18 : -34), at[1] + (has ? 14 : -4), 110, 130);
    if (film_time < 0) base_draw();
}

function rv_cookie_film(_t)
{
    film_time = _t;
    random_set_seed(round(_t * 600));
    var _x = rv_line(array_map(path, function(_p) { return [_p[0], _p[1]]; }), _t), _y = rv_line(array_map(path, function(_p) { return [_p[0], _p[2]]; }), _t), _h = obj_rive_demo.film_step;
    var _now = function(_a) { return abs(film_time - _a) < obj_rive_demo.film_step * 0.5; };
    if (_now(9.2)) for (var _i = 0; _i < 3; _i++) rive_player_input_fire(three[_i].player, "jump");
    play(_h, _x, _y, _now(7.6) || _now(8.3));
}

// ---------------------------------------------------------------------------------------------------- the ball

/// A crowd: each one a player with its own state machine and its own colours, all in one layer. They watch the ball and jump for it
function RvParty() : RvPage("") constructor
{
    meadow = rv_monster_new(self, "Meadow");
    ball = rv_monster_new(self, "Ball");
    shade = rv_monster_new(self, "Shade");
    crowd = [];
    var _c = rv_pairs(), _small = os_type == os_android || os_type == os_ios || os_browser != browser_not_a_browser, _rows = _small ? 4 : 6, _n = 0;
    for (var _r = 0; _r < _rows; _r++)
    {
        var _q = _r / (_rows - 1), _size = lerp(_small ? 0.24 : 0.17, _small ? 0.46 : 0.42, power(_q, 1.25)), _gap = 400 * _size, _count = ceil(1280 / _gap) + 1;
        for (var _i = 0; _i < _count; _i++)
        {
            var _h = _n * 1.73 + 2, _p = rv_monster_new(self, "Monster", _c[floor(rv_hash(_h, 1) * 9.99)], floor(rv_hash(_h, 2) * 2.99));
            rive_player_advance(_p, rv_hash(_h, 3) * 2.9);
            array_push(crowd, { player: _p, x: (_i - (_count - 1) / 2 + (_r mod 2) * 0.5 - 0.25) * _gap + 640 + (rv_hash(_h, 4) - 0.5) * _gap * 0.2, y: lerp(372, 742, power(_q, 1.15)) + (rv_hash(_h, 5) - 0.5) * 12, s: _size * lerp(0.92, 1.1, rv_hash(_h, 6)), wait: -1, glad: rv_hash(_h, 7), busy: 0 });
            _n++;
        }
    }
    time = 0; ms = 0;
    from = [-120, 420, 90]; to = [300, 470, 120]; gone = 0; flight = 0.95; hits = 0; turn = 0;
    place = [0, 0, 90];
    film_time = -1;
    aim = undefined;
    stops = [[300, 470, 128], [690, 400, 100], [1010, 520, 140], [640, 560, 160], [250, 400, 100], [560, 480, 130], [1000, 420, 104], [760, 540, 150], [360, 520, 140], [820, 440, 112]];
    play = method(self, rv_party_play);
    wave = method(self, rv_party_wave);
    step = method(self, rv_party_step);
    draw = method(self, rv_party_draw);
    film = method(self, rv_party_film);
    array_push(buttons, new RvButton(1060, 16, 200, "Wave", function() { obj_rive_demo.page.wave(0); }));
}

/// All jump, one after the other, from a place outwards
function rv_party_wave(_x) { for (var _i = 0; _i < array_length(crowd); _i++) { var _m = crowd[_i]; _m.wait = abs(_m.x - _x) / 900; _m.busy = 1.6 + _m.wait; } }

function rv_party_play(_s)
{
    var _t = get_timer(), _was = gone;
    time += _s; gone += _s; turn += _s * 210;
    // those below the next place jump, so that they meet it
    if (_was < flight - 0.44 && gone >= flight - 0.44) for (var _i = 0; _i < array_length(crowd); _i++)
    {
        var _m = crowd[_i], _d = point_distance(_m.x, _m.y - 300 * _m.s, to[0], to[1]);
        if (_d < 150) { _m.wait = _d / 2400; _m.busy = 1; }
    }
    if (gone >= flight)
    {
        gone -= flight; from = to; hits++;
        to = aim != undefined ? aim : stops[hits mod array_length(stops)];
        flight = 0.72 + point_distance(from[0], from[1], to[0], to[1]) / 1500;
    }
    var _k = gone / flight, _up = 4 * _k * (1 - _k) * (210 + flight * 90);
    place = [lerp(from[0], to[0], _k), lerp(from[1], to[1], _k) - _up, lerp(from[2], to[2], _k)];
    for (var _i = 0; _i < array_length(crowd); _i++)
    {
        var _m = crowd[_i], _d = point_distance(_m.x, _m.y - 300 * _m.s, place[0], place[1]);
        _m.busy = max(0, _m.busy - _s);
        if (_m.wait >= 0) { _m.wait -= _s; if (_m.wait < 0) rive_player_input_fire(_m.player, "jump"); }
        rv_monster_look(_m, place[0], place[1], false);
        rive_player_input_set(_m.player, "mouth", _m.busy > 0 ? 90 : max(0, 70 - _d * 0.25) * (_m.glad > 0.3));
        rive_player_input_set(_m.player, "cheer", _m.busy > 0 || _d < 190 || _m.glad > 0.8);
        rive_player_advance(_m.player, _s);
    }
    rive_player_advance(meadow, _s);
    ms = lerp(ms, (get_timer() - _t) / 1000, 0.05);
}

function rv_party_step(_s)
{
    if (film_time >= 0) return;
    base_step(_s);
    if (device_mouse_check_button(0, mb_left) && device_mouse_y_to_gui(0) > 120) { var _y = clamp(device_mouse_y_to_gui(0), 330, 640); aim = [device_mouse_x_to_gui(0), _y, lerp(90, 170, (_y - 330) / 310)]; }
    else if (gone < 0.1) aim = undefined;
    play(_s);
}

function rv_party_draw()
{
    draw_clear(#8ad4ff);
    if (rive_layer_begin(RV_W, RV_H) == RiveError.Ok)
    {
        rive_layer_add(meadow, 0, 0, RV_W, RV_H, RiveFit.Cover);
        for (var _i = 0; _i < array_length(crowd); _i++) rv_monster_draw(crowd[_i]);
        rive_layer_end(0, 0);
    }
    rv_turned(ball, place[0], place[1], place[2], turn);
    rive_player_draw(shade, place[0] - place[2] / 2, place[1] - place[2] / 2, place[2], place[2]);
    if (film_time >= 0) return;
    base_draw();
    rv_text(RV_W - 14, RV_H - 16, $"{array_length(crowd)} state machines: {string_format(ms, 0, 2)} ms, {fps} frames per second. Hold the pointer where the ball should go", c_white, 1.1, fa_right);
}

function rv_party_film(_t)
{
    film_time = _t;
    if (abs(_t - 7.0) < obj_rive_demo.film_step * 0.5) wave(0);
    play(obj_rive_demo.film_step);
}

// ---------------------------------------------------------------------------------------------------- the cards

/// Five cards. One artboard: the game gives each its name, numbers, colours and monster, and changes them while you look
function RvCards() : RvPage("") constructor
{
    table = rv_monster_new(self, "Table");
    hand = rv_monster_new(self, "Hand");
    names = ["Bobo", "Grumm", "Fizz", "Nibbles", "Moss", "Ember", "Pip", "Tango", "Dot", "Waffle", "Zuzu", "Bramble", "Comet", "Kiki", "Oog"];
    faces = [ #3c6cf0, #e8503c, #18a88c, #b03cd0, #e09418, #2c9cd8, #e0407c, #58a82c];
    cards = [];
    deal = 0;
    for (var _i = 0; _i < 5; _i++)
    {
        var _p = add(rive_player_create(obj_rive_demo.file_monsters, "Card", ""));
        rive_player_bind(_p, "", "");
        rive_player_input_set(_p, "lean", (_i - 2) * 17 - 24);     // -24: upright, as Rive mixes two animations one after the other
        array_push(cards, { player: _p, x: 640 + (_i - 2) * 158, y: 372 + abs(_i - 2) * 5, come: _i * 0.1, attack: 1, life: 1, wait: -1, over: false });
    }
    give = method(self, rv_cards_give);
    play = method(self, rv_cards_play);
    again = method(self, rv_cards_again);
    step = method(self, rv_cards_step);
    draw = method(self, rv_cards_draw);
    film = method(self, rv_cards_film);
    for (var _i = 0; _i < 5; _i++) give(_i);
    at = [900, 900]; time = 0; film_time = -1; top = -1;
    path = [[0, 1180, 800], [2.3, 1180, 800], [2.9, 980, 400], [3.5, 800, 330], [4.2, 640, 400], [4.8, 480, 330], [5.5, 320, 400], [6.1, 480, 340], [7.0, 640, 360], [7.5, 900, 700], [8, 1180, 800], [20, 1180, 800]];
    array_push(buttons, new RvButton(1060, 16, 200, "New cards", function() { obj_rive_demo.page.again(); }));
}

/// New values for a card: this is all the game does
function rv_cards_give(_i)
{
    var _c = cards[_i], _l = rv_pairs(), _n = deal++, _pair = _l[(_n * 3 + 1) mod 10];
    _c.attack = 1 + (_n * 5 + 2) mod 8; _c.life = 1 + (_n * 7 + 4) mod 9;
    rive_player_data_set(_c.player, "name", names[_n mod 15]);
    rive_player_data_set(_c.player, "attack", string(_c.attack));
    rive_player_data_set(_c.player, "life", string(_c.life));
    rive_player_data_set_color(_c.player, "face", faces[_n mod 8]);
    rive_player_data_set_color(_c.player, "tint", _pair[0]);
    rive_player_data_set_color(_c.player, "trim", _pair[1]);
    rive_player_input_set(_c.player, "kind", (_n * 2) mod 3);
}

/// All turn over and come back as others
function rv_cards_again() { for (var _i = 0; _i < 5; _i++) { rive_player_input_set(cards[_i].player, "open", false); cards[_i].wait = 0.45 + _i * 0.09; } }

/// _click: the card under the hand gets stronger
function rv_cards_play(_s, _x, _y, _click)
{
    time += _s;
    at = [_x, _y];
    top = -1;
    if (_y > 130 && _y < 640) for (var _i = 0; _i < 5; _i++) if (abs(_x - cards[_i].x) < 80 + 45 * (_i == 4 && _x > cards[_i].x)) top = _i;
    for (var _i = 0; _i < 5; _i++)
    {
        var _c = cards[_i];
        if (_c.come > -1) { _c.come -= _s; if (_c.come <= -0.8 && _c.come + _s > -0.8) rive_player_input_set(_c.player, "open", true); }
        if (_c.wait >= 0) { _c.wait -= _s; if (_c.wait < 0) { give(_i); rive_player_input_set(_c.player, "open", true); } }
        rive_player_pointer(_c.player, RivePointer.Move, clamp((_x - _c.x) / 0.66 + 500, 1, 999), clamp((_y - _c.y) / 0.66 + 430, 1, 859), 0);
        rive_player_input_set(_c.player, "over", top == _i);
        rive_player_input_set(_c.player, "mouth", top == _i ? 45 : 0);
        if (_click && top == _i)
        {
            _c.attack++; _c.life++;
            rive_player_data_set(_c.player, "attack", string(_c.attack));
            rive_player_data_set(_c.player, "life", string(_c.life));
            rive_player_input_fire(_c.player, "flash");
        }
        rive_player_advance(_c.player, _s);
    }
}

function rv_cards_step(_s)
{
    if (film_time >= 0) return;
    base_step(_s);
    play(_s, device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), device_mouse_check_button_pressed(0, mb_left));
}

function rv_cards_draw()
{
    draw_clear(#08203c);
    if (rive_layer_begin(RV_W, RV_H) == RiveError.Ok)
    {
        rive_layer_add(table, 0, 0, RV_W, RV_H, RiveFit.Cover);
        for (var _j = 0; _j < 6; _j++)
        {
            var _i = _j == 5 ? top : _j;
            if (_i < 0 || (_j < 5 && _i == top)) continue;
            var _c = cards[_i], _k = 1 - power(1 - clamp(-_c.come / 0.7, 0, 1), 3);
            rive_layer_add(_c.player, lerp(1500, _c.x, _k) - 330, lerp(900, _c.y, _k) - 284, 660, 568);
        }
        rive_layer_end(0, 0);
    }
    if (film_time >= 0) { if (at[1] < 780) rive_player_draw(hand, at[0] - 34, at[1] - 4, 110, 130); return; }
    base_draw();
    rv_text(RV_W / 2, RV_H - 18, "One card in the file. Names, numbers and colours come from GameMaker. Click one: it gets stronger", c_white, 1.1, fa_center);
}

function rv_cards_film(_t)
{
    film_time = _t;
    var _x = rv_line(array_map(path, function(_p) { return [_p[0], _p[1]]; }), _t), _y = rv_line(array_map(path, function(_p) { return [_p[0], _p[2]]; }), _t);
    var _now = function(_a) { return abs(film_time - _a) < obj_rive_demo.film_step * 0.5; };
    if (_now(7.9) || _now(9.7)) again();
    play(obj_rive_demo.film_step, _x, _y, _now(4.2) || _now(4.45) || _now(6.95) || _now(7.15));
}
