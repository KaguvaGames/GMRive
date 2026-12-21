// GMRive: the functions that need GameMaker itself (files, surfaces, the mouse). The others are in GMRive_API.
//
//   Create:  rive_init();
//            file = rive_file_load("button.riv", function(_file, _ok) { if (_ok) player = rive_player_create(_file, "", ""); });
//            player = 0;
//   Step:    if (player) { rive_player_pointers(player); rive_player_advance(player, delta_time / 1000000); }
//   Draw:    if (player) rive_player_draw(player, 100, 100, 300, 200);
//   Clean Up: rive_end();

/// @ignore
function __rive()
{
    static _g = { files: {}, players: {}, layer: -1, layer_w: 0, layer_h: 0, layer_open: false, ratio: 1, listening: false };
    return _g;
}

/// @func rive_init([folder])
/// @desc Starts. Call it before the other functions, in a Create event or later.
///       HTML5: Rive's web runtime is fetched, which takes a moment. Files can be loaded right away, they wait for it.
/// @param {String} [folder] HTML5: where rive.js and rive.wasm are ("" is html5game's Included Files)
/// @returns {Real} a RiveError: Ok is 0
function rive_init(_folder = "")
{
    var _g = __rive();
    if (!_g.listening) { __rive_set_listener(__rive_told); _g.listening = true; }
    if (os_type == os_windows && os_browser == browser_not_a_browser)
    {
        var _info = os_get_info();
        __rive_set_graphics(int64(_info[? "video_d3d11_device"]), int64(_info[? "video_d3d11_context"]));
        ds_map_destroy(_info);
    }
    return __rive_init(_folder);
}

/// @func rive_end()
/// @desc Ends everything: files, players and their surfaces. All handles become invalid.
/// @returns {Real} a RiveError
function rive_end()
{
    var _g = __rive(), _n = variable_struct_get_names(_g.players);
    for (var _i = 0; _i < array_length(_n); _i++) __rive_forget(_n[_i]);
    _g.players = {};
    _g.files = {};
    if (surface_exists(_g.layer)) surface_free(_g.layer);
    _g.layer = -1;
    _g.layer_open = false;
    return rive_shutdown();
}

/// @func rive_set_pixel_ratio(ratio)
/// @desc How many pixels of a picture go into one unit of the size you draw it with (1). 2 is right when the game's camera or
///       window makes everything twice as big: the shapes stay sharp.
function rive_set_pixel_ratio(_ratio) { __rive().ratio = clamp(_ratio, 0.05, 16); }

// everything that Rive tells comes in here
/// @ignore
function __rive_told(_what, _id, _name, _json)
{
    var _g = __rive(), _key = string(_id);
    if (_what == 0)   // a file: loaded, or a text that says why not
    {
        var _f = _g.files[$ _key];
        if (_f == undefined) return;
        variable_struct_remove(_g.files, _key);
        if (_f != -1) _f(_id, _name == "");
        return;
    }
    var _p = _g.players[$ _key];
    if (_p == undefined) return;
    if (_what == 1) { if (_p.on_event != undefined) _p.on_event(_id, _name, json_parse(_json)); }
    else
    {
        var _w = _p.watch[$ _name];
        if (_w != undefined) _w(_id, _name, rive_player_data_get(_id, _name));
    }
}

// --------------------------------------------------------------------------------------------------------------------
// Files
// --------------------------------------------------------------------------------------------------------------------

/// @ignore
function __rive_bytes(_filename)
{
    var _b = buffer_load(_filename);
    // Linux, iPhone: Included Files have small letters there
    if (!buffer_exists(_b)) _b = buffer_load(string_lower(_filename));
    return _b;
}

/// @func rive_file_load(filename, [callback])
/// @desc Loads a .riv file: an Included File or any other that the game can read.
/// @param {String} filename
/// @param {Function} [callback] function(file, ok), called one step later (HTML5: when it is loaded)
/// @returns {Real} the file, 0 when it can't be read
function rive_file_load(_filename, _callback = undefined)
{
    var _b = __rive_bytes(_filename);
    if (!buffer_exists(_b)) return __rive_file_missing(_filename);
    var _f = rive_file_load_buffer(_b, 0, -1, _callback);
    buffer_delete(_b);
    return _f;
}

