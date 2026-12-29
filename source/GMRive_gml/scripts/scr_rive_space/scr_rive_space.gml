// The 3D parts of the cockpit page, made in code: no models, no pictures. x right, y ahead, z up; the pilot's eye is at 0, 0, 0.

/// A number from 0 to 1 that is always the same for the same place
function rv_hash(_a, _b = 0, _c = 0)
{
    var _v = dsin((_a * 127.1 + _b * 311.7 + _c * 74.7) * 57.29578) * 43758.5453;
    return _v - floor(_v);
}
function rv_noise(_x, _y, _z)
{
    var _i = floor(_x), _j = floor(_y), _k = floor(_z), _u = _x - _i, _v = _y - _j, _w = _z - _k;
    _u = _u * _u * (3 - 2 * _u); _v = _v * _v * (3 - 2 * _v); _w = _w * _w * (3 - 2 * _w);
    var _a = lerp(lerp(rv_hash(_i, _j, _k), rv_hash(_i + 1, _j, _k), _u), lerp(rv_hash(_i, _j + 1, _k), rv_hash(_i + 1, _j + 1, _k), _u), _v);
    var _b = lerp(lerp(rv_hash(_i, _j, _k + 1), rv_hash(_i + 1, _j, _k + 1), _u), lerp(rv_hash(_i, _j + 1, _k + 1), rv_hash(_i + 1, _j + 1, _k + 1), _u), _v);
    return lerp(_a, _b, _w);
}
function rv_unit(_v)
{
    var _l = max(0.000001, sqrt(_v[0] * _v[0] + _v[1] * _v[1] + _v[2] * _v[2]));
    return [_v[0] / _l, _v[1] / _l, _v[2] / _l];
}
function rv_cross(_a, _b) { return [_a[1] * _b[2] - _a[2] * _b[1], _a[2] * _b[0] - _a[0] * _b[2], _a[0] * _b[1] - _a[1] * _b[0]]; }
function rv_dot(_a, _b) { return _a[0] * _b[0] + _a[1] * _b[1] + _a[2] * _b[2]; }

function rv_format()
{
    static made = undefined;
    if (made == undefined)
    {
        vertex_format_begin();
        vertex_format_add_position_3d();
        vertex_format_add_normal();
        vertex_format_add_colour();
        vertex_format_add_texcoord();
        made = vertex_format_end();
    }
    return made;
}

