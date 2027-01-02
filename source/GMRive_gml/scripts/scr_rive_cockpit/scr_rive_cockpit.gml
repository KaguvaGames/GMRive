// The first page: a spaceship. Every screen, the co-pilot, the two round buttons and the mark on the target are players of one
// file, gmrive_cockpit.riv (made by tools/riv/cockpit.py). The game only sets their inputs; the cabin and space are GameMaker's 3D.
// Pointer: steer and aim. Click: shoot. The buttons BOOST and SHIELD are pressed in the 3D picture, by Rive's own state machine.

function RvCockpit() : RvPage("") constructor
{
    quick = os_type == os_android || os_type == os_ios || os_browser != browser_not_a_browser;
    detail = quick ? 1.25 : 2;          // how many points of the 3D picture go into one of the window
    // the screens: a player, where it is, and its size
    var _new = function(_board) { return add(rive_player_create(obj_rive_demo.file_cockpit, _board, "")); };
    s_speed  = { player: _new("Speed"),    at: rv_console(-26, 0.5, 0.026), w: 0.37, h: 0.37, round: 0.06, edge: 0.026, tint: #2f9cff, pixels: quick ? 440 : 640, bright: 1.12 };
    s_radar  = { player: _new("Radar"),    at: rv_console(0, 0.5, 0.028), w: 0.40, h: 0.40, round: 0.07, edge: 0.028, tint: #4ff0a0, pixels: quick ? 440 : 640, bright: 1.12 };
    s_shield = { player: _new("Shield"),   at: rv_console(26, 0.5, 0.026), w: 0.37, h: 0.37, round: 0.06, edge: 0.026, tint: #38d8ff, pixels: quick ? 440 : 640, bright: 1.12 };
    s_robot  = { player: _new("Robot"),    at: rv_stand(-31, 1.30, -0.085, 3), w: 0.35, h: 0.35, round: 0.05, edge: 0.024, tint: #8a90ff, pixels: quick ? 440 : 640, bright: 1.08 };
    s_warn   = { player: _new("Warnings"), at: rv_stand(0, 1.345, -0.250, 14), w: 0.44, h: 0.0978, round: 0.022, edge: 0.014, tint: #56606f, pixels: quick ? 600 : 900, bright: 1.15 };
    s_boost  = { player: _new("Button"),   at: rv_console(44.5, 0.73, 0.016), w: 0.15, h: 0.15, round: 0.0749, edge: 0.012, tint: #ffb23e, pixels: 300, bright: 1.1 };
    s_charge = { player: _new("Button"),   at: rv_console(44.5, 0.27, 0.016), w: 0.15, h: 0.15, round: 0.0749, edge: 0.012, tint: #38c8ff, pixels: 300, bright: 1.1 };
    s_target = { player: _new("Target"), pixels: quick ? 400 : 600 };
    screens = [s_speed, s_radar, s_shield, s_robot, s_warn, s_boost, s_charge];
    rive_player_text_set(s_charge.player, "label", "SHIELD");
    rive_player_input_set(s_charge.player, "tint", 1);
    turn = 0;
    pressed = 0;                        // 1 or 2: a button of Rive was clicked
    rive_player_set_event_callback(s_boost.player, method(self, function(_p, _name, _info) { if (_name == "Clicked") pressed = 1; }));
    rive_player_set_event_callback(s_charge.player, method(self, function(_p, _name, _info) { if (_name == "Clicked") pressed = 2; }));
    // the 3D parts
    cabin = rv_cabin(screens);
    dome = rv_dome(400);
    stars = rv_stars();
    forms = [rv_rock(1), rv_rock(2), rv_rock(3), rv_rock(4)];
    air = vertex_create_buffer();
    sky = -1; canvas = -1; soft = -1; soft2 = -1; wide = -1; wide2 = -1; small = -1;
    for (var _i = 0; _i < array_length(screens); _i++) screens[_i].quad = rv_picture(screens[_i].at, screens[_i].w, screens[_i].h);
    sun = rv_unit([0.80, -0.22, 0.42]);
    // the ship
    turn_x = 0; turn_z = 0;             // -1 to 1
    pace = 22;                          // units a second
    shake = 0;
    boost = 0; boost_ready = 1;         // seconds left; 0 to 1
    shield = 100; charge = 0; charge_ready = 1; calm = 9;
    basis = undefined; world = undefined;
    aim_x = 0; aim_y = 0.25;            // -1 to 1 on the picture
    lock = undefined; lock_time = 0; wait = 0;
    glad = 0; danger = false; alarm = 0; mood = 0; said = ""; hits = 0; kills = 0;
    mark = [0, 60, 0];
    time = 0; idle = 0; last_x = 0; last_y = 0;
    // the camera in the cabin
    eye = [0, 0, 0]; look_yaw = 0; look_pitch = -12; fov = 62; dark = 0;
    rocks = []; beams = []; sparks = []; bits = [];
    dust = [];
    for (var _i = 0; _i < (quick ? 50 : 150); _i++) array_push(dust, [(rv_hash(_i, 11) - 0.5) * 60, rv_hash(_i, 12) * 120, (rv_hash(_i, 13) - 0.5) * 44]);
    count = 0;
    film_time = -1; cursor = undefined; scripted = false;

    static new_rock = function(_x, _y, _z, _r, _hard = 1)
    {
        count++;
        var _h = count * 1.37;
        array_push(rocks, { x: _x, y: _y, z: _z, r: _r, form: count mod 4, ax: rv_hash(_h, 1) * 360, ay: rv_hash(_h, 2) * 360, az: rv_hash(_h, 3) * 360, sx: (rv_hash(_h, 4) - 0.5) * 50, sz: (rv_hash(_h, 5) - 0.5) * 50,
            heat: 0, hard: _hard, tint: [0.85 + 0.4 * rv_hash(_h, 6), 0.9 + 0.2 * rv_hash(_h, 7), 0.85 + 0.35 * rv_hash(_h, 8)], seen: false });
        return rocks[array_length(rocks) - 1];
    };
    /// One far away, at a place that is random but the same in every run
    static far_rock = function(_y)
    {
        var _h = count * 2.71 + 3, _x = (rv_hash(_h, 21) - 0.5) * 110, _z = (rv_hash(_h, 22) - 0.5) * 60, _r = 0.8 + 3.2 * power(rv_hash(_h, 23), 2.5);
        // some come straight at the ship; in the film only those that the film sends
        var _near = scripted ? 10 : 5;
        if (!scripted && rv_hash(_h, 24) < 0.3) { _x *= 0.12; _z *= 0.12; _r = 1.1 + rv_hash(_h, 25) * 1.4; }
        else if (abs(_x) < _near && abs(_z) < _near) _x = (_x < 0 ? -1 : 1) * (_near + abs(_x));
        // a ship that turns meets the rocks that wait on that side
        if (!scripted) { var _far = _y * rv_hash(_h, 26); _x += turn_x * 0.6 * _far; _z += turn_z * 0.4 * _far; }
        return new_rock(_x, _y, _z, _r);
    };
    static fill = function() { for (var _i = 0; _i < (quick ? 30 : 44); _i++) far_rock(12 + _i * (quick ? 6.1 : 4.2)); };

    static say = function(_text) { if (said != _text) { said = _text; rive_player_text_set(s_robot.player, "say", _text); } };
    static burst = function(_x, _y, _z, _r)
    {
        for (var _i = 0; _i < 46; _i++)
        {
            var _h = count * 3.3 + _i, _v = rv_unit([rv_hash(_h, 31) - 0.5, rv_hash(_h, 32) - 0.5, rv_hash(_h, 33) - 0.5]), _s = _r * (3 + 11 * rv_hash(_h, 34));
            array_push(sparks, { x: _x, y: _y, z: _z, vx: _v[0] * _s, vy: _v[1] * _s, vz: _v[2] * _s, age: 0, life: 0.5 + 0.9 * rv_hash(_h, 35), size: _r * 0.05, fire: false });
        }
        for (var _i = 0; _i < 16; _i++)
        {
            var _h = count * 5.1 + _i, _v = rv_unit([rv_hash(_h, 41) - 0.5, rv_hash(_h, 42) - 0.5, rv_hash(_h, 43) - 0.5]), _s = _r * (0.4 + 1.6 * rv_hash(_h, 44));
            array_push(sparks, { x: _x + _v[0] * _r * 0.4, y: _y + _v[1] * _r * 0.4, z: _z + _v[2] * _r * 0.4, vx: _v[0] * _s, vy: _v[1] * _s, vz: _v[2] * _s, age: -0.06 * rv_hash(_h, 46), life: 0.55 + 0.7 * rv_hash(_h, 45), size: _r * (0.8 + 0.9 * rv_hash(_h, 47)), fire: true });
        }
        for (var _i = 0; _i < 9; _i++)
        {
            var _h = count * 7.7 + _i, _v = rv_unit([rv_hash(_h, 51) - 0.5, rv_hash(_h, 52) - 0.5, rv_hash(_h, 53) - 0.5]), _s = _r * (1.2 + 2.6 * rv_hash(_h, 54));
            array_push(bits, { x: _x + _v[0] * _r * 0.5, y: _y + _v[1] * _r * 0.5, z: _z + _v[2] * _r * 0.5, vx: _v[0] * _s, vy: _v[1] * _s, vz: _v[2] * _s, r: _r * (0.14 + 0.26 * rv_hash(_h, 55)), form: _i mod 4, age: 0, spin: 90 + 300 * rv_hash(_h, 56) });
        }
        count++;
    };
    static fire = function()
    {
        if (wait > 0) return;
        wait = 0.28;
        rive_player_input_fire(s_target.player, "fire");
        var _to = [mark[0], mark[1], mark[2]];
        if (lock != undefined) _to = [lock.x, lock.y, lock.z];
        array_push(beams, { to: _to, age: 0, rock: lock });
    };
    static start_boost = function() { if (boost_ready >= 1) { boost = 3.2; boost_ready = 0; } };
    static start_charge = function() { if (charge_ready >= 1) { charge = 2.4; charge_ready = 0; } };
    static struck = function(_rock)
    {
        hits++;
        shake = 1; calm = 0; alarm = 1;
        shield = max(8, shield - (_rock.r > 2.9 ? 68 : 24));
        rive_player_input_fire(s_shield.player, "hit");
        rive_player_input_fire(s_robot.player, "hurt");
        say("Ouch!");
        burst(_rock.x * 1.5, 7, _rock.z * 1.5 + 0.5, min(_rock.r, 1.6));
    };

    /// Everything that flies
    static fly = function(_s)
    {
        time += _s;
        wait = max(0, wait - _s); glad = max(0, glad - _s); shake = max(0, shake - _s * 1.5); alarm = max(0, alarm - _s * 0.7); calm += _s;
        boost = max(0, boost - _s);
        if (boost <= 0) boost_ready = min(1, boost_ready + _s / 6);
        charge = max(0, charge - _s);
        if (charge > 0) shield = min(100, shield + _s * 42); else charge_ready = min(1, charge_ready + _s / 9);
        if (calm > 4) shield = min(100, shield + _s * 2.5);
        if (!scripted && shield < 20 && calm > 1.5) start_charge();         // nobody is ever lost here
        pace += ((boost > 0 ? 82 : 22) - pace) * (1 - exp(-_s * (boost > 0 ? 1.7 : 1.1)));
        var _yaw = turn_x * 7, _pitch = turn_z * 5, _roll = turn_x * 20 + dsin(time * 23) * 1.2;
        var _f = [dsin(_yaw) * dcos(_pitch), dcos(_yaw) * dcos(_pitch), dsin(_pitch)], _r0 = [dcos(_yaw), -dsin(_yaw), 0], _u0 = rv_cross(_r0, _f), _c = dcos(_roll), _n = dsin(_roll);
        var _r = [_r0[0] * _c - _u0[0] * _n, _r0[1] * _c - _u0[1] * _n, _r0[2] * _c - _u0[2] * _n], _u = [_u0[0] * _c + _r0[0] * _n, _u0[1] * _c + _r0[1] * _n, _u0[2] * _c + _r0[2] * _n];
        basis = [_r, _f, _u];
        world = [_r[0], _f[0], _u[0], 0, _r[1], _f[1], _u[1], 0, _r[2], _f[2], _u[2], 0, 0, 0, 0, 1];
        var _dx = turn_x * 13 * _s, _dz = turn_z * 9 * _s, _dy = pace * _s;
        danger = false;
        for (var _i = array_length(rocks) - 1; _i >= 0; _i--)
        {
            var _k = rocks[_i], _before = _k.y;
            _k.x -= _dx; _k.y -= _dy; _k.z -= _dz;
            _k.ax += _k.sx * _s; _k.az += _k.sz * _s; _k.heat = max(0, _k.heat - _s * 1.6);
            var _off = point_distance(0, 0, _k.x, _k.z);
            if (_k.y > 0 && _k.y < 12 + pace * 1.5 && _off < _k.r + 2.6) danger = true;
            if (_before > 1.5 && _k.y <= 1.5 && _off < _k.r * 0.9 + 1) { struck(_k); _k.y = -99; }
            if (_k.y < -8 || abs(_k.x) > 130)
            {
                if (lock == _k) lock = undefined;
                array_delete(rocks, _i, 1);
                far_rock(185);
            }
        }
        for (var _i = array_length(beams) - 1; _i >= 0; _i--)
        {
            var _b = beams[_i], _was = _b.age;
            _b.age += _s;
            if (_was < 0.1 && _b.age >= 0.1 && _b.rock != undefined && _b.rock.y > -8)
            {
                var _k = _b.rock;
                _k.hard--; _k.heat = 1;
                if (_k.hard <= 0)
                {
                    burst(_k.x, _k.y, _k.z, _k.r);
                    kills++; glad = 1.9;
                    for (var _j = array_length(rocks) - 1; _j >= 0; _j--) if (rocks[_j] == _k) { array_delete(rocks, _j, 1); break; }
                    _k.y = -99;
                    if (lock == _k) lock = undefined;
                    far_rock(185);
                }
            }
            if (_b.age > 0.3) array_delete(beams, _i, 1);
        }
        for (var _i = array_length(sparks) - 1; _i >= 0; _i--)
        {
            var _k = sparks[_i];
            _k.age += _s;
            if (_k.age > _k.life) { array_delete(sparks, _i, 1); continue; }
            var _d = exp(-_s * 1.6);
            _k.vx *= _d; _k.vy *= _d; _k.vz *= _d;
            _k.x += _k.vx * _s - _dx; _k.y += _k.vy * _s - _dy * 0.35; _k.z += _k.vz * _s - _dz;
        }
        for (var _i = array_length(bits) - 1; _i >= 0; _i--)
        {
            var _k = bits[_i];
            _k.age += _s;
            _k.x += _k.vx * _s - _dx; _k.y += _k.vy * _s - _dy * 0.6; _k.z += _k.vz * _s - _dz;
            if (_k.y < 1 || _k.age > 5) array_delete(bits, _i, 1);
        }
        for (var _i = 0; _i < array_length(dust); _i++)
        {
            var _k = dust[_i];
            _k[1] -= _dy; _k[0] -= _dx; _k[2] -= _dz;
            if (_k[1] < 1) { _k[1] += 119; _k[0] = (rv_hash(time, _i) - 0.5) * 60; _k[2] = (rv_hash(time, _i, 2) - 0.5) * 44; }
            if (abs(_k[0]) > 30) _k[0] -= sign(_k[0]) * 60;
            if (abs(_k[2]) > 22) _k[2] -= sign(_k[2]) * 44;
        }
    };

    /// A direction on the picture (-1 to 1) in the cabin; and the same in space
    static ray = function(_x, _y)
    {
        var _h = dtan(fov / 2), _f = [dsin(look_yaw) * dcos(look_pitch), dcos(look_yaw) * dcos(look_pitch), dsin(look_pitch)], _r = [dcos(look_yaw), -dsin(look_yaw), 0], _u = rv_cross(_r, _f);
        var _a = _x * _h * RV_W / RV_H, _b = _y * _h;
        return rv_unit([_f[0] + _r[0] * _a + _u[0] * _b, _f[1] + _r[1] * _a + _u[1] * _b, _f[2] + _r[2] * _a + _u[2] * _b]);
    };
    static to_space = function(_d) { var _b = basis; return [_b[0][0] * _d[0] + _b[1][0] * _d[1] + _b[2][0] * _d[2], _b[0][1] * _d[0] + _b[1][1] * _d[1] + _b[2][1] * _d[2], _b[0][2] * _d[0] + _b[1][2] * _d[1] + _b[2][2] * _d[2]]; };
    static to_ship = function(_v) { return [rv_dot(_v, basis[0]), rv_dot(_v, basis[1]), rv_dot(_v, basis[2])]; };
    /// Where a place in the cabin is in the window
    static on_picture = function(_p)
    {
        var _f = [dsin(look_yaw) * dcos(look_pitch), dcos(look_yaw) * dcos(look_pitch), dsin(look_pitch)], _r = [dcos(look_yaw), -dsin(look_yaw), 0], _u = rv_cross(_r, _f), _d = [_p[0] - eye[0], _p[1] - eye[1], _p[2] - eye[2]], _l = rv_dot(_d, _f) * dtan(fov / 2);
        return [RV_W / 2 * (1 + rv_dot(_d, _r) / _l * RV_H / RV_W), RV_H / 2 * (1 - rv_dot(_d, _u) / _l)];
    };
    /// Where a ray meets a screen: a place on its artboard, or undefined
    static on_screen = function(_s, _d)
    {
        var _f = _s.at, _k = rv_dot(_d, _f.n);
        if (_k > -0.05) return undefined;
        var _t = rv_dot([_f.o[0] - eye[0], _f.o[1] - eye[1], _f.o[2] - eye[2]], _f.n) / _k, _q = [eye[0] + _d[0] * _t - _f.o[0], eye[1] + _d[1] * _t - _f.o[1], eye[2] + _d[2] * _t - _f.o[2]];
        var _x = rv_dot(_q, _f.r) / _s.w + 0.5, _y = 0.5 - rv_dot(_q, _f.u) / _s.h;
        if (_t < 0 || _x < 0 || _x > 1 || _y < 0 || _y > 1) return undefined;
        return [_x * rive_player_get_width(_s.player), _y * rive_player_get_height(_s.player)];
    };
    /// Hands the pointer to the two buttons. Returns whether it is on one
    static touch = function(_x, _y, _down, _up)
    {
        var _d = ray(_x, _y), _on = false, _both = [s_boost, s_charge];
        for (var _i = 0; _i < 2; _i++)
        {
            var _p = on_screen(_both[_i], _d), _b = _both[_i].player;
            if (_p == undefined) { rive_player_pointer(_b, RivePointer.Exit, -10, -10, 0); continue; }
            _on = true;
            rive_player_pointer(_b, RivePointer.Move, _p[0], _p[1], 0);
            if (_down) rive_player_pointer(_b, RivePointer.Down, _p[0], _p[1], 0);
            if (_up) rive_player_pointer(_b, RivePointer.Up, _p[0], _p[1], 0);
        }
        return _on;
    };
    /// Looks for the rock nearest to the aim
    static seek = function(_s)
    {
        var _d = to_space(ray(aim_x, aim_y)), _best = undefined, _most = 0.984;
        for (var _i = 0; _i < array_length(rocks); _i++)
        {
            var _k = rocks[_i];
            if (_k.y < 10 || _k.y > 115) continue;
            var _c = rv_dot(rv_unit([_k.x, _k.y, _k.z]), _d);
            if (_k == lock) _c += 0.004;
            if (_c > _most) { _most = _c; _best = _k; }
        }
        if (_best != lock) lock_time = 0;
        lock = _best;
        lock_time += _s;
        var _to = lock == undefined ? [_d[0] * 60, _d[1] * 60, _d[2] * 60] : [lock.x, lock.y, lock.z];
        // the mark glides there
        var _e = 1 - exp(-_s * (lock == undefined ? 14 : 18)), _a = rv_unit(mark), _b = rv_unit(_to), _l = sqrt(rv_dot(_to, _to));
        _a = rv_unit([lerp(_a[0], _b[0], _e), lerp(_a[1], _b[1], _e), lerp(_a[2], _b[2], _e)]);
        mark = [_a[0] * _l, _a[1] * _l, _a[2] * _l];
    };
    /// The game's values go into Rive's inputs, and all players move on
    static tell = function(_s)
    {
        var _v = clamp(pace / 0.88, 0, 100);
        rive_player_input_set(s_speed.player, "speed", _v);
        rive_player_input_set(s_speed.player, "boost", boost > 0);
        rive_player_text_set(s_speed.player, "value", string_replace_all(string_format(_v / 10, 0, 1), " ", ""));
        rive_player_input_set(s_shield.player, "shield", shield);
        rive_player_input_set(s_shield.player, "charging", charge > 0);
        rive_player_text_set(s_shield.player, "value", $"{round(shield)} %");
        rive_player_input_set(s_warn.player, "danger", danger);
        rive_player_input_set(s_warn.player, "low", shield < 45);
        rive_player_input_set(s_warn.player, "lock", lock != undefined && lock_time > 0.2);
        rive_player_input_set(s_target.player, "locked", lock != undefined && lock_time > 0.2);
        if (lock != undefined) rive_player_text_set(s_target.player, "range", $"LOCK  {round(lock.y * 10)} M");
        rive_player_input_set(s_boost.player, "charge", boost > 0 ? boost / 3.2 * 98 : boost_ready * 100);
        rive_player_input_set(s_charge.player, "charge", charge > 0 ? charge / 2.4 * 98 : charge_ready * 100);
        mood = 0;
        if (danger || calm < 2.2) mood = 1; else if (glad > 0) mood = 2;
        rive_player_input_set(s_robot.player, "mood", mood);
        if (calm > 1.2)
        {
            if (danger) say("Rock! Rock!! ROCK!!!");
            else if (mood == 1) say("That was close...");
            else if (charge > 0) say("Shield coming back");
            else if (mood == 2) say(kills mod 2 == 0 ? "Bullseye!" : "Got it!");
            else if (boost > 0) say("Hold on to your hat!");
            else if (shield < 45) say("Shield low: press SHIELD");
            else say("All good, captain");
        }
        rive_player_pointer(s_robot.player, RivePointer.Move, clamp(240 + (aim_x + 0.62) * 260, 2, 478), clamp(220 - (aim_y + 0.05) * 240, 2, 478), 0);
        for (var _i = 0; _i < array_length(screens); _i++) rive_player_advance(screens[_i].player, _s);
        rive_player_advance(s_target.player, _s);
        // the dots of the radar: after its step, as they are moved by hand
        var _near = 0;
        for (var _i = 0; _i < array_length(rocks) && _near < 12; _i++)
        {
            var _k = rocks[_i], _x = _k.x * 3.4, _y = -_k.y * 2.6;
            if (_k.y < 0 || point_distance(0, 0, _x, _y) > 188) continue;
            var _name = $"b{_near}", _size = 0.55 + _k.r * 0.22;
            rive_player_node_set(s_radar.player, _name, RiveNode.X, 240 + _x); rive_player_node_set(s_radar.player, _name, RiveNode.Y, 240 + _y);
            rive_player_node_set(s_radar.player, _name, RiveNode.ScaleX, _size); rive_player_node_set(s_radar.player, _name, RiveNode.ScaleY, _size);
            _near++;
        }
        rive_player_text_set(s_radar.player, "count", _near == 0 ? "CLEAR" : $"{_near} NEAR");
        for (var _i = _near; _i < 12; _i++) { rive_player_node_set(s_radar.player, $"b{_i}", RiveNode.ScaleX, 0); rive_player_node_set(s_radar.player, $"b{_i}", RiveNode.ScaleY, 0); }
    };

    static step = function(_s)
    {
        if (film_time >= 0) return;
        if (array_length(rocks) == 0) fill();
        base_step(_s);
        var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0), _down = device_mouse_check_button_pressed(0, mb_left);
        if (point_distance(_mx, _my, last_x, last_y) > 2 || _down) idle = 0; else idle += _s;
        last_x = _mx; last_y = _my;
        if (basis == undefined) fly(0);
        var _x = _mx / RV_W * 2 - 1, _y = 1 - _my / RV_H * 2, _on = touch(_x, _y, _down, device_mouse_check_button_released(0, mb_left));
        if (idle > 6) alone(_s);
        else if (!_on && _y > -0.30)
        {
            aim_x += (_x - aim_x) * (1 - exp(-_s * 16)); aim_y += (_y - aim_y) * (1 - exp(-_s * 16));
        }
        if (!_on && _down && !point_in_rectangle(_mx, _my, 20, 16, 250, 96)) fire();
        if (keyboard_check_pressed(vk_space)) fire();
        if (pressed == 1) start_boost(); else if (pressed == 2) start_charge();
        pressed = 0;
        steer(_s);
        fly(_s);
        seek(_s);
        tell(_s);
        // the pilot's head: leans into the turn, shakes when something hits
        eye = [turn_x * 0.03 + shake * shake * 0.02 * dsin(time * 2900), -0.10, 0.03 + turn_z * 0.015 + shake * shake * 0.02 * dsin(time * 3700 + 40) + 0.003 * dsin(time * 70)];
        look_yaw = turn_x * 4; look_pitch = -12 + turn_z * 1.5; fov = 62;
    };
    static steer = function(_s)
    {
        var _e = 1 - exp(-_s * 2.6);
        turn_x += (clamp(aim_x * 1.25, -1, 1) - turn_x) * _e; turn_z += (clamp((aim_y - 0.24) * 1.7, -1, 1) - turn_z) * _e;
    };
    /// Nobody at the pointer: the ship flies by itself
    static alone = function(_s)
    {
        var _best = undefined, _near = 90;
        for (var _i = 0; _i < array_length(rocks); _i++) { var _k = rocks[_i]; if (_k.y > 22 && _k.y < _near && abs(_k.x) < _k.y * 0.4 && abs(_k.z) < _k.y * 0.2) { _near = _k.y; _best = _k; } }
        var _to = _best == undefined ? [0, 0.25] : place_of(_best);
        aim_x += (clamp(_to[0], -0.7, 0.7) - aim_x) * (1 - exp(-_s * 3)); aim_y += (clamp(_to[1], -0.2, 0.7) - aim_y) * (1 - exp(-_s * 3));
        if (lock != undefined && lock_time > 0.9) fire();
        if (boost_ready >= 1 && time mod 17 < 0.1) start_boost();
    };
    /// Where a rock is on the picture, -1 to 1
    static place_of = function(_k)
    {
        var _v = to_ship([_k.x, _k.y, _k.z]), _p = on_picture([_v[0] + eye[0], _v[1] + eye[1], _v[2] + eye[2]]);
        return [_p[0] / RV_W * 2 - 1, 1 - _p[1] / RV_H * 2];
    };

    static __surface = function(_s, _w, _h)
    {
        if (surface_exists(_s) && surface_get_width(_s) == _w && surface_get_height(_s) == _h) return _s;
        if (surface_exists(_s)) surface_free(_s);
        return surface_create(_w, _h);
    };
    static __matrices = function(_fov, _near, _far)
    {
        // Windows and OpenGL draw on surfaces the other way round. The aspect has the other sign: else x would grow to the left
        var _way = (os_type == os_windows && os_browser == browser_not_a_browser) ? 1 : -1;
        var _d = ray(0, 0);
        matrix_set(matrix_projection, matrix_build_projection_perspective_fov(_way * _fov, -_way * RV_W / RV_H, _near, _far));
        matrix_set(matrix_view, matrix_build_lookat(eye[0], eye[1], eye[2], eye[0] + _d[0], eye[1] + _d[1], eye[2] + _d[2], 0, 0, 1));
        matrix_set(matrix_world, matrix_build_identity());
    };
    static __rocks = function()
    {
        shader_set(shd_rv_rock);
        shader_set_uniform_f_array(shader_get_uniform(shd_rv_rock, "u_sun"), to_ship(sun));
        var _look = shader_get_uniform(shd_rv_rock, "u_look"), _tint = shader_get_uniform(shd_rv_rock, "u_tint");
        for (var _i = 0; _i < array_length(rocks); _i++)
        {
            var _k = rocks[_i];
            if (_k.y < -4) continue;
            matrix_set(matrix_world, matrix_multiply(matrix_build(_k.x, _k.y, _k.z, _k.ax, _k.ay, _k.az, _k.r, _k.r, _k.r), world));
            shader_set_uniform_f(_look, _k.form * 3.7, _k.heat, 60, 190);
            shader_set_uniform_f_array(_tint, _k.tint);
            vertex_submit(forms[_k.form], pr_trianglelist, -1);
        }
        shader_set_uniform_f_array(_tint, [1, 0.95, 0.9]);
        for (var _i = 0; _i < array_length(bits); _i++)
        {
            var _k = bits[_i], _r = _k.r * min(1, (5 - _k.age) * 2);
            matrix_set(matrix_world, matrix_multiply(matrix_build(_k.x, _k.y, _k.z, _k.age * _k.spin, _k.age * _k.spin * 0.7, 0, _r, _r, _r), world));
            shader_set_uniform_f(_look, _k.form * 2.1, max(0, 1 - _k.age * 0.8), 60, 190);
            vertex_submit(forms[_k.form], pr_trianglelist, -1);
        }
        shader_reset();
    };
    static __lights = function()
    {
        vertex_begin(air, rv_format());
        var _long = 0.25 + pace * 0.055, _much = 0.10 + 0.5 * clamp((pace - 22) / 60, 0, 1), _hue = merge_colour(#a8c8ff, #7fe0ff, clamp((pace - 22) / 60, 0, 1));
        for (var _i = 0; _i < array_length(dust); _i++)
        {
            var _k = dust[_i];
            rv_streak(air, _k[0], _k[1], _k[2], _k[0], _k[1] + _long, _k[2], 0.03, _hue, _much * min(1, (120 - _k[1]) / 40));
        }
        for (var _i = 0; _i < array_length(beams); _i++)
        {
            var _b = beams[_i], _t = _b.to, _p = max(0, 1 - _b.age / 0.3), _h = min(1, _b.age / 0.1);
            for (var _s = -1; _s <= 1; _s += 2)
            {
                rv_streak(air, _s * 2.4, 2, -1.7, lerp(_s * 2.4, _t[0], _h), lerp(2, _t[1], _h), lerp(-1.7, _t[2], _h), 0.30, #28a0ff, _p * 0.7);
                rv_streak(air, _s * 2.4, 2, -1.7, lerp(_s * 2.4, _t[0], _h), lerp(2, _t[1], _h), lerp(-1.7, _t[2], _h), 0.09, #e0fbff, _p);
            }
        }
        for (var _i = 0; _i < array_length(sparks); _i++)
        {
            var _k = sparks[_i];
            if (_k.age < 0) continue;
            var _u = _k.age / _k.life;
            if (_k.fire)
            {
                var _c = _u < 0.3 ? merge_colour(#fff0c8, #ff9a30, _u / 0.3) : merge_colour(#ff9a30, #a01c08, (_u - 0.3) / 0.7);
                rv_spark(air, _k.x, _k.y, _k.z, _k.size * (0.5 + 1.3 * sqrt(_u)), _c, 0.75 * (1 - _u) * (1 - _u));
            }
            else rv_streak(air, _k.x, _k.y, _k.z, _k.x - _k.vx * 0.07, _k.y - _k.vy * 0.07, _k.z - _k.vz * 0.07, _k.size, merge_colour(#fff2c0, #ff6a18, _u), 1 - _u);
        }
        vertex_end(air);
        gpu_set_blendmode_ext(bm_one, bm_one);
        gpu_set_zwriteenable(false);
        shader_set(shd_rv_light);
        matrix_set(matrix_world, world);
        vertex_submit(air, pr_trianglelist, -1);
        shader_reset();
    };
    /// The mark in the air: a picture of Rive between the pilot and the target
    static __mark = function()
    {
        var _to = to_ship(mark), _l = sqrt(rv_dot(_to, _to)), _d = rv_unit(_to), _r = rv_unit([_d[1], -_d[0], 0]), _u = rv_cross(_r, _d), _size = 0.95;
        if (lock != undefined) _size = clamp(8 * lock.r / _l * 5.4, 1.5, 3.4);
        var _s = rive_player_get_surface(s_target.player);
        if (!surface_exists(_s)) return;
        var _q = rv_picture({ o: [_d[0] * 8, _d[1] * 8, _d[2] * 8], r: _r, u: _u, n: [-_d[0], -_d[1], -_d[2]] }, _size, _size);
        matrix_set(matrix_world, matrix_build_identity());
        gpu_set_blendmode_ext(bm_one, bm_inv_src_alpha);
        gpu_set_ztestenable(false);
        shader_set(shd_rv_screen);
        shader_set_uniform_f(shader_get_uniform(shd_rv_screen, "u_kind"), 1, 1, 0, 0);
        vertex_submit(_q, pr_trianglelist, surface_get_texture(_s));
        shader_reset();
        gpu_set_ztestenable(true);
        vertex_delete_buffer(_q);
    };
    static __cabin = function()
    {
        var _shader = shd_rv_hull, _places = [], _colours = [], _hot = clamp((pace - 22) / 60, 0, 1), _low = shield < 45;
        var _list = [[s_speed, [lerp(0.15, 1.0, _hot), lerp(0.5, 0.42, _hot), lerp(1.0, 0.12, _hot)], 0.75 + _hot], [s_radar, [0.12, 0.95, 0.5], 0.7], [s_shield, _low ? [1.0, 0.25, 0.15] : [0.12, 0.75, 1.0], 0.75], [s_robot, [0.42, 0.45, 1.0], 0.65], [s_warn, danger ? [1.0, 0.12, 0.10] : [0.2, 0.3, 0.4], danger ? 1.2 : 0.2], [s_boost, [1.0, 0.6, 0.15], 0.25]];
        for (var _i = 0; _i < 6; _i++)
        {
            var _f = _list[_i][0].at;
            array_push(_places, _f.o[0] + _f.n[0] * 0.07, _f.o[1] + _f.n[1] * 0.07, _f.o[2] + _f.n[2] * 0.07, _list[_i][2]);
            array_push(_colours, _list[_i][1][0], _list[_i][1][1], _list[_i][1][2]);
        }
        gpu_set_blendenable(false);
        gpu_set_zwriteenable(true);
        matrix_set(matrix_world, matrix_build_identity());
        shader_set(_shader);
        shader_set_uniform_f_array(shader_get_uniform(_shader, "u_eye"), eye);
        shader_set_uniform_f_array(shader_get_uniform(_shader, "u_sun"), to_ship(sun));
        shader_set_uniform_f_array(shader_get_uniform(_shader, "u_glow"), _places);
        shader_set_uniform_f_array(shader_get_uniform(_shader, "u_shine"), _colours);
        var _a = max(alarm, danger ? 0.35 + 0.15 * dsin(time * 360) : 0);      // once a second, softly: never a flicker
        shader_set_uniform_f(shader_get_uniform(_shader, "u_alarm"), 1.1 * _a, 0.05 * _a, 0.04 * _a);
        vertex_submit(cabin, pr_trianglelist, -1);
        shader_set(shd_rv_screen);
        var _kind = shader_get_uniform(shd_rv_screen, "u_kind");
        for (var _i = 0; _i < array_length(screens); _i++)
        {
            var _s = screens[_i], _p = rive_player_get_surface(_s.player);
            if (!surface_exists(_p)) continue;
            shader_set_uniform_f(_kind, 0, _s.bright, _s.round / _s.w * 2, _s.round / _s.h * 2);
            vertex_submit(_s.quad, pr_trianglelist, surface_get_texture(_p));
        }
        shader_reset();
    };
    static __glow = function()
    {
        var _w = RV_W div 2, _h = RV_H div 2;
        soft = __surface(soft, _w, _h); soft2 = __surface(soft2, _w, _h); wide = __surface(wide, _w div 4, _h div 4); wide2 = __surface(wide2, _w div 4, _h div 4);
        var _todo = [[canvas, soft2, 1 / _w, 0, 0.62, 1], [soft2, soft, 0, 1 / _h, 0, 0], [soft, wide2, 6 / _w, 0, 0, 0], [wide2, wide, 0, 6 / _h, 0, 0]], _u = shader_get_uniform(shd_rv_blur, "u_step");
        gpu_set_blendenable(false);
        shader_set(shd_rv_blur);
        for (var _i = 0; _i < 4; _i++)
        {
            var _t = _todo[_i];
            surface_set_target(_t[1]);
            shader_set_uniform_f(_u, _t[2], _t[3], _t[4], _t[5]);
            draw_surface_stretched(_t[0], 0, 0, surface_get_width(_t[1]), surface_get_height(_t[1]));
            surface_reset_target();
        }
        shader_reset();
    };
    static draw = function()
    {
        if (basis == undefined) fly(0);
        var _w = round(RV_W * detail), _h = round(RV_H * detail), _all = [s_speed, s_radar, s_shield, s_robot, s_warn, s_boost, s_charge, s_target];
        // Rive's pictures first. rive_player_draw keeps each one in a surface; here only that surface is wanted
        small = __surface(small, 16, 16);
        surface_set_target(small);
        // browsers and phones: every other one in each frame, as a picture stays in its surface (the target's mark in each)
        for (var _i = 0; _i < array_length(_all); _i++) if (!quick || _i == 7 || (_i + turn) mod 2 == 0 || !surface_exists(rive_player_get_surface(_all[_i].player))) rive_player_draw(_all[_i].player, 0, 0, _all[_i].pixels, _all[_i].pixels * rive_player_get_height(_all[_i].player) / rive_player_get_width(_all[_i].player));
        surface_reset_target();
        turn++;
        gpu_push_state();
        gpu_set_tex_filter(true);
        if (!surface_exists(sky))
        {
            sky = surface_create(quick ? 2048 : 4096, quick ? 1024 : 2048);
            surface_set_target(sky);
            shader_set(shd_rv_sky);
            shader_set_uniform_f_array(shader_get_uniform(shd_rv_sky, "u_sun"), sun);
            shader_set_uniform_f(shader_get_uniform(shd_rv_sky, "u_octaves"), 6);
            draw_surface_stretched(small, 0, 0, surface_get_width(sky), surface_get_height(sky));
            shader_reset();
            surface_reset_target();
        }
        canvas = __surface(canvas, _w, _h);
        surface_set_target(canvas);
        draw_clear_alpha(c_black, 1);
        var _old = [matrix_get(matrix_world), matrix_get(matrix_view), matrix_get(matrix_projection)];
        __matrices(fov + 12 * clamp((pace - 22) / 60, 0, 1), 0.5, 800);
        gpu_set_cullmode(cull_noculling);
        gpu_set_ztestenable(false);
        gpu_set_zwriteenable(false);
        gpu_set_blendenable(false);
        matrix_set(matrix_world, world);
        shader_set(shd_rv_dome);
        vertex_submit(dome, pr_trianglelist, surface_get_texture(sky));
        gpu_set_blendenable(true);
        gpu_set_blendmode_ext(bm_one, bm_one);
        shader_set(shd_rv_light);
        vertex_submit(stars, pr_trianglelist, -1);
        shader_reset();
        gpu_set_ztestenable(true);
        gpu_set_zwriteenable(true);
        gpu_set_blendmode(bm_normal);
        __rocks();
        __lights();
        __mark();
        draw_clear_depth(1);
        __matrices(fov, 0.05, 12);
        __cabin();
        matrix_set(matrix_world, _old[0]); matrix_set(matrix_view, _old[1]); matrix_set(matrix_projection, _old[2]);
        surface_reset_target();
        gpu_set_ztestenable(false);
        gpu_set_zwriteenable(false);
        matrix_set(matrix_world, matrix_build_identity());
        __glow();
        shader_set(shd_rv_out);
        texture_set_stage(shader_get_sampler_index(shd_rv_out, "u_soft"), surface_get_texture(soft));
        texture_set_stage(shader_get_sampler_index(shd_rv_out, "u_wide"), surface_get_texture(wide));
        shader_set_uniform_f(shader_get_uniform(shd_rv_out, "u_end"), 0.85, alarm * 0.55, dark, RV_W / RV_H);
        draw_surface_stretched(canvas, 0, 0, RV_W, RV_H);
        shader_reset();
        gpu_pop_state();
        if (cursor != undefined) draw_cursor();
        if (film_time >= 0) return;
        base_draw();
        if (time < 14)
        {
            draw_set_alpha(clamp(14 - time, 0, 1));
            rv_text(RV_W / 2, 30, "Pointer: steer and aim.  Click: shoot.  BOOST and SHIELD: press them", c_white, 1.3, fa_center);
            draw_set_alpha(1);
        }
    };
    static clean = function()
    {
        for (var _i = 0; _i < array_length(buttons); _i++) buttons[_i].clean();
        for (var _i = 0; _i < array_length(players); _i++) rive_player_free(players[_i]);
        var _s = [sky, canvas, soft, soft2, wide, wide2, small];
        // browsers complain in every later frame when a freed surface is still set as a texture
        texture_set_stage(shader_get_sampler_index(shd_rv_out, "u_soft"), surface_get_texture(application_surface));
        texture_set_stage(shader_get_sampler_index(shd_rv_out, "u_wide"), surface_get_texture(application_surface));
        for (var _i = 0; _i < array_length(_s); _i++) if (surface_exists(_s[_i])) surface_free(_s[_i]);
        vertex_delete_buffer(cabin); vertex_delete_buffer(dome); vertex_delete_buffer(stars); vertex_delete_buffer(air);
        for (var _i = 0; _i < 4; _i++) vertex_delete_buffer(forms[_i]);
        for (var _i = 0; _i < array_length(screens); _i++) vertex_delete_buffer(screens[_i].quad);
    };
    draw_cursor = method(self, rv_dragon_draw_cursor);
    film = method(self, rv_cockpit_film);
}

/// Two triangles with a picture, in a frame
function rv_picture(_f, _w, _h)
{
    var _b = vertex_create_buffer();
    vertex_begin(_b, rv_format());
    for (var _k = 0; _k < 6; _k++)
    {
        var _u = (_k == 1 || _k == 2 || _k == 4) ? 1 : 0, _v = (_k == 2 || _k == 4 || _k == 5) ? 1 : 0, _x = (_u - 0.5) * _w, _y = (0.5 - _v) * _h;
        vertex_position_3d(_b, _f.o[0] + _f.r[0] * _x + _f.u[0] * _y, _f.o[1] + _f.r[1] * _x + _f.u[1] * _y, _f.o[2] + _f.r[2] * _x + _f.u[2] * _y);
        vertex_normal(_b, _f.n[0], _f.n[1], _f.n[2]); vertex_colour(_b, c_white, 1); vertex_texcoord(_b, _u, _v);
    }
    vertex_end(_b);
    return _b;
}

/// A value on a line of [time, value], with soft corners
function rv_line(_l, _t)
{
    for (var _i = 0; _i < array_length(_l) - 1; _i++) if (_t < _l[_i + 1][0]) return _t <= _l[_i][0] ? _l[_i][1] : lerp(_l[_i][1], _l[_i + 1][1], rv_ease(_l[_i][0], _l[_i + 1][0], _t));
    return _l[array_length(_l) - 1][1];
}

/// The film: 24 seconds, in steps of 1/30
function rv_cockpit_film(_t)
{
    var _s = obj_rive_demo.film_step;
    if (film_time < 0)
    {
        scripted = true;
        fly(0);
        fill();
        boost_ready = 1;
        for (var _i = 0; _i < 20; _i++) { fly(1 / 30); tell(1 / 30); }
    }
    film_time = _t;
    var _now = function(_a) { return abs(film_time - _a) < obj_rive_demo.film_step * 0.5; };
    // the rocks that the film sends
    if (_now(0)) { first = new_rock(9, 112, 6, 2.3); second = new_rock(-17, 164, 7, 2.6); }
    if (_now(10.4)) third = new_rock(1.2, 98, 0.8, 3.0);
    if (_now(17.4)) { fourth = new_rock(3, 126, 8, 5.2, 3); }
    // where it aims
    var _want = [0.05 + 0.10 * dsin(_t * 60), 0.30 + 0.05 * dsin(_t * 83)];
    if (_t > 1.4 && _t < 3.7 && first.y > 0) _want = place_of(first);
    if (_t > 4.6 && _t < 6.4 && second.y > 0) _want = place_of(second);
    if (_t > 18.2 && _t < 21 && fourth.y > 0) _want = place_of(fourth);
    var _e = 1 - exp(-_s * 5);
    aim_x += (_want[0] - aim_x) * _e; aim_y += (_want[1] - aim_y) * _e;
    if (_now(3.2) || _now(5.7) || _now(19.4) || _now(19.9) || _now(20.4)) fire();
    if (_now(7.6)) start_boost();
    // it steers little, so that things come where they should
    turn_x = rv_line([[0, 0], [3.8, 0], [4.8, -0.55], [6.2, 0], [8, 0.35], [9.6, -0.4], [10.6, 0], [13.2, 0], [14.2, 0.35], [15.6, 0], [21, 0], [22, 0.25], [24, 0]], _t);
    turn_z = rv_line([[0, 0], [8, 0], [9, 0.3], [10.4, 0], [21, 0], [22.4, 0.2], [24, 0]], _t);
    if (_t > 10.4 && _t < 13 && third.y > 0) { third.x *= power(0.94, _s * 30); third.z *= power(0.94, _s * 30); }
    // the hand that presses SHIELD
    cursor = undefined;
    if (_t > 14.7 && _t < 17.1)
    {
        var _b = on_picture(s_charge.at.o), _g = rv_ease(14.7, 15.8, _t), _q = rv_ease(16.4, 17.1, _t);
        cursor = { x: lerp(lerp(RV_W * 0.55, _b[0] + 4, _g), RV_W * 1.1, _q), y: lerp(lerp(RV_H * 1.05, _b[1] + 6, _g), RV_H * 0.9, _q), press: max(0, 1 - abs(_t - 16.05) * 6) };
        touch(cursor.x / RV_W * 2 - 1, 1 - cursor.y / RV_H * 2, _now(16), _now(16.2));
        if (pressed == 2) start_charge();
        pressed = 0;
    }
    fly(_s);
    if (_t > 7.4 && _t < 17.6) { lock = undefined; lock_time = 0; mark = to_space(ray(aim_x, aim_y)); mark = [mark[0] * 60, mark[1] * 60, mark[2] * 60]; }
    else seek(_s);
    tell(_s);
    // the camera: near to what matters. Each line: time, value
    var _x = rv_line([[0, 0], [6.6, 0], [7.5, -0.24], [8.6, -0.24], [9.6, 0], [10.9, 0], [11.6, -0.36], [12.6, -0.36], [13.0, 0], [13.4, 0], [14.0, 0.20], [14.9, 0.20], [15.6, 0.34], [16.4, 0.34], [17.0, 0.19], [17.9, 0.19], [18.8, 0], [24, 0]], _t);
    var _y = rv_line([[0, -0.32], [3, -0.10], [6.4, -0.10], [7.5, 0.46], [8.6, 0.46], [9.6, -0.10], [10.9, -0.10], [11.6, 0.50], [12.6, 0.50], [13.0, -0.10], [13.4, -0.10], [14.0, 0.46], [14.9, 0.46], [15.6, 0.36], [16.4, 0.36], [17.0, 0.46], [17.9, 0.46], [18.8, -0.10], [21.4, -0.10], [24, -0.32]], _t);
    var _z = rv_line([[0, 0.05], [3, 0], [6.6, 0], [7.5, -0.18], [8.6, -0.18], [9.6, 0], [10.9, 0], [11.6, -0.04], [12.6, -0.04], [13.0, 0], [13.4, 0], [14.0, -0.18], [14.9, -0.18], [15.6, -0.22], [16.4, -0.22], [17.0, -0.18], [17.9, -0.18], [18.8, 0], [21.4, 0], [24, 0.05]], _t);
    look_yaw = rv_line([[0, 0], [6.6, 0], [7.5, -18], [8.6, -18], [9.6, 0], [10.9, 0], [11.6, -22], [12.6, -22], [13.0, 0], [13.4, 0], [14.0, 18], [14.9, 18], [15.6, 36], [16.4, 36], [17.0, 18], [17.9, 18], [18.8, 0], [24, 0]], _t) + turn_x * 3;
    look_pitch = rv_line([[0, -12], [3, -12], [6.4, -12], [7.5, -31], [8.6, -31], [9.6, -10], [10.9, -11], [11.6, -3], [12.6, -3], [13.0, -12], [13.4, -12], [14.0, -31], [14.9, -31], [15.6, -40], [16.4, -40], [17.0, -31], [17.9, -31], [18.8, -11], [21.4, -11], [24, -12]], _t);
    fov = 62;
    eye = [_x + shake * shake * 0.02 * dsin(_t * 2900), _y, _z + shake * shake * 0.02 * dsin(_t * 3700 + 40) + 0.003 * dsin(_t * 70)];
    dark = 1 - min(rv_ease(0, 0.6, _t), 1 - rv_ease(23.3, 23.9, _t));
}