/// @ignore
function __rive_file_missing(_filename)
{
    show_debug_message($"GMRive: no file \"{_filename}\"");
    return 0;
}

/// @func rive_file_load_buffer(buffer, [offset], [size], [callback])
/// @desc Loads a .riv file that is in a buffer. The buffer can be deleted right after.
/// @returns {Real} the file, 0 when it is damaged
function rive_file_load_buffer(_buffer, _offset = 0, _size = -1, _callback = undefined)
{
    if (_size < 0) _size = buffer_get_size(_buffer) - _offset;
    var _f = __rive_file_open(_buffer, _offset, _size);
    if (_f != 0) __rive().files[$ string(_f)] = _callback ?? -1;
    return _f;
}

/// @func rive_file_get_info(file)
/// @desc What is in the file: { artboards: [{ name, width, height, animations: [{ name, duration, fps, loop }],
///       state_machines: [{ name, inputs: [{ name, type }] }] }], view_models: [{ name, instances: [name], properties: [{ name, type }] }],
///       assets: [{ name, file, type, inside }] }. The type of a property is a RiveData.
/// @returns {Struct}
function rive_file_get_info(_file)
{
    var _s = json_parse(__rive_file_describe(_file));
    _s[$ "artboards"] ??= [];
    _s[$ "view_models"] ??= [];
    _s[$ "assets"] ??= [];
    return _s;
}

/// @func rive_file_set_asset(file, name, source, [offset], [size])
/// @desc Gives the file a picture (PNG, JPEG, WebP) or a font (TTF, OTF) that was not exported with it.
/// @param {Real} file
/// @param {String} name as in rive_file_get_info
/// @param {String|Id.Buffer} source a file's name or a buffer
/// @returns {Real} a RiveError
function rive_file_set_asset(_file, _name, _source, _offset = 0, _size = -1)
{
    if (!is_string(_source)) return __rive_file_set_asset(_file, _name, _source, _offset, _size);
    var _b = __rive_bytes(_source);
    if (!buffer_exists(_b)) return RiveError.NotFound;
    var _r = __rive_file_set_asset(_file, _name, _b, 0, -1);
    buffer_delete(_b);
    return _r;
}

// --------------------------------------------------------------------------------------------------------------------
// Players
// --------------------------------------------------------------------------------------------------------------------

/// @ignore
function __rive_data(_player)
{
    var _all = __rive().players, _k = string(_player), _p = _all[$ _k];
    if (_p == undefined)
    {
        _p = { surface: -1, w: 0, h: 0, look: "", shown: -1, on_event: undefined, watch: {},
               sx: 0, sy: 0, tx: 0, ty: 0, px: array_create(5, -1), py: array_create(5, -1), inside: array_create(5, false) };
        _all[$ _k] = _p;
    }
    return _p;
}

/// @ignore
function __rive_forget(_key)
{
    var _all = __rive().players, _p = _all[$ _key];
    if (_p == undefined) return;
    if (surface_exists(_p.surface)) surface_free(_p.surface);
    variable_struct_remove(_all, _key);
}

/// @func rive_player_free(player)
/// @desc Ends a player and frees its surface. (rive_player_destroy leaves the surface.)
/// @returns {Real} a RiveError
function rive_player_free(_player)
{
    __rive_forget(string(_player));
    return rive_player_destroy(_player);
}

/// @func rive_player_set_event_callback(player, callback)
/// @desc callback: function(player, name, info), for every event of the state machine. info: { delay, properties: {...} }, and
///       url and target for events that open a page: GMRive never opens one by itself, call url_open when you want that.
///       undefined: no callback
function rive_player_set_event_callback(_player, _callback) { __rive_data(_player).on_event = _callback; }

