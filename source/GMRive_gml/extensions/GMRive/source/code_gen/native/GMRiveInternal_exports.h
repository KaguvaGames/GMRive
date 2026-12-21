// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMRive_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMRive_queue_buffer(char* __arg_buffer, double __arg_buffer_length);

GMEXPORT double __EXT_NATIVE____rive_set_listener(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____rive_set_graphics(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____rive_init(char* folder);
GMEXPORT double __EXT_NATIVE__rive_shutdown();
GMEXPORT double __EXT_NATIVE__rive_is_ready();
GMEXPORT char* __EXT_NATIVE__rive_get_version();
GMEXPORT char* __EXT_NATIVE__rive_get_runtime_version();
GMEXPORT char* __EXT_NATIVE__rive_get_renderer();
GMEXPORT char* __EXT_NATIVE__rive_last_error();
GMEXPORT double __EXT_NATIVE____rive_file_open(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__rive_file_destroy(double file);
GMEXPORT double __EXT_NATIVE__rive_file_get_state(double file);
GMEXPORT char* __EXT_NATIVE____rive_file_describe(double file);
GMEXPORT double __EXT_NATIVE____rive_file_set_asset(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__rive_player_create(double file, char* artboard, char* state_machine);
GMEXPORT double __EXT_NATIVE__rive_player_create_animation(double file, char* artboard, char* animation);
GMEXPORT double __EXT_NATIVE__rive_player_destroy(double player);
GMEXPORT double __EXT_NATIVE__rive_player_exists(double player);
GMEXPORT double __EXT_NATIVE__rive_player_advance(double player, double seconds);
GMEXPORT double __EXT_NATIVE____rive_player_picture(double player);
GMEXPORT double __EXT_NATIVE__rive_player_get_width(double player);
GMEXPORT double __EXT_NATIVE__rive_player_get_height(double player);
GMEXPORT double __EXT_NATIVE__rive_player_set_size(double player, double width, double height);
GMEXPORT double __EXT_NATIVE__rive_player_reset_size(double player);
GMEXPORT double __EXT_NATIVE____rive_player_input_set(double player, char* name, char* path, double value);
GMEXPORT double __EXT_NATIVE____rive_player_input_get(double player, char* name, char* path);
GMEXPORT double __EXT_NATIVE____rive_player_input_type(double player, char* name, char* path);
GMEXPORT double __EXT_NATIVE__rive_player_pointer(double player, double pointer, double x, double y, double id);
GMEXPORT double __EXT_NATIVE__rive_player_hit_test(double player, double x, double y);
GMEXPORT double __EXT_NATIVE____rive_player_text_set(double player, char* name, char* path, char* text);
GMEXPORT char* __EXT_NATIVE____rive_player_text_get(double player, char* name, char* path);
GMEXPORT double __EXT_NATIVE__rive_player_node_set(double player, char* name, double what, double value);
GMEXPORT double __EXT_NATIVE__rive_player_node_get(double player, char* name, double what);
GMEXPORT double __EXT_NATIVE__rive_player_apply_animation(double player, char* animation, double time, double mix);
GMEXPORT double __EXT_NATIVE__rive_player_get_time(double player);
GMEXPORT double __EXT_NATIVE__rive_player_set_time(double player, double time);
GMEXPORT double __EXT_NATIVE__rive_player_bind(double player, char* view_model, char* instance);
GMEXPORT double __EXT_NATIVE__rive_player_data_type(double player, char* path);
GMEXPORT double __EXT_NATIVE____rive_player_data_set_number(double player, char* path, double value);
GMEXPORT double __EXT_NATIVE____rive_player_data_set_text(double player, char* path, char* value);
GMEXPORT double __EXT_NATIVE____rive_player_data_get_number(double player, char* path);
GMEXPORT char* __EXT_NATIVE____rive_player_data_get_text(double player, char* path);
GMEXPORT double __EXT_NATIVE____rive_player_data_set_image(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____rive_player_data_watch(double player, char* path);
GMEXPORT double __EXT_NATIVE____rive_draw_begin(double width, double height, double color, double alpha);
GMEXPORT double __EXT_NATIVE____rive_draw_player(double player, double xx, double xy, double yx, double yy, double tx, double ty, double clip_x, double clip_y, double clip_width, double clip_height);
GMEXPORT double __EXT_NATIVE____rive_draw_end();