/// Collects triangles. at(): where the next parts go: a place and three directions (right, up, and out of the surface)
function RvMesh() constructor
{
    buf = vertex_create_buffer();
    vertex_begin(buf, rv_format());
    o = [0, 0, 0]; r = [1, 0, 0]; u = [0, 1, 0]; n = [0, 0, 1];
    col = c_grey; shade = 1; shine = 0; gloss = 0.4;

    static at = function(_o, _r, _u, _n) { o = _o; r = _r; u = _u; n = _n; return self; };
    static paint = function(_col, _gloss = 0.4, _shine = 0, _shade = 1) { col = _col; gloss = _gloss; shine = _shine; shade = _shade; return self; };
    static vert = function(_x, _y, _z, _a, _b, _c)
    {
        vertex_position_3d(buf, o[0] + r[0] * _x + u[0] * _y + n[0] * _z, o[1] + r[1] * _x + u[1] * _y + n[1] * _z, o[2] + r[2] * _x + u[2] * _y + n[2] * _z);
        vertex_normal(buf, r[0] * _a + u[0] * _b + n[0] * _c, r[1] * _a + u[1] * _b + n[1] * _c, r[2] * _a + u[2] * _b + n[2] * _c);
        vertex_colour(buf, col, shade);
        vertex_texcoord(buf, shine, gloss);
    };
    static tri = function(_p, _q, _s)
    {
        var _m = rv_unit(rv_cross([_q[0] - _p[0], _q[1] - _p[1], _q[2] - _p[2]], [_s[0] - _p[0], _s[1] - _p[1], _s[2] - _p[2]]));
        vert(_p[0], _p[1], _p[2], _m[0], _m[1], _m[2]); vert(_q[0], _q[1], _q[2], _m[0], _m[1], _m[2]); vert(_s[0], _s[1], _s[2], _m[0], _m[1], _m[2]);
    };
    static quad = function(_p, _q, _s, _t) { tri(_p, _q, _s); tri(_p, _s, _t); };
    /// A box with cut edges
    static box = function(_x, _y, _z, _w, _h, _d, _cut = 0.004)
    {
        var _e = [_w / 2, _h / 2, _d / 2], _c = [_x, _y, _z];
        for (var _a = 0; _a < 3; _a++)
        {
            var _b = (_a + 1) mod 3, _g = (_a + 2) mod 3;
            for (var _s = -1; _s <= 1; _s += 2)
            {
                var _f = [];
                for (var _k = 0; _k < 4; _k++)
                {
                    var _v = [0, 0, 0];
                    _v[_a] = _c[_a] + _s * _e[_a];
                    _v[_b] = _c[_b] + ((_k == 0 || _k == 3) ? -1 : 1) * (_e[_b] - _cut);
                    _v[_g] = _c[_g] + (_k < 2 ? -1 : 1) * (_e[_g] - _cut);
                    array_push(_f, _v);
                }
                quad(_f[0], _f[1], _f[2], _f[3]);
                for (var _t = -1; _t <= 1; _t += 2)
                {
                    var _p = [0, 0, 0], _q = [0, 0, 0], _m = [0, 0, 0], _l = [0, 0, 0];
                    _p[_a] = _c[_a] + _s * _e[_a]; _p[_b] = _c[_b] + _t * (_e[_b] - _cut); _p[_g] = _c[_g] - _e[_g] + _cut;
                    _q[_a] = _p[_a]; _q[_b] = _p[_b]; _q[_g] = _c[_g] + _e[_g] - _cut;
                    _m[_a] = _c[_a] + _s * (_e[_a] - _cut); _m[_b] = _c[_b] + _t * _e[_b]; _m[_g] = _q[_g];
                    _l[_a] = _m[_a]; _l[_b] = _m[_b]; _l[_g] = _p[_g];
                    quad(_p, _q, _m, _l);
                }
            }
        }
        return self;
    };
    /// A round knob or a pipe along the third direction
    static drum = function(_x, _y, _z, _h, _r0, _r1, _parts = 16)
    {
        for (var _i = 0; _i < _parts; _i++)
        {
            var _a = _i * 360 / _parts, _b = (_i + 1) * 360 / _parts;
            quad([_x + dcos(_a) * _r0, _y + dsin(_a) * _r0, _z], [_x + dcos(_b) * _r0, _y + dsin(_b) * _r0, _z], [_x + dcos(_b) * _r1, _y + dsin(_b) * _r1, _z + _h], [_x + dcos(_a) * _r1, _y + dsin(_a) * _r1, _z + _h]);
            tri([_x, _y, _z + _h], [_x + dcos(_a) * _r1, _y + dsin(_a) * _r1, _z + _h], [_x + dcos(_b) * _r1, _y + dsin(_b) * _r1, _z + _h]);
        }
        return self;
    };
    /// The frame round a screen of _w by _h with round corners
    static frame = function(_w, _h, _round, _wide, _high)
    {
        // from the glass outwards: how far out, how high
        var _way = [[-0.003, 0.002], [0.002, _high * 0.7], [_wide * 0.25, _high], [_wide * 0.8, _high], [_wide, _high * 0.7], [_wide * 1.05, -0.05]];
        for (var _s = 0; _s < array_length(_way) - 1; _s++)
        {
            for (var _i = 0; _i < 32; _i++)
            {
                var _p = [];
                for (var _k = 0; _k < 4; _k++)
                {
                    var _j = (_i + ((_k == 1 || _k == 2) ? 1 : 0)) mod 32, _l = _way[_s + (_k > 1 ? 1 : 0)];
                    var _q = _j div 8, _a = (_q + (_j mod 8) / 7) * 90, _rr = _round + _l[0];
                    var _cx = ((_q == 0 || _q == 3) ? 1 : -1) * (_w / 2 - _round), _cy = (_q < 2 ? 1 : -1) * (_h / 2 - _round);
                    array_push(_p, [_cx + dcos(_a) * _rr, _cy + dsin(_a) * _rr, _l[1]]);
                }
                quad(_p[0], _p[1], _p[2], _p[3]);
            }
        }
        return self;
    };
    static done = function() { vertex_end(buf); vertex_freeze(buf); return buf; };
}

