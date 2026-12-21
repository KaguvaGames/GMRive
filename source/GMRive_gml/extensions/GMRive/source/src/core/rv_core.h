// Files and players on top of Rive's runtime. No GameMaker types here.
#pragma once
#include <cstddef>
#include <cstdint>
#include <functional>
#include <string>
#include <string_view>

namespace rv
{
// Results: as RiveError in spec.gmidl
enum : int { Ok = 0, NotReady = -1, InvalidHandle = -2, NotFound = -3, WrongType = -4, InvalidData = -5, InvalidArgument = -6, NotSupported = -7, Graphics = -8 };
// What the game is told: a file is loaded, an event of a player, a watched value of a player
enum class Told : int { File = 0, Event = 1, Data = 2 };
using Listener = std::function<void(Told what, int handle, const std::string& name, const std::string& json)>;

void listen(Listener l);
int fail(int code, const std::string& why);   // remembers it for last_error()
const std::string& last_error();

int init();
void shutdown();
bool ready();
std::string renderer();
void graphics_changed();                      // the device is another one: everything on it is gone

int file_open(const std::uint8_t* data, std::size_t size);
int file_destroy(int file);
int file_state(int file);
std::string file_describe(int file);
int file_set_asset(int file, std::string_view name, const std::uint8_t* data, std::size_t size);

int player_create(int file, std::string_view artboard, std::string_view scene, bool animation);
int player_destroy(int player);
bool player_exists(int player);
bool player_advance(int player, double seconds);
double player_picture(int player);
double player_size(int player, bool height);
int player_resize(int player, double w, double h);   // w < 0: as in the file
int input_set(int player, std::string_view name, std::string_view path, double value);
double input_get(int player, std::string_view name, std::string_view path);
int input_type(int player, std::string_view name, std::string_view path);
int pointer(int player, int what, double x, double y, int id);
bool hit_test(int player, double x, double y);
int text_set(int player, std::string_view name, std::string_view path, std::string_view text);
std::string text_get(int player, std::string_view name, std::string_view path);
int node_set(int player, std::string_view name, int what, double value);
double node_get(int player, std::string_view name, int what);
int apply_animation(int player, std::string_view name, double time, double mix);
double get_time(int player);
int set_time(int player, double time);
int bind(int player, std::string_view view_model, std::string_view instance);
int data_type(int player, std::string_view path);
int data_set_number(int player, std::string_view path, double value);
int data_set_text(int player, std::string_view path, std::string_view value);
double data_get_number(int player, std::string_view path);
std::string data_get_text(int player, std::string_view path);
int data_set_image(int player, std::string_view path, const std::uint8_t* data, std::size_t size);
int data_watch(int player, std::string_view path);

int draw_begin(int w, int h, unsigned argb);
int draw_player(int player, const float m[6], const float clip[4]);
int draw_end();
}  // namespace rv
