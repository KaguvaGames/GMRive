package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMRiveBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMRiveInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMRive_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__GMRive_invocation_handler(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__GMRive_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMRive_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____rive_set_listener(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____rive_set_listener(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____rive_set_graphics(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____rive_set_graphics(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____rive_init(String folder)
    {
        return __EXT_JNI____rive_init(folder);
    }
    public double __EXT_NATIVE__rive_shutdown()
    {
        return __EXT_JNI__rive_shutdown();
    }
    public double __EXT_NATIVE__rive_is_ready()
    {
        return __EXT_JNI__rive_is_ready();
    }
    public String __EXT_NATIVE__rive_get_version()
    {
        return __EXT_JNI__rive_get_version();
    }
    public String __EXT_NATIVE__rive_get_runtime_version()
    {
        return __EXT_JNI__rive_get_runtime_version();
    }
    public String __EXT_NATIVE__rive_get_renderer()
    {
        return __EXT_JNI__rive_get_renderer();
    }
    public String __EXT_NATIVE__rive_last_error()
    {
        return __EXT_JNI__rive_last_error();
    }
    public double __EXT_NATIVE____rive_file_open(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____rive_file_open(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__rive_file_destroy(double file)
    {
        return __EXT_JNI__rive_file_destroy(file);
    }
    public double __EXT_NATIVE__rive_file_get_state(double file)
    {
        return __EXT_JNI__rive_file_get_state(file);
    }
    public String __EXT_NATIVE____rive_file_describe(double file)
    {
        return __EXT_JNI____rive_file_describe(file);
    }
    public double __EXT_NATIVE____rive_file_set_asset(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____rive_file_set_asset(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__rive_player_create(double file, String artboard, String state_machine)
    {
        return __EXT_JNI__rive_player_create(file, artboard, state_machine);
    }
    public double __EXT_NATIVE__rive_player_create_animation(double file, String artboard, String animation)
    {
        return __EXT_JNI__rive_player_create_animation(file, artboard, animation);
    }
    public double __EXT_NATIVE__rive_player_destroy(double player)
    {
        return __EXT_JNI__rive_player_destroy(player);
    }
    public double __EXT_NATIVE__rive_player_exists(double player)
    {
        return __EXT_JNI__rive_player_exists(player);
    }
    public double __EXT_NATIVE__rive_player_advance(double player, double seconds)
    {
        return __EXT_JNI__rive_player_advance(player, seconds);
    }
    public double __EXT_NATIVE____rive_player_picture(double player)
    {
        return __EXT_JNI____rive_player_picture(player);
    }
    public double __EXT_NATIVE__rive_player_get_width(double player)
    {
        return __EXT_JNI__rive_player_get_width(player);
    }
    public double __EXT_NATIVE__rive_player_get_height(double player)
    {
        return __EXT_JNI__rive_player_get_height(player);
    }
    public double __EXT_NATIVE__rive_player_set_size(double player, double width, double height)
    {
        return __EXT_JNI__rive_player_set_size(player, width, height);
    }
    public double __EXT_NATIVE__rive_player_reset_size(double player)
    {
        return __EXT_JNI__rive_player_reset_size(player);
    }
    public double __EXT_NATIVE____rive_player_input_set(double player, String name, String path, double value)
    {
        return __EXT_JNI____rive_player_input_set(player, name, path, value);
    }
    public double __EXT_NATIVE____rive_player_input_get(double player, String name, String path)
    {
        return __EXT_JNI____rive_player_input_get(player, name, path);
    }
    public double __EXT_NATIVE____rive_player_input_type(double player, String name, String path)
    {
        return __EXT_JNI____rive_player_input_type(player, name, path);
    }
    public double __EXT_NATIVE__rive_player_pointer(double player, double pointer, double x, double y, double id)
    {
        return __EXT_JNI__rive_player_pointer(player, pointer, x, y, id);
    }
    public double __EXT_NATIVE__rive_player_hit_test(double player, double x, double y)
    {
        return __EXT_JNI__rive_player_hit_test(player, x, y);
    }
    public double __EXT_NATIVE____rive_player_text_set(double player, String name, String path, String text)
    {
        return __EXT_JNI____rive_player_text_set(player, name, path, text);
    }
    public String __EXT_NATIVE____rive_player_text_get(double player, String name, String path)
    {
        return __EXT_JNI____rive_player_text_get(player, name, path);
    }
    public double __EXT_NATIVE__rive_player_node_set(double player, String name, double what, double value)
    {
        return __EXT_JNI__rive_player_node_set(player, name, what, value);
    }
    public double __EXT_NATIVE__rive_player_node_get(double player, String name, double what)
    {
        return __EXT_JNI__rive_player_node_get(player, name, what);
    }
    public double __EXT_NATIVE__rive_player_apply_animation(double player, String animation, double time, double mix)
    {
        return __EXT_JNI__rive_player_apply_animation(player, animation, time, mix);
    }
    public double __EXT_NATIVE__rive_player_get_time(double player)
    {
        return __EXT_JNI__rive_player_get_time(player);
    }
    public double __EXT_NATIVE__rive_player_set_time(double player, double time)
    {
        return __EXT_JNI__rive_player_set_time(player, time);
    }
    public double __EXT_NATIVE__rive_player_bind(double player, String view_model, String instance)
    {
        return __EXT_JNI__rive_player_bind(player, view_model, instance);
    }
    public double __EXT_NATIVE__rive_player_data_type(double player, String path)
    {
        return __EXT_JNI__rive_player_data_type(player, path);
    }
    public double __EXT_NATIVE____rive_player_data_set_number(double player, String path, double value)
    {
        return __EXT_JNI____rive_player_data_set_number(player, path, value);
    }
    public double __EXT_NATIVE____rive_player_data_set_text(double player, String path, String value)
    {
        return __EXT_JNI____rive_player_data_set_text(player, path, value);
    }
    public double __EXT_NATIVE____rive_player_data_get_number(double player, String path)
    {
        return __EXT_JNI____rive_player_data_get_number(player, path);
    }
    public String __EXT_NATIVE____rive_player_data_get_text(double player, String path)
    {
        return __EXT_JNI____rive_player_data_get_text(player, path);
    }
    public double __EXT_NATIVE____rive_player_data_set_image(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____rive_player_data_set_image(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____rive_player_data_watch(double player, String path)
    {
        return __EXT_JNI____rive_player_data_watch(player, path);
    }
    public double __EXT_NATIVE____rive_draw_begin(double width, double height, double color, double alpha)
    {
        return __EXT_JNI____rive_draw_begin(width, height, color, alpha);
    }
    public double __EXT_NATIVE____rive_draw_player(double player, double xx, double xy, double yx, double yy, double tx, double ty, double clip_x, double clip_y, double clip_width, double clip_height)
    {
        return __EXT_JNI____rive_draw_player(player, xx, xy, yx, yy, tx, ty, clip_x, clip_y, clip_width, clip_height);
    }
    public double __EXT_NATIVE____rive_draw_end()
    {
        return __EXT_JNI____rive_draw_end();
    }
}