/// The colours of a rock are in its shader. _seed: its form
function rv_rock_radius(_x, _y, _z, _seed, _dents)
{
    var _r = 0.62 + 0.55 * rv_noise(_x * 1.3 + _seed * 9.1, _y * 1.3, _z * 1.3) + 0.22 * rv_noise(_x * 3.1, _y * 3.1 + _seed * 5.3, _z * 3.1);
    for (var _i = 0; _i < array_length(_dents); _i++)
    {
        var _d = _dents[_i], _c = _x * _d[0] + _y * _d[1] + _z * _d[2];
        if (_c > _d[3]) { var _u = (_c - _d[3]) / (1 - _d[3]); _r -= _d[4] * _u * (2 - _u); }
        else if (_c > _d[3] - 0.06) _r += 0.03 * (1 - (_d[3] - _c) / 0.06);
    }
    return _r;
}
function rv_rock(_seed, _grid = 13)
{
    var _m = new RvMesh(), _dents = [];
    for (var _i = 0; _i < 9; _i++)
    {
        var _v = rv_unit([rv_hash(_i, _seed, 1) - 0.5, rv_hash(_i, _seed, 2) - 0.5, rv_hash(_i, _seed, 3) - 0.5]);
        array_push(_dents, [_v[0], _v[1], _v[2], 0.82 + 0.14 * rv_hash(_i, _seed, 4), 0.06 + 0.10 * rv_hash(_i, _seed, 5)]);
    }
    for (var _f = 0; _f < 6; _f++)
    {
        var _a = _f div 2, _s = _f mod 2 == 0 ? 1 : -1, _p = [];
        for (var _j = 0; _j <= _grid; _j++) for (var _i = 0; _i <= _grid; _i++)
        {
            var _w = [0, 0, 0], _g = [];
            _w[_a] = _s; _w[(_a + 1) mod 3] = dtan(45 * (2 * _i / _grid - 1)); _w[(_a + 2) mod 3] = dtan(45 * (2 * _j / _grid - 1));
            _w = rv_unit(_w);
            var _t = rv_unit(rv_cross(_w, abs(_w[2]) < 0.9 ? [0, 0, 1] : [1, 0, 0])), _b = rv_cross(_w, _t);
            for (var _k = 0; _k < 3; _k++)
            {
                var _e = _k == 1 ? 0.05 : 0, _h = _k == 2 ? 0.05 : 0;
                var _q = rv_unit([_w[0] + _t[0] * _e + _b[0] * _h, _w[1] + _t[1] * _e + _b[1] * _h, _w[2] + _t[2] * _e + _b[2] * _h]), _r = rv_rock_radius(_q[0], _q[1], _q[2], _seed, _dents);
                array_push(_g, [_q[0] * _r, _q[1] * _r, _q[2] * _r]);
            }
            var _n = rv_unit(rv_cross([_g[1][0] - _g[0][0], _g[1][1] - _g[0][1], _g[1][2] - _g[0][2]], [_g[2][0] - _g[0][0], _g[2][1] - _g[0][1], _g[2][2] - _g[0][2]]));
            if (rv_dot(_n, _w) < 0) _n = [-_n[0], -_n[1], -_n[2]];
            array_push(_p, [_g[0][0], _g[0][1], _g[0][2], _n[0], _n[1], _n[2]]);
        }
        for (var _j = 0; _j < _grid; _j++) for (var _i = 0; _i < _grid; _i++)
        {
            var _o = _j * (_grid + 1) + _i, _c = [_o, _o + 1, _o + _grid + 2, _o, _o + _grid + 2, _o + _grid + 1];
            for (var _k = 0; _k < 6; _k++) { var _v = _p[_c[_k]]; _m.vert(_v[0], _v[1], _v[2], _v[3], _v[4], _v[5]); }
        }
    }
    return _m.done();
}

