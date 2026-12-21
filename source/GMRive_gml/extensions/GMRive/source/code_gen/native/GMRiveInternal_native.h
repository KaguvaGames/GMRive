// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class RiveError : std::int32_t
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
    };

    enum class RiveFit : std::int32_t
    {
        Fill = 0,
        Contain = 1,
        Cover = 2,
        FitWidth = 3,
        FitHeight = 4,
        None = 5,
        ScaleDown = 6,
        Layout = 7
    };

    enum class RiveInput : std::int32_t
    {
        None = 0,
        Number = 1,
        Bool = 2,
        Trigger = 3
    };

    enum class RiveData : std::int32_t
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
    };

    enum class RiveFileState : std::int32_t
    {
        None = 0,
        Loading = 1,
        Ready = 2,
        Failed = 3
    };

    enum class RiveNode : std::int32_t
    {
        X = 0,
        Y = 1,
        Rotation = 2,
        ScaleX = 3,
        ScaleY = 4,
        WorldX = 5,
        WorldY = 6
    };

    enum class RivePointer : std::int32_t
    {
        Move = 0,
        Down = 1,
        Up = 2,
        Exit = 3
    };

}


namespace gm_structs
{

}

namespace gm::wire::codec
{
}

namespace gm::wire::details
{
}

std::int32_t __rive_set_listener(const gm::wire::GMFunction& callback);
std::int32_t __rive_set_graphics(std::int64_t device, std::int64_t context);
std::int32_t __rive_init(std::string_view folder);
std::int32_t rive_shutdown();
bool rive_is_ready();
std::string rive_get_version();
std::string rive_get_runtime_version();
std::string rive_get_renderer();
std::string rive_last_error();
std::int32_t __rive_file_open(gm::wire::GMBuffer data, std::int32_t offset, std::int32_t size);
std::int32_t rive_file_destroy(std::int32_t file);
std::int32_t rive_file_get_state(std::int32_t file);
std::string __rive_file_describe(std::int32_t file);
std::int32_t __rive_file_set_asset(std::int32_t file, std::string_view name, gm::wire::GMBuffer data, std::int32_t offset, std::int32_t size);
std::int32_t rive_player_create(std::int32_t file, std::string_view artboard, std::string_view state_machine);
std::int32_t rive_player_create_animation(std::int32_t file, std::string_view artboard, std::string_view animation);
std::int32_t rive_player_destroy(std::int32_t player);
bool rive_player_exists(std::int32_t player);
bool rive_player_advance(std::int32_t player, double seconds);
double __rive_player_picture(std::int32_t player);
double rive_player_get_width(std::int32_t player);
double rive_player_get_height(std::int32_t player);
std::int32_t rive_player_set_size(std::int32_t player, double width, double height);
std::int32_t rive_player_reset_size(std::int32_t player);
std::int32_t __rive_player_input_set(std::int32_t player, std::string_view name, std::string_view path, double value);
double __rive_player_input_get(std::int32_t player, std::string_view name, std::string_view path);
std::int32_t __rive_player_input_type(std::int32_t player, std::string_view name, std::string_view path);
std::int32_t rive_player_pointer(std::int32_t player, std::int32_t pointer, double x, double y, std::int32_t id);
bool rive_player_hit_test(std::int32_t player, double x, double y);
std::int32_t __rive_player_text_set(std::int32_t player, std::string_view name, std::string_view path, std::string_view text);
std::string __rive_player_text_get(std::int32_t player, std::string_view name, std::string_view path);
std::int32_t rive_player_node_set(std::int32_t player, std::string_view name, std::int32_t what, double value);
double rive_player_node_get(std::int32_t player, std::string_view name, std::int32_t what);
std::int32_t rive_player_apply_animation(std::int32_t player, std::string_view animation, double time, double mix);
double rive_player_get_time(std::int32_t player);
std::int32_t rive_player_set_time(std::int32_t player, double time);
std::int32_t rive_player_bind(std::int32_t player, std::string_view view_model, std::string_view instance);
std::int32_t rive_player_data_type(std::int32_t player, std::string_view path);
std::int32_t __rive_player_data_set_number(std::int32_t player, std::string_view path, double value);
std::int32_t __rive_player_data_set_text(std::int32_t player, std::string_view path, std::string_view value);
double __rive_player_data_get_number(std::int32_t player, std::string_view path);
std::string __rive_player_data_get_text(std::int32_t player, std::string_view path);
std::int32_t __rive_player_data_set_image(std::int32_t player, std::string_view path, gm::wire::GMBuffer data, std::int32_t offset, std::int32_t size);
std::int32_t __rive_player_data_watch(std::int32_t player, std::string_view path);
std::int32_t __rive_draw_begin(std::int32_t width, std::int32_t height, std::int32_t color, double alpha);
std::int32_t __rive_draw_player(std::int32_t player, double xx, double xy, double yx, double yy, double tx, double ty, double clip_x, double clip_y, double clip_width, double clip_height);
std::int32_t __rive_draw_end();