/// @func rive_player_input_set(player, name, value, [path])
/// @desc Sets an input of the state machine: a number, or true or false.
/// @param {String} [path] the nested artboard it is in, "Menu/Button"
/// @returns {Real} a RiveError
function rive_player_input_set(_player, _name, _value, _path = "") { return __rive_player_input_set(_player, _name, _path, real(_value)); }

/// @func rive_player_input_fire(player, name, [path])
/// @desc Fires an input that is a trigger.
/// @returns {Real} a RiveError
function rive_player_input_fire(_player, _name, _path = "") { return __rive_player_input_set(_player, _name, _path, 1); }

/// @func rive_player_input_get(player, name, [path])
/// @returns {Real|Bool} 0 when there is no such input
function rive_player_input_get(_player, _name, _path = "")
{
    var _v = __rive_player_input_get(_player, _name, _path);
    return __rive_player_input_type(_player, _name, _path) == RiveInput.Bool ? _v > 0.5 : _v;
}

/// @func rive_player_input_type(player, name, [path])
/// @returns {Real} a RiveInput. None: there is no such input
function rive_player_input_type(_player, _name, _path = "") { return __rive_player_input_type(_player, _name, _path); }

/// @func rive_player_text_set(player, name, text, [path])
/// @desc Changes a text run. It has to have a name in the Rive editor, and "Export name" has to be on.
/// @returns {Real} a RiveError
function rive_player_text_set(_player, _name, _text, _path = "") { return __rive_player_text_set(_player, _name, _path, string(_text)); }

/// @func rive_player_text_get(player, name, [path])
/// @returns {String}
function rive_player_text_get(_player, _name, _path = "") { return __rive_player_text_get(_player, _name, _path); }

// --------------------------------------------------------------------------------------------------------------------
// View models (data binding). rive_player_bind first. path: "score", or "enemy/health" for a view model in another one
// --------------------------------------------------------------------------------------------------------------------

/// @func rive_player_data_set(player, path, value)
/// @desc Sets a text, number, true or false, or a choice of an enum (its name or its number).
/// @returns {Real} a RiveError
function rive_player_data_set(_player, _path, _value)
{
    return is_string(_value) ? __rive_player_data_set_text(_player, _path, _value) : __rive_player_data_set_number(_player, _path, real(_value));
}

/// @func rive_player_data_get(player, path)
/// @desc A text, number or bool; an enum's choice as text. undefined when it has no value that a game can read
function rive_player_data_get(_player, _path)
{
    switch (rive_player_data_type(_player, _path))
    {
        case RiveData.String: case RiveData.Enum: return __rive_player_data_get_text(_player, _path);
        case RiveData.Number: return __rive_player_data_get_number(_player, _path);
        case RiveData.Bool: return __rive_player_data_get_number(_player, _path) > 0.5;
        case RiveData.Color: return rive_player_data_get_color(_player, _path);
    }
    return undefined;
}

/// @func rive_player_data_fire(player, path)
/// @desc Fires a trigger.
/// @returns {Real} a RiveError
function rive_player_data_fire(_player, _path) { return __rive_player_data_set_number(_player, _path, 1); }

/// @func rive_player_data_set_color(player, path, color, [alpha])
/// @returns {Real} a RiveError
function rive_player_data_set_color(_player, _path, _color, _alpha = 1)
{
    var _a = round(clamp(_alpha, 0, 1) * 255);
    return __rive_player_data_set_number(_player, _path, _a * 16777216 + color_get_red(_color) * 65536 + color_get_green(_color) * 256 + color_get_blue(_color));
}

/// @func rive_player_data_get_color(player, path)
/// @returns {Constant.Color}
function rive_player_data_get_color(_player, _path)
{
    var _v = __rive_player_data_get_number(_player, _path);
    return make_color_rgb(floor(_v / 65536) mod 256, floor(_v / 256) mod 256, _v mod 256);
}

/// @func rive_player_data_get_alpha(player, path)
/// @desc How opaque a colour is, 0 to 1
/// @returns {Real}
function rive_player_data_get_alpha(_player, _path) { return floor(__rive_player_data_get_number(_player, _path) / 16777216) / 255; }

