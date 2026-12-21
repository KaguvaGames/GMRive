// ##### extgen :: Auto-generated file do not edit!! #####

#import <Foundation/Foundation.h>

@interface GMRiveInternal : NSObject
- (double)__EXT_NATIVE____rive_set_listener:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____rive_set_graphics:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____rive_init:(char*)folder;
- (double)__EXT_NATIVE__rive_shutdown;
- (double)__EXT_NATIVE__rive_is_ready;
- (char*)__EXT_NATIVE__rive_get_version;
- (char*)__EXT_NATIVE__rive_get_runtime_version;
- (char*)__EXT_NATIVE__rive_get_renderer;
- (char*)__EXT_NATIVE__rive_last_error;
- (double)__EXT_NATIVE____rive_file_open:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__rive_file_destroy:(double)file;
- (double)__EXT_NATIVE__rive_file_get_state:(double)file;
- (char*)__EXT_NATIVE____rive_file_describe:(double)file;
- (double)__EXT_NATIVE____rive_file_set_asset:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__rive_player_create:(double)file arg1:(char*)artboard arg2:(char*)state_machine;
- (double)__EXT_NATIVE__rive_player_create_animation:(double)file arg1:(char*)artboard arg2:(char*)animation;
- (double)__EXT_NATIVE__rive_player_destroy:(double)player;
- (double)__EXT_NATIVE__rive_player_exists:(double)player;
- (double)__EXT_NATIVE__rive_player_advance:(double)player arg1:(double)seconds;
- (double)__EXT_NATIVE____rive_player_picture:(double)player;
- (double)__EXT_NATIVE__rive_player_get_width:(double)player;
- (double)__EXT_NATIVE__rive_player_get_height:(double)player;
- (double)__EXT_NATIVE__rive_player_set_size:(double)player arg1:(double)width arg2:(double)height;
- (double)__EXT_NATIVE__rive_player_reset_size:(double)player;
- (double)__EXT_NATIVE____rive_player_input_set:(double)player arg1:(char*)name arg2:(char*)path arg3:(double)value;
- (double)__EXT_NATIVE____rive_player_input_get:(double)player arg1:(char*)name arg2:(char*)path;
- (double)__EXT_NATIVE____rive_player_input_type:(double)player arg1:(char*)name arg2:(char*)path;
- (double)__EXT_NATIVE__rive_player_pointer:(double)player arg1:(double)pointer arg2:(double)x arg3:(double)y arg4:(double)id;
- (double)__EXT_NATIVE__rive_player_hit_test:(double)player arg1:(double)x arg2:(double)y;
- (double)__EXT_NATIVE____rive_player_text_set:(double)player arg1:(char*)name arg2:(char*)path arg3:(char*)text;
- (char*)__EXT_NATIVE____rive_player_text_get:(double)player arg1:(char*)name arg2:(char*)path;
- (double)__EXT_NATIVE__rive_player_node_set:(double)player arg1:(char*)name arg2:(double)what arg3:(double)value;
- (double)__EXT_NATIVE__rive_player_node_get:(double)player arg1:(char*)name arg2:(double)what;
- (double)__EXT_NATIVE__rive_player_apply_animation:(double)player arg1:(char*)animation arg2:(double)time arg3:(double)mix;
- (double)__EXT_NATIVE__rive_player_get_time:(double)player;
- (double)__EXT_NATIVE__rive_player_set_time:(double)player arg1:(double)time;
- (double)__EXT_NATIVE__rive_player_bind:(double)player arg1:(char*)view_model arg2:(char*)instance;
- (double)__EXT_NATIVE__rive_player_data_type:(double)player arg1:(char*)path;
- (double)__EXT_NATIVE____rive_player_data_set_number:(double)player arg1:(char*)path arg2:(double)value;
- (double)__EXT_NATIVE____rive_player_data_set_text:(double)player arg1:(char*)path arg2:(char*)value;
- (double)__EXT_NATIVE____rive_player_data_get_number:(double)player arg1:(char*)path;
- (char*)__EXT_NATIVE____rive_player_data_get_text:(double)player arg1:(char*)path;
- (double)__EXT_NATIVE____rive_player_data_set_image:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____rive_player_data_watch:(double)player arg1:(char*)path;
- (double)__EXT_NATIVE____rive_draw_begin:(double)width arg1:(double)height arg2:(double)color arg3:(double)alpha;
- (double)__EXT_NATIVE____rive_draw_player:(double)player arg1:(double)xx arg2:(double)xy arg3:(double)yx arg4:(double)yy arg5:(double)tx arg6:(double)ty arg7:(double)clip_x arg8:(double)clip_y arg9:(double)clip_width arg10:(double)clip_height;
- (double)__EXT_NATIVE____rive_draw_end;
- (double)__EXT_NATIVE__GMRive_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__GMRive_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
@end

