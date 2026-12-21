// Android: an EGL context of OpenGL ES 3 that shares with GameMaker's, which can be of OpenGL ES 2
#if defined(__ANDROID__)
#include "rv_context.h"

#include <EGL/egl.h>
#include <EGL/eglext.h>

namespace rv
{
namespace
{
struct Egl final : GlContext
{
    EGLDisplay dpy = EGL_NO_DISPLAY;
    EGLContext ctx = EGL_NO_CONTEXT, theirs = EGL_NO_CONTEXT, friend_of = EGL_NO_CONTEXT;
    EGLSurface draw = EGL_NO_SURFACE, read = EGL_NO_SURFACE, tiny = EGL_NO_SURFACE;

    ~Egl() override
    {
        if (tiny != EGL_NO_SURFACE) eglDestroySurface(dpy, tiny);
        if (ctx != EGL_NO_CONTEXT) eglDestroyContext(dpy, ctx);
    }
    bool attempt(EGLConfig config, EGLContext with)
    {
        for (int minor = 2; minor >= 0 && ctx == EGL_NO_CONTEXT; --minor)
        {
            const EGLint want[] = {EGL_CONTEXT_MAJOR_VERSION, 3, EGL_CONTEXT_MINOR_VERSION, minor, EGL_NONE};
            ctx = eglCreateContext(dpy, config, with, want);
        }
        if (ctx == EGL_NO_CONTEXT) return false;
        const EGLint size[] = {EGL_WIDTH, 1, EGL_HEIGHT, 1, EGL_NONE};
        tiny = eglCreatePbufferSurface(dpy, config, size);
        // some phones have no such surfaces, but can do without one
        const bool ok = eglMakeCurrent(dpy, tiny, tiny, ctx) == EGL_TRUE;
        eglMakeCurrent(dpy, draw, read, theirs);
        if (ok) { friend_of = with; return true; }
        if (tiny != EGL_NO_SURFACE) eglDestroySurface(dpy, tiny);
        eglDestroyContext(dpy, ctx);
        tiny = EGL_NO_SURFACE;
        ctx = EGL_NO_CONTEXT;
        return false;
    }
    bool make(std::string& error) override
    {
        dpy = eglGetCurrentDisplay();
        remember();
        if (dpy == EGL_NO_DISPLAY || theirs == EGL_NO_CONTEXT) { error = "GameMaker has no OpenGL context here"; return false; }
        EGLConfig same = nullptr, other = nullptr;
        EGLint id = 0, n = 0;
        eglQueryContext(dpy, theirs, EGL_CONFIG_ID, &id);
        const EGLint by_id[] = {EGL_CONFIG_ID, id, EGL_NONE};
        if (!id || !eglChooseConfig(dpy, by_id, &same, 1, &n) || n < 1) same = nullptr;
        const EGLint wish[] = {EGL_RENDERABLE_TYPE, EGL_OPENGL_ES3_BIT_KHR, EGL_SURFACE_TYPE, EGL_PBUFFER_BIT, EGL_RED_SIZE, 8, EGL_GREEN_SIZE, 8, EGL_BLUE_SIZE, 8, EGL_ALPHA_SIZE, 8, EGL_NONE};
        if (!eglChooseConfig(dpy, wish, &other, 1, &n) || n < 1) other = nullptr;
        if ((same && attempt(same, theirs)) || (other && attempt(other, theirs)) || (other && attempt(other, EGL_NO_CONTEXT))) return true;
        error = "Rive's renderer needs OpenGL ES 3";
        return false;
    }
    void remember()
    {
        theirs = eglGetCurrentContext();
        draw = eglGetCurrentSurface(EGL_DRAW);
        read = eglGetCurrentSurface(EGL_READ);
    }
    bool enter() override
    {
        remember();
        return eglMakeCurrent(dpy, tiny, tiny, ctx) == EGL_TRUE;
    }
    void leave() override { eglMakeCurrent(dpy, draw, read, theirs); }
    // GameMaker can make a new context when the player comes back to the game
    bool shares() override { return friend_of != EGL_NO_CONTEXT && friend_of == theirs; }
    void* function(const char* name) override { return reinterpret_cast<void*>(eglGetProcAddress(name)); }
};
}  // namespace
std::unique_ptr<GlContext> make_gl_context() { return std::make_unique<Egl>(); }
}  // namespace rv
#endif