/// @func rive_player_data_set_image(player, path, source, [offset], [size])
/// @param {String|Id.Buffer} source a PNG, JPEG or WebP: a file's name or a buffer
/// @returns {Real} a RiveError
function rive_player_data_set_image(_player, _path, _source, _offset = 0, _size = -1)
{
    if (!is_string(_source)) return __rive_player_data_set_image(_player, _path, _source, _offset, _size);
    var _b = __rive_bytes(_source);
    if (!buffer_exists(_b)) return RiveError.NotFound;
    var _r = __rive_player_data_set_image(_player, _path, _b, 0, -1);
    buffer_delete(_b);
    return _r;
}

/// @func rive_player_data_on_change(player, path, callback)
/// @desc callback: function(player, path, value), every time the value changes. A trigger's value is undefined
/// @returns {Real} a RiveError
function rive_player_data_on_change(_player, _path, _callback)
{
    var _r = __rive_player_data_watch(_player, _path);
    if (_r == RiveError.Ok) __rive_data(_player).watch[$ _path] = _callback;
    return _r;
}

// --------------------------------------------------------------------------------------------------------------------
// Drawing
// --------------------------------------------------------------------------------------------------------------------

// Where the artboard goes in a rectangle: scale and place, into the player's data
/// @ignore
function __rive_place(_p, _player, _x, _y, _w, _h, _fit, _halign, _valign)
{
    if (_fit == RiveFit.Layout && (abs(rive_player_get_width(_player) - _w) > 0.01 || abs(rive_player_get_height(_player) - _h) > 0.01))
    {
        rive_player_set_size(_player, _w, _h);
        rive_player_advance(_player, 0);
    }
    var _aw = max(rive_player_get_width(_player), 0.0001), _ah = max(rive_player_get_height(_player), 0.0001);
    var _sx = _w / _aw, _sy = _h / _ah;
    switch (_fit)
    {
        case RiveFit.Contain: _sx = min(_sx, _sy); _sy = _sx; break;
        case RiveFit.Cover: _sx = max(_sx, _sy); _sy = _sx; break;
        case RiveFit.FitWidth: _sy = _sx; break;
        case RiveFit.FitHeight: _sx = _sy; break;
        case RiveFit.None: _sx = 1; _sy = 1; break;
        case RiveFit.ScaleDown: _sx = min(_sx, _sy, 1); _sy = _sx; break;
    }
    _p.sx = _sx;
    _p.sy = _sy;
    _p.tx = _x + (_w - _aw * _sx) * _halign / 2;   // fa_left 0, fa_center 1, fa_right 2
    _p.ty = _y + (_h - _ah * _sy) * _valign / 2;
}

// The surface becomes the target, and Rive's drawing begins. In a browser GameMaker only writes down what it has to do.
// Reading a point makes it do that, so that the surface really is the target; a size of 0 before it says that nobody needs the
// point (GMRive.js skips the reading itself, which would wait for the graphics card)
function __rive_target(_s, _w, _h)
{
    surface_set_target(_s);
    if (os_browser != browser_not_a_browser)
    {
        __rive_draw_begin(0, 0, c_black, 0);
        surface_getpixel(_s, 0, 0);
    }
    return __rive_draw_begin(_w, _h, c_black, 0);
}

/// @ignore
function __rive_surface(_s, _w, _h)
{
    if (surface_exists(_s))
    {
        if (surface_get_width(_s) == _w && surface_get_height(_s) == _h) return _s;
        surface_free(_s);
    }
    var _d = surface_get_depth_disable();
    surface_depth_disable(true);
    _s = surface_create(_w, _h);
    surface_depth_disable(_d);
    return _s;
}

/// @ignore
function __rive_show(_s, _x, _y, _w, _h, _alpha)
{
    var _k = 255 * clamp(_alpha, 0, 1);
    gpu_push_state();
    // the picture's colours are already multiplied with its alpha
    gpu_set_blendenable(true);
    gpu_set_blendmode_ext(bm_one, bm_inv_src_alpha);
    gpu_set_tex_filter(true);
    draw_surface_stretched_ext(_s, _x, _y, _w, _h, make_color_rgb(_k, _k, _k), _alpha);
    gpu_pop_state();
}