/// A ball seen from inside, for the picture of the sky. The seam is behind the pilot
function rv_dome(_r)
{
    static format = undefined;      // kept: a buffer that is drawn needs its format
    if (format == undefined)
    {
        vertex_format_begin(); vertex_format_add_position_3d(); vertex_format_add_colour(); vertex_format_add_texcoord();
        format = vertex_format_end();
    }
    var _b = vertex_create_buffer();
    vertex_begin(_b, format);
    for (var _j = 0; _j < 32; _j++) for (var _i = 0; _i < 64; _i++) for (var _k = 0; _k < 6; _k++)
    {
        var _u = (_i + ((_k == 1 || _k == 2 || _k == 4) ? 1 : 0)) / 64, _v = (_j + ((_k == 2 || _k == 4 || _k == 5) ? 1 : 0)) / 32, _a = (_u - 0.5) * 360, _l = (0.5 - _v) * 180;
        vertex_position_3d(_b, _r * dsin(_a) * dcos(_l), _r * dcos(_a) * dcos(_l), _r * dsin(_l)); vertex_colour(_b, c_white, 1); vertex_texcoord(_b, _u, _v);
    }
    vertex_end(_b); vertex_freeze(_b);
    return _b;
}

/// One soft square of light in the open buffer _b, turned to the eye. _to: a streak from here to there
function rv_spark(_b, _x, _y, _z, _size, _col, _power)
{
    var _r = rv_unit([_y, -_x, 0]), _u = rv_unit(rv_cross(_r, [_x, _y, _z]));
    for (var _k = 0; _k < 6; _k++)
    {
        var _i = (_k == 1 || _k == 2 || _k == 4) ? 1 : -1, _j = (_k == 2 || _k == 4 || _k == 5) ? 1 : -1;
        vertex_position_3d(_b, _x + (_r[0] * _i + _u[0] * _j) * _size, _y + (_r[1] * _i + _u[1] * _j) * _size, _z + (_r[2] * _i + _u[2] * _j) * _size);
        vertex_normal(_b, 0, 0, 1); vertex_colour(_b, _col, _power); vertex_texcoord(_b, (_i + 1) / 2, (_j + 1) / 2);
    }
}
function rv_streak(_b, _x, _y, _z, _x2, _y2, _z2, _wide, _col, _power)
{
    var _s = rv_unit(rv_cross([_x2 - _x, _y2 - _y, _z2 - _z], [(_x + _x2) / 2, (_y + _y2) / 2, (_z + _z2) / 2]));
    for (var _k = 0; _k < 6; _k++)
    {
        var _i = (_k == 1 || _k == 2 || _k == 4) ? 1 : -1, _j = _k == 2 || _k == 4 || _k == 5;
        vertex_position_3d(_b, (_j ? _x2 : _x) + _s[0] * _i * _wide, (_j ? _y2 : _y) + _s[1] * _i * _wide, (_j ? _z2 : _z) + _s[2] * _i * _wide);
        vertex_normal(_b, 0, 0, 1); vertex_colour(_b, _col, _power); vertex_texcoord(_b, (_i + 1) / 2, _j ? 1 : 0);
    }
}
function rv_stars()
{
    var _b = vertex_create_buffer();
    vertex_begin(_b, rv_format());
    for (var _i = 0; _i < 1500; _i++)
    {
        var _z = rv_hash(_i, 1) * 2 - 1, _a = rv_hash(_i, 2) * 360, _r = 390 * sqrt(1 - _z * _z), _h = rv_hash(_i, 3), _q = _h * _h * _h * _h;
        rv_spark(_b, dcos(_a) * _r, dsin(_a) * _r, _z * 390, 0.45 + 1.5 * _q, merge_colour(#9fc4ff, #ffe2b8, rv_hash(_i, 4)), 0.35 + 0.65 * _q);
    }
    vertex_end(_b); vertex_freeze(_b);
    return _b;
}

/// A place on the console: _yaw in degrees to the right, _t from 0 (near) to 1 (far) on its slope
function rv_console(_yaw, _t, _lift = 0)
{
    var _d = [dsin(_yaw), dcos(_yaw)], _k = 0.70710678, _r = lerp(0.84, 1.235, _t) - _lift * _k, _z = lerp(-0.74, -0.345, _t) + _lift * _k;
    return { o: [_d[0] * _r, _d[1] * _r, _z], r: [_d[1], -_d[0], 0], u: [_d[0] * _k, _d[1] * _k, _k], n: [-_d[0] * _k, -_d[1] * _k, _k] };
}
/// The same for something that stands on the console and looks at the pilot. _lean: degrees backwards
function rv_stand(_yaw, _r, _z, _lean)
{
    var _d = [dsin(_yaw), dcos(_yaw)], _c = dcos(_lean), _s = dsin(_lean);
    return { o: [_d[0] * _r, _d[1] * _r, _z], r: [_d[1], -_d[0], 0], u: [_d[0] * _s, _d[1] * _s, _c], n: [-_d[0] * _c, -_d[1] * _c, _s] };
}

/// The whole cabin. _screens: [{ at (a frame), w, h, round, edge }]
function rv_cabin(_screens)
{
    var _m = new RvMesh();
    // the console: a line that goes round the pilot. r, z, colour, gloss, shine, shade
    var _p = [[0.60, -1.20, #15181d, 0.2, 0, 0.5], [0.71, -0.815, #1b1e24, 0.3, 0, 0.9], [0.735, -0.785, #24272e, 0.6, 0, 1], [0.77, -0.768, #ff8a2a, 0.5, 0.35, 1], [0.777, -0.766, #24272e, 0.6, 0, 1], [0.815, -0.762, #2b2f37, 0.5, 0, 0.9], [0.84, -0.74, #3a414d, 0.45, 0, 0.85],
        [1.235, -0.345, #434b58, 0.45, 0, 1], [1.262, -0.322, #59626f, 0.7, 0, 1], [1.30, -0.312, #333944, 0.4, 0, 1], [1.42, -0.325, #2a2f38, 0.25, 0, 0.95], [1.75, -0.40, #181b21, 0.2, 0, 0.8], [2.3, -0.62, #121418, 0.1, 0, 0.7]];
    for (var _i = 0; _i < array_length(_p) - 1; _i++) for (var _a = -110; _a < 110; _a += 5)
    {
        var _q = _p[_i], _s = _p[_i + 1], _n = rv_unit([_q[1] - _s[1], 0, _s[0] - _q[0]]);
        _m.paint(_q[2], _q[3], _q[4], _q[5]);
        for (var _k = 0; _k < 6; _k++)
        {
            var _b = _a + ((_k == 1 || _k == 2 || _k == 4) ? 5 : 0), _e = (_k == 2 || _k == 4 || _k == 5) ? _s : _q;
            _m.at([0, 0, 0], [1, 0, 0], [0, 1, 0], [0, 0, 1]);
            _m.vert(dsin(_b) * _e[0], dcos(_b) * _e[0], _e[1], dsin(_b) * _n[0], dcos(_b) * _n[0], _n[2]);
        }
    }
    // seams between the panels of the console and its deck
    for (var _i = 0; _i < 8; _i++)
    {
        var _yaw = [-86, -61, -13, 13, 61, 86, -35.6, 35.6][_i], _f = rv_console(_yaw, 0.5);
        _m.at(_f.o, _f.r, _f.u, _f.n).paint(#0b0d10, 0.1).box(0, 0, 0, 0.005, 0.55, 0.003, 0.001);
        for (var _k = -1; _k <= 1; _k += 2) for (var _j = -1; _j <= 1; _j += 2) _m.paint(#8d95a3, 0.9).drum(_k * 0.013, _j * 0.262, 0, 0.004, 0.005, 0.004, 8);
    }
    for (var _i = 0; _i < 9; _i++)
    {
        var _yaw = -80 + _i * 20, _f = rv_stand(_yaw, 1.6, -0.366, 78);
        _m.at(_f.o, _f.r, _f.u, _f.n).paint(#0c0e12, 0.1).box(0, 0, 0.002, 0.006, 0.5, 0.004, 0.001);
        // slits for the warm air
        if (_i mod 2 == 1) for (var _k = 0; _k < 6; _k++) _m.paint(#08090c, 0.05).box(0.27 + 0, -0.10 + _k * 0.036, 0.003, 0.17, 0.014, 0.004, 0.001);
    }
    // the screens' frames
    for (var _i = 0; _i < array_length(_screens); _i++)
    {
        var _s = _screens[_i], _f = _s.at;
        _m.at(_f.o, _f.r, _f.u, _f.n).paint(#4a515e, 0.9).frame(_s.w, _s.h, _s.round, _s.edge, _s.edge * 0.75);
        _m.paint(#08090b, 0.1).box(0, 0, -0.012, _s.w * 0.98, _s.h * 0.98, 0.012, 0.002);
        // a thin line of light round it
        _m.paint(_s.tint, 0, 0.75).frame(_s.w + _s.edge * 2.15, _s.h + _s.edge * 2.15, _s.round + _s.edge, 0.004, 0.0035);
        if (_s.edge < 0.02) continue;
        for (var _k = 0; _k < 4; _k++) _m.paint(#a9b1bf, 1).drum((_k mod 2 == 0 ? -1 : 1) * (_s.w / 2 - _s.round * 0.29 + _s.edge * 0.36), (_k < 2 ? -1 : 1) * (_s.h / 2 - _s.round * 0.29 + _s.edge * 0.36), _s.edge * 0.75, 0.003, 0.0055, 0.0045, 10);
    }
    // the robot's screen stands on an arm
    var _f = rv_stand(-31, 1.36, -0.33, 0);
    _m.at(_f.o, _f.r, _f.u, _f.n).paint(#2a2e36, 0.7).box(0, 0.05, -0.045, 0.10, 0.16, 0.05, 0.008).paint(#5a6270, 0.9).box(0, 0.03, -0.012, 0.045, 0.12, 0.03, 0.004);
    // switches, knobs and little lamps: on both sides of the round instruments
    var _lamps = [ #38e0ff, #ffb23e, #4ff0a0, #ff5a5a, #c9d4ff];
    for (var _side = -1; _side <= 1; _side += 2)
    {
        for (var _j = 0; _j < 5; _j++) for (var _i = 0; _i < 8; _i++)
        {
            // the buttons that Rive draws are on the right: small things only outside of them
            if ((_side == 1 && _i < 3) || _i == 4) continue;
            var _g = rv_console(_side * (40 + _i * 5.2), 0.14 + _j * 0.18), _h = rv_hash(_i, _j, _side + 5);
            _m.at(_g.o, _g.r, _g.u, _g.n);
            if (_h < 0.4)
            {
                _m.paint(#15181d, 0.5).box(0, 0, 0.004, 0.062, 0.05, 0.008, 0.002);
                _m.paint(#d7dce6, 0.9).box((_h < 0.2 ? -1 : 1) * 0.006, 0.004, 0.016, 0.016, 0.022, 0.022, 0.003);
                _m.paint(_lamps[floor(_h * 12)], 0, 1).box(0, 0.019, 0.009, 0.030, 0.005, 0.002, 0.0005);
            }
            else if (_h < 0.7)
            {
                _m.paint(#101216, 0.4).drum(0, 0, 0, 0.004, 0.028, 0.028, 20).paint(#3b414c, 0.9).drum(0, 0, 0.004, 0.020, 0.021, 0.018, 18);
                _m.paint(#ffffff, 0, 0.8).box(0.004, 0.010, 0.0245, 0.003, 0.014, 0.001, 0.0003);
            }
            else for (var _k = 0; _k < 4; _k++)
            {
                var _on = rv_hash(_k, _i + _j * 3, _side) > 0.45;
                _m.paint(#0e1014, 0.4).box(-0.024 + (_k mod 2) * 0.03 + 0.009, -0.013 + (_k div 2) * 0.027, 0.004, 0.026, 0.022, 0.008, 0.002);
                _m.paint(_lamps[(_k + _i + _j) mod 5], 0.6, _on ? 0.9 : 0.08).box(-0.024 + (_k mod 2) * 0.03 + 0.009, -0.013 + (_k div 2) * 0.027, 0.009, 0.019, 0.015, 0.006, 0.002);
            }
        }
    }
    // the row of lamps on the console's upper edge
    for (var _i = 0; _i < 29; _i++)
    {
        var _g = rv_console(-70 + _i * 5, 0.985);
        _m.at(_g.o, _g.r, _g.u, _g.n).paint(abs(_i - 14) < 3 ? #38e0ff : #ff9a3a, 0, 0.8).box(0, 0, 0.002, 0.036, 0.0035, 0.002, 0.0005);
    }
    // the window's frame: beams from the deck to the roof
    var _beam = function(_m, _a, _b, _w, _d, _col, _light)
    {
        var _u = rv_unit([_b[0] - _a[0], _b[1] - _a[1], _b[2] - _a[2]]), _c = [(_a[0] + _b[0]) / 2, (_a[1] + _b[1]) / 2, (_a[2] + _b[2]) / 2];
        var _r = rv_unit(rv_cross(_u, _c)), _n = rv_cross(_r, _u), _l = point_distance_3d(_a[0], _a[1], _a[2], _b[0], _b[1], _b[2]);
        if (rv_dot(_n, _c) > 0) _n = [-_n[0], -_n[1], -_n[2]];
        _m.at(_c, _r, _u, _n).paint(_col, 0.5).box(0, 0, 0, _w, _l, _d, _w * 0.16).paint(#4b525f, 0.8).box(0, 0, _d / 2, _w * 0.42, _l, 0.012, 0.004);
        if (_light) _m.paint(#38c8ff, 0, 0.55).box(0, 0, _d / 2 + 0.007, _w * 0.06, _l * 0.9, 0.002, 0.0005);
        for (var _i = 0; _i < 12; _i++) for (var _k = -1; _k <= 1; _k += 2) _m.paint(#9aa3b2, 1).drum(_k * _w * 0.32, (_i - 5.5) / 12 * _l, _d / 2, 0.004, 0.006, 0.005, 8);
    };
    for (var _s = -1; _s <= 1; _s += 2)
    {
        _beam(_m, [_s * 1.12, 1.42, -0.42], [_s * 0.66, 1.18, 0.98], 0.085, 0.09, #2b3038, true);
        _beam(_m, [_s * 1.85, 0.50, -0.42], [_s * 0.86, 0.35, 1.02], 0.12, 0.10, #262a32, false);
        _beam(_m, [_s * 0.66, 1.18, 0.98], [_s * 0.86, 0.35, 1.02], 0.10, 0.09, #2b3038, false);
        _beam(_m, [_s * 1.62, 1.02, -0.40], [_s * 1.88, 0.42, -0.40], 0.10, 0.08, #262a32, false);
    }
    _beam(_m, [-0.70, 1.18, 0.98], [0.70, 1.18, 0.98], 0.11, 0.09, #2b3038, false);
    // the roof with its lamps, for the pictures from further back
    for (var _i = -2; _i <= 2; _i++)
    {
        _m.at([_i * 0.27, 0.75, 1.02], [1, 0, 0], [0, 1, 0], [0, 0, -1]).paint(#23272e, 0.4).box(0, 0, 0, 0.25, 0.75, 0.04, 0.01);
        _m.paint(#ffd9a0, 0, 0.9).box(0, 0.1, 0.021, 0.10, 0.02, 0.003, 0.001);
    }
    return _m.done();
}
