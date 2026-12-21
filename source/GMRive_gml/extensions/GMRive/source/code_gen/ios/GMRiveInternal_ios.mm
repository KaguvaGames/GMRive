// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMRiveInternal_ios.h"
#import "native/GMRiveInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMRiveInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMRiveInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (double)__EXT_NATIVE____rive_set_listener:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____rive_set_listener(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____rive_set_graphics:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____rive_set_graphics(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____rive_init:(char*)folder
{
    return __EXT_NATIVE____rive_init(folder);
}
- (double)__EXT_NATIVE__rive_shutdown
{
    return __EXT_NATIVE__rive_shutdown();
}
- (double)__EXT_NATIVE__rive_is_ready
{
    return __EXT_NATIVE__rive_is_ready();
}
- (char*)__EXT_NATIVE__rive_get_version
{
    return __EXT_NATIVE__rive_get_version();
}
- (char*)__EXT_NATIVE__rive_get_runtime_version
{
    return __EXT_NATIVE__rive_get_runtime_version();
}
- (char*)__EXT_NATIVE__rive_get_renderer
{
    return __EXT_NATIVE__rive_get_renderer();
}
- (char*)__EXT_NATIVE__rive_last_error
{
    return __EXT_NATIVE__rive_last_error();
}
- (double)__EXT_NATIVE____rive_file_open:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____rive_file_open(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__rive_file_destroy:(double)file
{
    return __EXT_NATIVE__rive_file_destroy(file);
}
- (double)__EXT_NATIVE__rive_file_get_state:(double)file
{
    return __EXT_NATIVE__rive_file_get_state(file);
}
- (char*)__EXT_NATIVE____rive_file_describe:(double)file
{
    return __EXT_NATIVE____rive_file_describe(file);
}
- (double)__EXT_NATIVE____rive_file_set_asset:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____rive_file_set_asset(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__rive_player_create:(double)file arg1:(char*)artboard arg2:(char*)state_machine
{
    return __EXT_NATIVE__rive_player_create(file, artboard, state_machine);
}
- (double)__EXT_NATIVE__rive_player_create_animation:(double)file arg1:(char*)artboard arg2:(char*)animation
{
    return __EXT_NATIVE__rive_player_create_animation(file, artboard, animation);
}
- (double)__EXT_NATIVE__rive_player_destroy:(double)player
{
    return __EXT_NATIVE__rive_player_destroy(player);
}
- (double)__EXT_NATIVE__rive_player_exists:(double)player
{
    return __EXT_NATIVE__rive_player_exists(player);
}
- (double)__EXT_NATIVE__rive_player_advance:(double)player arg1:(double)seconds
{
    return __EXT_NATIVE__rive_player_advance(player, seconds);
}
- (double)__EXT_NATIVE____rive_player_picture:(double)player
{
    return __EXT_NATIVE____rive_player_picture(player);
}
- (double)__EXT_NATIVE__rive_player_get_width:(double)player
{
    return __EXT_NATIVE__rive_player_get_width(player);
}
- (double)__EXT_NATIVE__rive_player_get_height:(double)player
{
    return __EXT_NATIVE__rive_player_get_height(player);
}
- (double)__EXT_NATIVE__rive_player_set_size:(double)player arg1:(double)width arg2:(double)height
{
    return __EXT_NATIVE__rive_player_set_size(player, width, height);
}
- (double)__EXT_NATIVE__rive_player_reset_size:(double)player
{
    return __EXT_NATIVE__rive_player_reset_size(player);
}
- (double)__EXT_NATIVE____rive_player_input_set:(double)player arg1:(char*)name arg2:(char*)path arg3:(double)value
{
    return __EXT_NATIVE____rive_player_input_set(player, name, path, value);
}
- (double)__EXT_NATIVE____rive_player_input_get:(double)player arg1:(char*)name arg2:(char*)path
{
    return __EXT_NATIVE____rive_player_input_get(player, name, path);
}
- (double)__EXT_NATIVE____rive_player_input_type:(double)player arg1:(char*)name arg2:(char*)path
{
    return __EXT_NATIVE____rive_player_input_type(player, name, path);
}
- (double)__EXT_NATIVE__rive_player_pointer:(double)player arg1:(double)pointer arg2:(double)x arg3:(double)y arg4:(double)id
{
    return __EXT_NATIVE__rive_player_pointer(player, pointer, x, y, id);
}
- (double)__EXT_NATIVE__rive_player_hit_test:(double)player arg1:(double)x arg2:(double)y
{
    return __EXT_NATIVE__rive_player_hit_test(player, x, y);
}
- (double)__EXT_NATIVE____rive_player_text_set:(double)player arg1:(char*)name arg2:(char*)path arg3:(char*)text
{
    return __EXT_NATIVE____rive_player_text_set(player, name, path, text);
}
- (char*)__EXT_NATIVE____rive_player_text_get:(double)player arg1:(char*)name arg2:(char*)path
{
    return __EXT_NATIVE____rive_player_text_get(player, name, path);
}
- (double)__EXT_NATIVE__rive_player_node_set:(double)player arg1:(char*)name arg2:(double)what arg3:(double)value
{
    return __EXT_NATIVE__rive_player_node_set(player, name, what, value);
}
- (double)__EXT_NATIVE__rive_player_node_get:(double)player arg1:(char*)name arg2:(double)what
{
    return __EXT_NATIVE__rive_player_node_get(player, name, what);
}
- (double)__EXT_NATIVE__rive_player_apply_animation:(double)player arg1:(char*)animation arg2:(double)time arg3:(double)mix
{
    return __EXT_NATIVE__rive_player_apply_animation(player, animation, time, mix);
}
- (double)__EXT_NATIVE__rive_player_get_time:(double)player
{
    return __EXT_NATIVE__rive_player_get_time(player);
}
- (double)__EXT_NATIVE__rive_player_set_time:(double)player arg1:(double)time
{
    return __EXT_NATIVE__rive_player_set_time(player, time);
}
- (double)__EXT_NATIVE__rive_player_bind:(double)player arg1:(char*)view_model arg2:(char*)instance
{
    return __EXT_NATIVE__rive_player_bind(player, view_model, instance);
}
- (double)__EXT_NATIVE__rive_player_data_type:(double)player arg1:(char*)path
{
    return __EXT_NATIVE__rive_player_data_type(player, path);
}
- (double)__EXT_NATIVE____rive_player_data_set_number:(double)player arg1:(char*)path arg2:(double)value
{
    return __EXT_NATIVE____rive_player_data_set_number(player, path, value);
}
- (double)__EXT_NATIVE____rive_player_data_set_text:(double)player arg1:(char*)path arg2:(char*)value
{
    return __EXT_NATIVE____rive_player_data_set_text(player, path, value);
}
- (double)__EXT_NATIVE____rive_player_data_get_number:(double)player arg1:(char*)path
{
    return __EXT_NATIVE____rive_player_data_get_number(player, path);
}
- (char*)__EXT_NATIVE____rive_player_data_get_text:(double)player arg1:(char*)path
{
    return __EXT_NATIVE____rive_player_data_get_text(player, path);
}
- (double)__EXT_NATIVE____rive_player_data_set_image:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____rive_player_data_set_image(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____rive_player_data_watch:(double)player arg1:(char*)path
{
    return __EXT_NATIVE____rive_player_data_watch(player, path);
}
- (double)__EXT_NATIVE____rive_draw_begin:(double)width arg1:(double)height arg2:(double)color arg3:(double)alpha
{
    return __EXT_NATIVE____rive_draw_begin(width, height, color, alpha);
}
- (double)__EXT_NATIVE____rive_draw_player:(double)player arg1:(double)xx arg2:(double)xy arg3:(double)yx arg4:(double)yy arg5:(double)tx arg6:(double)ty arg7:(double)clip_x arg8:(double)clip_y arg9:(double)clip_width arg10:(double)clip_height
{
    return __EXT_NATIVE____rive_draw_player(player, xx, xy, yx, yy, tx, ty, clip_x, clip_y, clip_width, clip_height);
}
- (double)__EXT_NATIVE____rive_draw_end
{
    return __EXT_NATIVE____rive_draw_end();
}
- (double)__EXT_NATIVE__GMRive_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMRive_invocation_handler(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMRive_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMRive_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