/// @func rive_player_draw(player, x, y, [width], [height], [fit], [halign], [valign], [alpha])
/// @desc Draws the player in a rectangle. Only in Draw events. Its picture is kept in a surface, and Rive draws it again
///       only when something moved.
/// @param {Real} player
/// @param {Real} x left side
/// @param {Real} y top
/// @param {Real} [width] the artboard's
/// @param {Real} [height] the artboard's
/// @param {Real} [fit] a RiveFit (Contain)
/// @param {Constant.HAlign} [halign] fa_center
/// @param {Constant.VAlign} [valign] fa_middle
/// @param {Real} [alpha] 1
/// @returns {Real} a RiveError
function rive_player_draw(_player, _x, _y, _width = undefined, _height = undefined, _fit = RiveFit.Contain, _halign = fa_center, _valign = fa_middle, _alpha = 1)
{
    if (!rive_player_exists(_player)) return RiveError.InvalidHandle;
    _width ??= rive_player_get_width(_player);
    _height ??= rive_player_get_height(_player);
    if (_width < 1 || _height < 1) return RiveError.InvalidArgument;
    var _p = __rive_data(_player), _q = __rive().ratio, _w = min(ceil(_width * _q), 8192), _h = min(ceil(_height * _q), 8192);
    __rive_place(_p, _player, _x, _y, _width, _height, _fit, _halign, _valign);
    var _look = $"{_width} {_height} {_fit} {_halign} {_valign}", _now = __rive_player_picture(_player);
    var _s = _p.surface, _fresh = !surface_exists(_s) || surface_get_width(_s) != _w || surface_get_height(_s) != _h;
    if (_fresh || _look != _p.look || _now != _p.shown)
    {
        _s = __rive_surface(_s, _w, _h);
        _p.surface = _s;
        if (!surface_exists(_s)) return RiveError.Graphics;
        var _kx = _w / _width, _ky = _h / _height;
        var _r = __rive_target(_s, _w, _h);
        if (_r == RiveError.Ok)
        {
            __rive_draw_player(_player, _p.sx * _kx, 0, 0, _p.sy * _ky, (_p.tx - _x) * _kx, (_p.ty - _y) * _ky, 0, 0, _w, _h);
            _r = __rive_draw_end();
        }
        surface_reset_target();
        if (_r != RiveError.Ok) return _r;
        _p.look = _look;
        _p.shown = _now;
    }
    __rive_show(_s, _x, _y, _width, _height, _alpha);
    return RiveError.Ok;
}

/// @func rive_player_get_surface(player)
/// @desc The surface of the last rive_player_draw, or -1. Its colours are multiplied with its alpha: draw it with
///       gpu_set_blendmode_ext(bm_one, bm_inv_src_alpha). Don't free it.
/// @returns {Id.Surface}
function rive_player_get_surface(_player)
{
    var _p = __rive().players[$ string(_player)];
    return _p != undefined && surface_exists(_p.surface) ? _p.surface : -1;
}

/// @func rive_layer_begin(width, height)
/// @desc Many players in one picture, which is much faster than one picture for each: begin, rive_layer_add for every player,
///       rive_layer_end. Nothing else can be drawn in between.
/// @returns {Real} a RiveError
function rive_layer_begin(_width, _height)
{
    var _g = __rive();
    if (_g.layer_open) return RiveError.InvalidArgument;
    if (_width < 1 || _height < 1) return RiveError.InvalidArgument;
    var _w = min(ceil(_width * _g.ratio), 8192), _h = min(ceil(_height * _g.ratio), 8192);
    _g.layer = __rive_surface(_g.layer, _w, _h);
    if (!surface_exists(_g.layer)) return RiveError.Graphics;
    var _r = __rive_target(_g.layer, _w, _h);
    if (_r != RiveError.Ok) { surface_reset_target(); return _r; }
    _g.layer_w = _width;
    _g.layer_h = _height;
    _g.layer_open = true;
    return RiveError.Ok;
}

