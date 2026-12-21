// The functions of spec.gmidl on top of src/core
#include "GMRiveInternal_native.h"

#include "../core/rv_core.h"
#include "../draw/rv_draw.h"

#include <cmath>
#include <cstdint>

using gm::wire::GMBuffer;
using gm::wire::GMFunction;

namespace
{
GMFunction g_listener;
// size -1: up to the end
const std::uint8_t* bytes(const GMBuffer& b, std::int32_t offset, std::int32_t& size)
{
    const auto have = static_cast<std::int64_t>(b.length());
    if (size < 0) size = static_cast<std::int32_t>(have - offset);
    if (b.data() && offset >= 0 && size > 0 && static_cast<std::int64_t>(offset) + size <= have) return reinterpret_cast<const std::uint8_t*>(b.data()) + offset;
    (void)rv::fail(rv::InvalidArgument, std::to_string(size) + " bytes at " + std::to_string(offset) + " don't fit in a buffer of " + std::to_string(have));
    return nullptr;
}
float f(double v) { return static_cast<float>(v); }
}  // namespace

std::int32_t __rive_set_listener(const GMFunction& callback)
{
    g_listener = callback;
    rv::listen([](rv::Told what, int handle, const std::string& name, const std::string& json) {
        if (g_listener) g_listener.call(static_cast<std::int32_t>(what), static_cast<std::int32_t>(handle), std::string_view(name), std::string_view(json));
    });
    return 0;
}
std::int32_t __rive_set_graphics(std::int64_t device, std::int64_t context)
{
    if (rv::set_graphics(reinterpret_cast<void*>(static_cast<std::intptr_t>(device)), reinterpret_cast<void*>(static_cast<std::intptr_t>(context)))) rv::graphics_changed();
    return 0;
}
std::int32_t __rive_init(std::string_view) { return rv::init(); }
std::int32_t rive_shutdown()
{
    rv::shutdown();
    return 0;
}
bool rive_is_ready() { return rv::ready(); }
std::string rive_get_version() { return "1.0.0"; }
std::string rive_get_runtime_version() { return GMRIVE_RUNTIME; }
std::string rive_get_renderer() { return rv::renderer(); }
std::string rive_last_error() { return rv::last_error(); }

std::int32_t __rive_file_open(GMBuffer data, std::int32_t offset, std::int32_t size)
{
    const std::uint8_t* b = bytes(data, offset, size);
    return b ? rv::file_open(b, static_cast<std::size_t>(size)) : 0;
}
std::int32_t rive_file_destroy(std::int32_t file) { return rv::file_destroy(file); }
std::int32_t rive_file_get_state(std::int32_t file) { return rv::file_state(file); }
std::string __rive_file_describe(std::int32_t file) { return rv::file_describe(file); }
std::int32_t __rive_file_set_asset(std::int32_t file, std::string_view name, GMBuffer data, std::int32_t offset, std::int32_t size)
{
    const std::uint8_t* b = bytes(data, offset, size);
    return b ? rv::file_set_asset(file, name, b, static_cast<std::size_t>(size)) : static_cast<std::int32_t>(rv::InvalidArgument);
}

std::int32_t rive_player_create(std::int32_t file, std::string_view artboard, std::string_view state_machine) { return rv::player_create(file, artboard, state_machine, false); }
std::int32_t rive_player_create_animation(std::int32_t file, std::string_view artboard, std::string_view animation) { return rv::player_create(file, artboard, animation, true); }
std::int32_t rive_player_destroy(std::int32_t player) { return rv::player_destroy(player); }
bool rive_player_exists(std::int32_t player) { return rv::player_exists(player); }
bool rive_player_advance(std::int32_t player, double seconds) { return rv::player_advance(player, seconds); }
double __rive_player_picture(std::int32_t player) { return rv::player_picture(player); }
double rive_player_get_width(std::int32_t player) { return rv::player_size(player, false); }
double rive_player_get_height(std::int32_t player) { return rv::player_size(player, true); }
std::int32_t rive_player_set_size(std::int32_t player, double width, double height) { return rv::player_resize(player, width < 0 ? 0 : width, height); }
std::int32_t rive_player_reset_size(std::int32_t player) { return rv::player_resize(player, -1, -1); }

