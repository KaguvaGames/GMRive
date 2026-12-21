package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMRiveBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMRive");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMRive_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__GMRive_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____rive_set_listener(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____rive_set_graphics(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____rive_init(String folder);
    public static native double __EXT_JNI__rive_shutdown();
    public static native double __EXT_JNI__rive_is_ready();
    public static native String __EXT_JNI__rive_get_version();
    public static native String __EXT_JNI__rive_get_runtime_version();
    public static native String __EXT_JNI__rive_get_renderer();
    public static native String __EXT_JNI__rive_last_error();
    public static native double __EXT_JNI____rive_file_open(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__rive_file_destroy(double file);
    public static native double __EXT_JNI__rive_file_get_state(double file);
    public static native String __EXT_JNI____rive_file_describe(double file);
    public static native double __EXT_JNI____rive_file_set_asset(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__rive_player_create(double file, String artboard, String state_machine);
    public static native double __EXT_JNI__rive_player_create_animation(double file, String artboard, String animation);
    public static native double __EXT_JNI__rive_player_destroy(double player);
    public static native double __EXT_JNI__rive_player_exists(double player);
    public static native double __EXT_JNI__rive_player_advance(double player, double seconds);
    public static native double __EXT_JNI____rive_player_picture(double player);
    public static native double __EXT_JNI__rive_player_get_width(double player);
    public static native double __EXT_JNI__rive_player_get_height(double player);
    public static native double __EXT_JNI__rive_player_set_size(double player, double width, double height);
    public static native double __EXT_JNI__rive_player_reset_size(double player);
    public static native double __EXT_JNI____rive_player_input_set(double player, String name, String path, double value);
    public static native double __EXT_JNI____rive_player_input_get(double player, String name, String path);
    public static native double __EXT_JNI____rive_player_input_type(double player, String name, String path);
    public static native double __EXT_JNI__rive_player_pointer(double player, double pointer, double x, double y, double id);
    public static native double __EXT_JNI__rive_player_hit_test(double player, double x, double y);
    public static native double __EXT_JNI____rive_player_text_set(double player, String name, String path, String text);
    public static native String __EXT_JNI____rive_player_text_get(double player, String name, String path);
    public static native double __EXT_JNI__rive_player_node_set(double player, String name, double what, double value);
    public static native double __EXT_JNI__rive_player_node_get(double player, String name, double what);
    public static native double __EXT_JNI__rive_player_apply_animation(double player, String animation, double time, double mix);
    public static native double __EXT_JNI__rive_player_get_time(double player);
    public static native double __EXT_JNI__rive_player_set_time(double player, double time);
    public static native double __EXT_JNI__rive_player_bind(double player, String view_model, String instance);
    public static native double __EXT_JNI__rive_player_data_type(double player, String path);
    public static native double __EXT_JNI____rive_player_data_set_number(double player, String path, double value);
    public static native double __EXT_JNI____rive_player_data_set_text(double player, String path, String value);
    public static native double __EXT_JNI____rive_player_data_get_number(double player, String path);
    public static native String __EXT_JNI____rive_player_data_get_text(double player, String path);
    public static native double __EXT_JNI____rive_player_data_set_image(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____rive_player_data_watch(double player, String path);
    public static native double __EXT_JNI____rive_draw_begin(double width, double height, double color, double alpha);
    public static native double __EXT_JNI____rive_draw_player(double player, double xx, double xy, double yx, double yy, double tx, double ty, double clip_x, double clip_y, double clip_width, double clip_height);
    public static native double __EXT_JNI____rive_draw_end();
}