/// @func rive_layer_add(player, x, y, [width], [height], [fit], [halign], [valign])
/// @desc x, y: in the layer. What does not fit in the rectangle is cut off.
/// @returns {Real} a RiveError
function rive_layer_add(_player, _x, _y, _width = undefined, _height = undefined, _fit = RiveFit.Contain, _halign = fa_center, _valign = fa_middle)
{
    var _g = __rive();
    if (!_g.layer_open) return RiveError.InvalidArgument;
    if (!rive_player_exists(_player)) return RiveError.InvalidHandle;
    _width ??= rive_player_get_width(_player);
    _height ??= rive_player_get_height(_player);
    var _p = __rive_data(_player), _q = _g.ratio;
    __rive_place(_p, _player, _x, _y, _width, _height, _fit, _halign, _valign);
    return __rive_draw_player(_player, _p.sx * _q, 0, 0, _p.sy * _q, _p.tx * _q, _p.ty * _q, _x * _q, _y * _q, _width * _q, _height * _q);
}

/// @func rive_layer_end(x, y, [alpha])
/// @desc Draws the layer here.
/// @returns {Real} a RiveError
function rive_layer_end(_x, _y, _alpha = 1)
{
    var _g = __rive();
    if (!_g.layer_open) return RiveError.InvalidArgument;
    _g.layer_open = false;
    var _r = __rive_draw_end();
    surface_reset_target();
    if (_r != RiveError.Ok) return _r;
    __rive_show(_g.layer, _x, _y, _g.layer_w, _g.layer_h, _alpha);
    return RiveError.Ok;
}

// --------------------------------------------------------------------------------------------------------------------
// The mouse and fingers
// --------------------------------------------------------------------------------------------------------------------

/// @func rive_player_to_artboard(player, x, y)
/// @desc From where it was drawn last (rive_player_draw, rive_layer_add) to a place on the artboard
/// @returns {Struct} { x, y }
function rive_player_to_artboard(_player, _x, _y)
{
    var _p = __rive_data(_player);
    return _p.sx == 0 || _p.sy == 0 ? { x: -1, y: -1 } : { x: (_x - _p.tx) / _p.sx, y: (_y - _p.ty) / _p.sy };
}

/// @func rive_player_pointers(player, [gui])
/// @desc Hands the mouse and up to five fingers to the player, where it was drawn last. Call it in every Step event, before
///       rive_player_advance.
/// @param {Real} player
/// @param {Bool} [gui] true when it is drawn in a Draw GUI event
function rive_player_pointers(_player, _gui = false)
{
    var _p = __rive_data(_player);
    if (_p.sx == 0 || _p.sy == 0) return;
    var _touch = os_type == os_android || os_type == os_ios;
    for (var _i = 0; _i < 5; _i++)
    {
        var _down = device_mouse_check_button(_i, mb_left), _up = device_mouse_check_button_released(_i, mb_left);
        var _here = _down || _up || (_i == 0 && !_touch);
        if (!_here)
        {
            if (_p.inside[_i]) rive_player_pointer(_player, RivePointer.Exit, _p.px[_i], _p.py[_i], _i);
            _p.inside[_i] = false;
            continue;
        }
        var _x = ((_gui ? device_mouse_x_to_gui(_i) : device_mouse_x(_i)) - _p.tx) / _p.sx;
        var _y = ((_gui ? device_mouse_y_to_gui(_i) : device_mouse_y(_i)) - _p.ty) / _p.sy;
        if (!_p.inside[_i] || _x != _p.px[_i] || _y != _p.py[_i]) rive_player_pointer(_player, RivePointer.Move, _x, _y, _i);
        _p.inside[_i] = true;
        _p.px[_i] = _x;
        _p.py[_i] = _y;
        if (device_mouse_check_button_pressed(_i, mb_left)) rive_player_pointer(_player, RivePointer.Down, _x, _y, _i);
        if (_up) rive_player_pointer(_player, RivePointer.Up, _x, _y, _i);
    }
}