std::int32_t __rive_player_input_set(std::int32_t player, std::string_view name, std::string_view path, double value) { return rv::input_set(player, name, path, value); }
double __rive_player_input_get(std::int32_t player, std::string_view name, std::string_view path) { return rv::input_get(player, name, path); }
std::int32_t __rive_player_input_type(std::int32_t player, std::string_view name, std::string_view path) { return rv::input_type(player, name, path); }
std::int32_t rive_player_pointer(std::int32_t player, std::int32_t pointer, double x, double y, std::int32_t id) { return rv::pointer(player, pointer, x, y, id); }
bool rive_player_hit_test(std::int32_t player, double x, double y) { return rv::hit_test(player, x, y); }
std::int32_t __rive_player_text_set(std::int32_t player, std::string_view name, std::string_view path, std::string_view text) { return rv::text_set(player, name, path, text); }
std::string __rive_player_text_get(std::int32_t player, std::string_view name, std::string_view path) { return rv::text_get(player, name, path); }
std::int32_t rive_player_node_set(std::int32_t player, std::string_view name, std::int32_t what, double value) { return rv::node_set(player, name, what, value); }
double rive_player_node_get(std::int32_t player, std::string_view name, std::int32_t what) { return rv::node_get(player, name, what); }
std::int32_t rive_player_apply_animation(std::int32_t player, std::string_view animation, double time, double mix) { return rv::apply_animation(player, animation, time, mix); }
double rive_player_get_time(std::int32_t player) { return rv::get_time(player); }
std::int32_t rive_player_set_time(std::int32_t player, double time) { return rv::set_time(player, time); }

std::int32_t rive_player_bind(std::int32_t player, std::string_view view_model, std::string_view instance) { return rv::bind(player, view_model, instance); }
std::int32_t rive_player_data_type(std::int32_t player, std::string_view path) { return rv::data_type(player, path); }
std::int32_t __rive_player_data_set_number(std::int32_t player, std::string_view path, double value) { return rv::data_set_number(player, path, value); }
std::int32_t __rive_player_data_set_text(std::int32_t player, std::string_view path, std::string_view value) { return rv::data_set_text(player, path, value); }
double __rive_player_data_get_number(std::int32_t player, std::string_view path) { return rv::data_get_number(player, path); }
std::string __rive_player_data_get_text(std::int32_t player, std::string_view path) { return rv::data_get_text(player, path); }
std::int32_t __rive_player_data_set_image(std::int32_t player, std::string_view path, GMBuffer data, std::int32_t offset, std::int32_t size)
{
    const std::uint8_t* b = bytes(data, offset, size);
    return b ? rv::data_set_image(player, path, b, static_cast<std::size_t>(size)) : static_cast<std::int32_t>(rv::InvalidArgument);
}
std::int32_t __rive_player_data_watch(std::int32_t player, std::string_view path) { return rv::data_watch(player, path); }

std::int32_t __rive_draw_begin(std::int32_t width, std::int32_t height, std::int32_t color, double alpha)
{
    const auto c = static_cast<std::uint32_t>(color);   // GameMaker's: blue, green, red
    const auto a = static_cast<std::uint32_t>(std::lround((alpha > 0 ? (alpha < 1 ? alpha : 1) : 0) * 255));
    return rv::draw_begin(width, height, a << 24 | (c & 0xFF) << 16 | (c & 0xFF00) | (c >> 16 & 0xFF));
}
std::int32_t __rive_draw_player(std::int32_t player, double xx, double xy, double yx, double yy, double tx, double ty, double clip_x, double clip_y, double clip_width, double clip_height)
{
    const float m[6] = {f(xx), f(xy), f(yx), f(yy), f(tx), f(ty)}, clip[4] = {f(clip_x), f(clip_y), f(clip_width), f(clip_height)};
    return rv::draw_player(player, m, clip);
}
std::int32_t __rive_draw_end() { return rv::draw_end(); }
