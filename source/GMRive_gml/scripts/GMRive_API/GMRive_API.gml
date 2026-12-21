// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum RiveError
{
    Ok = 0,
    NotReady = -1,
    InvalidHandle = -2,
    NotFound = -3,
    WrongType = -4,
    InvalidData = -5,
    InvalidArgument = -6,
    NotSupported = -7,
    Graphics = -8
}

enum RiveFit
{
    Fill = 0,
    Contain = 1,
    Cover = 2,
    FitWidth = 3,
    FitHeight = 4,
    None = 5,
    ScaleDown = 6,
    Layout = 7
}

enum RiveInput
{
    None = 0,
    Number = 1,
    Bool = 2,
    Trigger = 3
}

enum RiveData
{
    None = 0,
    String = 1,
    Number = 2,
    Bool = 3,
    Color = 4,
    List = 5,
    Enum = 6,
    Trigger = 7,
    ViewModel = 8,
    Integer = 9,
    ListIndex = 10,
    Image = 11,
    Artboard = 12,
    Font = 13
}

enum RiveFileState
{
    None = 0,
    Loading = 1,
    Ready = 2,
    Failed = 3
}

enum RiveNode
{
    X = 0,
    Y = 1,
    Rotation = 2,
    ScaleX = 3,
    ScaleY = 4,
    WorldX = 5,
    WorldY = 6
}

enum RivePointer
{
    Move = 0,
    Down = 1,
    Up = 2,
    Exit = 3
}

// #####################################################################
// # Constructors
// #####################################################################

// #####################################################################
// # Codecs
// #####################################################################

// #####################################################################
// # Functions
// #####################################################################

/**
 * @param {Function} _callback
 * @returns {Real}
 */
function __rive_set_listener(_callback)
{
    var __available__ = __GMRive_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRive_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = ____rive_set_listener(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _device
 * @param {Real} _context
 * @returns {Real}
 */
function __rive_set_graphics(_device, _context)
{
    var __available__ = __GMRive_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _device, type: Int64
    if (!is_numeric(_device)) show_error($"{_GMFUNCTION_} :: _device expected number", true);
    buffer_write(__args_buffer__, buffer_u64, _device);

    // param: _context, type: Int64
    if (!is_numeric(_context)) show_error($"{_GMFUNCTION_} :: _context expected number", true);
    buffer_write(__args_buffer__, buffer_u64, _context);

    var __return_value__ = ____rive_set_graphics(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function __rive_init (no wrapper is required)


// Skipping function rive_shutdown (no wrapper is required)


// Skipping function rive_is_ready (no wrapper is required)


// Skipping function rive_get_version (no wrapper is required)


// Skipping function rive_get_runtime_version (no wrapper is required)


// Skipping function rive_get_renderer (no wrapper is required)


// Skipping function rive_last_error (no wrapper is required)


/**
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function __rive_file_open(_data, _offset, _size)
{
    var __available__ = __GMRive_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);
    __GMRive_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    var __return_value__ = ____rive_file_open(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function rive_file_destroy (no wrapper is required)


// Skipping function rive_file_get_state (no wrapper is required)


// Skipping function __rive_file_describe (no wrapper is required)


/**
 * @param {Real} _file
 * @param {String} _name
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function __rive_file_set_asset(_file, _name, _data, _offset, _size)
{
    var __available__ = __GMRive_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _file, type: Int32
    if (!is_numeric(_file)) show_error($"{_GMFUNCTION_} :: _file expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _file);

    // param: _name, type: String
    if (!is_string(_name)) show_error($"{_GMFUNCTION_} :: _name expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_name));
    buffer_write(__args_buffer__, buffer_string, _name);

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);
    __GMRive_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    var __return_value__ = ____rive_file_set_asset(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function rive_player_create (no wrapper is required)


// Skipping function rive_player_create_animation (no wrapper is required)


// Skipping function rive_player_destroy (no wrapper is required)


// Skipping function rive_player_exists (no wrapper is required)


// Skipping function rive_player_advance (no wrapper is required)


// Skipping function __rive_player_picture (no wrapper is required)


// Skipping function rive_player_get_width (no wrapper is required)


// Skipping function rive_player_get_height (no wrapper is required)


// Skipping function rive_player_set_size (no wrapper is required)


// Skipping function rive_player_reset_size (no wrapper is required)


// Skipping function __rive_player_input_set (no wrapper is required)


// Skipping function __rive_player_input_get (no wrapper is required)


// Skipping function __rive_player_input_type (no wrapper is required)


// Skipping function rive_player_pointer (no wrapper is required)


// Skipping function rive_player_hit_test (no wrapper is required)


// Skipping function __rive_player_text_set (no wrapper is required)


// Skipping function __rive_player_text_get (no wrapper is required)


// Skipping function rive_player_node_set (no wrapper is required)


// Skipping function rive_player_node_get (no wrapper is required)


// Skipping function rive_player_apply_animation (no wrapper is required)


// Skipping function rive_player_get_time (no wrapper is required)


// Skipping function rive_player_set_time (no wrapper is required)


// Skipping function rive_player_bind (no wrapper is required)


// Skipping function rive_player_data_type (no wrapper is required)


// Skipping function __rive_player_data_set_number (no wrapper is required)


// Skipping function __rive_player_data_set_text (no wrapper is required)


// Skipping function __rive_player_data_get_number (no wrapper is required)


// Skipping function __rive_player_data_get_text (no wrapper is required)


/**
 * @param {Real} _player
 * @param {String} _path
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function __rive_player_data_set_image(_player, _path, _data, _offset, _size)
{
    var __available__ = __GMRive_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _player, type: Int32
    if (!is_numeric(_player)) show_error($"{_GMFUNCTION_} :: _player expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _player);

    // param: _path, type: String
    if (!is_string(_path)) show_error($"{_GMFUNCTION_} :: _path expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_path));
    buffer_write(__args_buffer__, buffer_string, _path);

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);
    __GMRive_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    var __return_value__ = ____rive_player_data_set_image(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function __rive_player_data_watch (no wrapper is required)


// Skipping function __rive_draw_begin (no wrapper is required)


// Skipping function __rive_draw_player (no wrapper is required)


// Skipping function __rive_draw_end (no wrapper is required)


/// @ignore
function __GMRive_get_decoders()
{
    static __decoders__ = [];
    return __decoders__;
}
/// @ignore
function __GMRive_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(function(_buffer, _size) {
        // tools/patch_callbacks_web.py
        var _n = __GMRive_invocation_handler(_buffer, _size);
        if (_n > 0 && os_browser != browser_not_a_browser)
        {
            var _b = __ext_core_get_async_buffer(); // writes "undefined" over the first byte
            buffer_set_used_size(_b, _n);
            buffer_poke(_b, 0, buffer_u8, EXT_CORE_GM_TYPE_ARRAY);
        }
        return _n;
    }, __GMRive_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMRive_is_available()
{
    static __available__ = extension_exists("GMRive");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export RiveError, RiveFit, RiveInput, RiveData, RiveFileState, RiveNode, RivePointer, __rive_set_listener, __rive_set_graphics, __rive_file_open, __rive_file_set_asset, __rive_player_data_set_image
