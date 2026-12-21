// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMRiveInternal_native.h"
#include "GMRiveInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMRive_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMRive_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT double __EXT_NATIVE____rive_set_listener(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = __rive_set_listener(callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____rive_set_graphics(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: device, type: Int64
    std::int64_t device = gm::wire::codec::readValue<std::int64_t>(__br);

    // field: context, type: Int64
    std::int64_t context = gm::wire::codec::readValue<std::int64_t>(__br);

    auto&& __result = __rive_set_graphics(device, context);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____rive_init(char* folder)
{
    auto&& __result = __rive_init(folder);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rive_shutdown()
{
    auto&& __result = rive_shutdown();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rive_is_ready()
{
    auto&& __result = rive_is_ready();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__rive_get_version()
{
    static std::string __result;
    __result = rive_get_version();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__rive_get_runtime_version()
{
    static std::string __result;
    __result = rive_get_runtime_version();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__rive_get_renderer()
{
    static std::string __result;
    __result = rive_get_renderer();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__rive_last_error()
{
    static std::string __result;
    __result = rive_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE____rive_file_open(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = __rive_file_open(data, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rive_file_destroy(double file)
{
    auto&& __result = rive_file_destroy(static_cast<std::int32_t>(file));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rive_file_get_state(double file)
{
    auto&& __result = rive_file_get_state(static_cast<std::int32_t>(file));
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE____rive_file_describe(double file)
{
    static std::string __result;
    __result = __rive_file_describe(static_cast<std::int32_t>(file));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE____rive_file_set_asset(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: file, type: Int32
    std::int32_t file = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: name, type: String
    std::string_view name = gm::wire::codec::readValue<std::string_view>(__br);

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = __rive_file_set_asset(file, name, data, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rive_player_create(double file, char* artboard, char* state_machine)
{
    auto&& __result = rive_player_create(static_cast<std::int32_t>(file), artboard, state_machine);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rive_player_create_animation(double file, char* artboard, char* animation)
{
    auto&& __result = rive_player_create_animation(static_cast<std::int32_t>(file), artboard, animation);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rive_player_destroy(double player)
{
    auto&& __result = rive_player_destroy(static_cast<std::int32_t>(player));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rive_player_exists(double player)
{
    auto&& __result = rive_player_exists(static_cast<std::int32_t>(player));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rive_player_advance(double player, double seconds)
{
    auto&& __result = rive_player_advance(static_cast<std::int32_t>(player), static_cast<double>(seconds));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____rive_player_picture(double player)
{
    auto&& __result = __rive_player_picture(static_cast<std::int32_t>(player));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rive_player_get_width(double player)
{
    auto&& __result = rive_player_get_width(static_cast<std::int32_t>(player));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rive_player_get_height(double player)
{
    auto&& __result = rive_player_get_height(static_cast<std::int32_t>(player));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rive_player_set_size(double player, double width, double height)
{
    auto&& __result = rive_player_set_size(static_cast<std::int32_t>(player), static_cast<double>(width), static_cast<double>(height));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rive_player_reset_size(double player)
{
    auto&& __result = rive_player_reset_size(static_cast<std::int32_t>(player));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____rive_player_input_set(double player, char* name, char* path, double value)
{
    auto&& __result = __rive_player_input_set(static_cast<std::int32_t>(player), name, path, static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____rive_player_input_get(double player, char* name, char* path)
{
    auto&& __result = __rive_player_input_get(static_cast<std::int32_t>(player), name, path);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____rive_player_input_type(double player, char* name, char* path)
{
    auto&& __result = __rive_player_input_type(static_cast<std::int32_t>(player), name, path);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rive_player_pointer(double player, double pointer, double x, double y, double id)
{
    auto&& __result = rive_player_pointer(static_cast<std::int32_t>(player), static_cast<std::int32_t>(pointer), static_cast<double>(x), static_cast<double>(y), static_cast<std::int32_t>(id));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rive_player_hit_test(double player, double x, double y)
{
    auto&& __result = rive_player_hit_test(static_cast<std::int32_t>(player), static_cast<double>(x), static_cast<double>(y));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____rive_player_text_set(double player, char* name, char* path, char* text)
{
    auto&& __result = __rive_player_text_set(static_cast<std::int32_t>(player), name, path, text);
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE____rive_player_text_get(double player, char* name, char* path)
{
    static std::string __result;
    __result = __rive_player_text_get(static_cast<std::int32_t>(player), name, path);
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__rive_player_node_set(double player, char* name, double what, double value)
{
    auto&& __result = rive_player_node_set(static_cast<std::int32_t>(player), name, static_cast<std::int32_t>(what), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rive_player_node_get(double player, char* name, double what)
{
    auto&& __result = rive_player_node_get(static_cast<std::int32_t>(player), name, static_cast<std::int32_t>(what));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rive_player_apply_animation(double player, char* animation, double time, double mix)
{
    auto&& __result = rive_player_apply_animation(static_cast<std::int32_t>(player), animation, static_cast<double>(time), static_cast<double>(mix));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rive_player_get_time(double player)
{
    auto&& __result = rive_player_get_time(static_cast<std::int32_t>(player));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rive_player_set_time(double player, double time)
{
    auto&& __result = rive_player_set_time(static_cast<std::int32_t>(player), static_cast<double>(time));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rive_player_bind(double player, char* view_model, char* instance)
{
    auto&& __result = rive_player_bind(static_cast<std::int32_t>(player), view_model, instance);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__rive_player_data_type(double player, char* path)
{
    auto&& __result = rive_player_data_type(static_cast<std::int32_t>(player), path);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____rive_player_data_set_number(double player, char* path, double value)
{
    auto&& __result = __rive_player_data_set_number(static_cast<std::int32_t>(player), path, static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____rive_player_data_set_text(double player, char* path, char* value)
{
    auto&& __result = __rive_player_data_set_text(static_cast<std::int32_t>(player), path, value);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____rive_player_data_get_number(double player, char* path)
{
    auto&& __result = __rive_player_data_get_number(static_cast<std::int32_t>(player), path);
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE____rive_player_data_get_text(double player, char* path)
{
    static std::string __result;
    __result = __rive_player_data_get_text(static_cast<std::int32_t>(player), path);
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE____rive_player_data_set_image(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: player, type: Int32
    std::int32_t player = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: path, type: String
    std::string_view path = gm::wire::codec::readValue<std::string_view>(__br);

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = __rive_player_data_set_image(player, path, data, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____rive_player_data_watch(double player, char* path)
{
    auto&& __result = __rive_player_data_watch(static_cast<std::int32_t>(player), path);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____rive_draw_begin(double width, double height, double color, double alpha)
{
    auto&& __result = __rive_draw_begin(static_cast<std::int32_t>(width), static_cast<std::int32_t>(height), static_cast<std::int32_t>(color), static_cast<double>(alpha));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____rive_draw_player(double player, double xx, double xy, double yx, double yy, double tx, double ty, double clip_x, double clip_y, double clip_width, double clip_height)
{
    auto&& __result = __rive_draw_player(static_cast<std::int32_t>(player), static_cast<double>(xx), static_cast<double>(xy), static_cast<double>(yx), static_cast<double>(yy), static_cast<double>(tx), static_cast<double>(ty), static_cast<double>(clip_x), static_cast<double>(clip_y), static_cast<double>(clip_width), static_cast<double>(clip_height));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____rive_draw_end()
{
    auto&& __result = __rive_draw_end();
    return static_cast<double>(__result);
}

