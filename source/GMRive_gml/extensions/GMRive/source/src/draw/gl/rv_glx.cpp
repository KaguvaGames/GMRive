// Linux: a GLX context of OpenGL 4.2 or later that shares with GameMaker's, on a drawable of one pixel
#if !defined(__ANDROID__)
#include "rv_context.h"

#include <GL/glx.h>
#include <cstdlib>
#include <dlfcn.h>

namespace rv
{
namespace
{
using Make = GLXContext (*)(Display*, GLXFBConfig, GLXContext, Bool, const int*);
constexpr int kMajor = 0x2091, kMinor = 0x2092, kProfile = 0x9126, kCore = 1;
int quiet(Display*, XErrorEvent*) { return 0; }

struct Glx final : GlContext
{
    Display* dpy = nullptr;
    GLXContext ctx = nullptr, theirs = nullptr;
    GLXDrawable draw = 0, read = 0;
    GLXPbuffer tiny = 0;
    bool shared = true;

    ~Glx() override
    {
        if (!dpy) return;
        if (tiny) glXDestroyPbuffer(dpy, tiny);
        if (ctx) glXDestroyContext(dpy, ctx);
    }
    bool make(std::string& error) override
    {
        dpy = glXGetCurrentDisplay();
        theirs = glXGetCurrentContext();
        if (!dpy || !theirs) { error = "GameMaker has no OpenGL context here"; return false; }
        const auto create = reinterpret_cast<Make>(glXGetProcAddressARB(reinterpret_cast<const GLubyte*>("glXCreateContextAttribsARB")));
        VisualID visual = 0;
        XWindowAttributes a{};
        const auto was = XSetErrorHandler(quiet);   // what the driver does not have is an X error, which would end the game
        if (glXGetCurrentDrawable() && XGetWindowAttributes(dpy, glXGetCurrentDrawable(), &a) && a.visual) visual = XVisualIDFromVisual(a.visual);
        int n = 0;
        GLXFBConfig* all = glXGetFBConfigs(dpy, DefaultScreen(dpy), &n);
        GLXFBConfig best = nullptr;
        int best_score = -1;
        for (int i = 0; i < n; ++i)
        {
            int id = 0, kinds = 0, render = 0, samples = 0;
            glXGetFBConfigAttrib(dpy, all[i], GLX_VISUAL_ID, &id);
            glXGetFBConfigAttrib(dpy, all[i], GLX_DRAWABLE_TYPE, &kinds);
            glXGetFBConfigAttrib(dpy, all[i], GLX_RENDER_TYPE, &render);
            glXGetFBConfigAttrib(dpy, all[i], GLX_SAMPLES, &samples);
            if (!(kinds & GLX_PBUFFER_BIT) || !(render & GLX_RGBA_BIT)) continue;
            const int score = (visual && static_cast<VisualID>(id) == visual ? 2 : 0) + (samples == 0 ? 1 : 0);
            if (score > best_score) { best_score = score; best = all[i]; }
        }
        if (all) XFree(all);
        if (best && create)
        {
            const bool copy = std::getenv("GMRIVE_COPY") != nullptr;   // tests the way without sharing
            for (int turn = copy ? 1 : 0; turn < 2 && !ctx; ++turn)
            {
                shared = turn == 0;
                for (int minor = 6; minor >= 2 && !ctx; --minor)
                {
                    const int want[] = {kMajor, 4, kMinor, minor, kProfile, kCore, 0};
                    ctx = create(dpy, best, shared ? theirs : nullptr, True, want);
                    XSync(dpy, False);
                }
            }
            const int size[] = {GLX_PBUFFER_WIDTH, 1, GLX_PBUFFER_HEIGHT, 1, 0};
            if (ctx) tiny = glXCreatePbuffer(dpy, best, size);
            XSync(dpy, False);
        }
        XSetErrorHandler(was);
        if (!ctx || !tiny) { error = "Rive's renderer needs OpenGL 4.2 or later"; return false; }
        return true;
    }
    bool enter() override
    {
        theirs = glXGetCurrentContext();
        draw = glXGetCurrentDrawable();
        read = glXGetCurrentReadDrawable();
        return glXMakeContextCurrent(dpy, tiny, tiny, ctx) != 0;
    }
    void leave() override { glXMakeContextCurrent(dpy, draw, read, theirs); }
    bool shares() override { return shared; }
    void* function(const char* name) override
    {
        void* f = dlsym(RTLD_DEFAULT, name);
        return f ? f : reinterpret_cast<void*>(glXGetProcAddressARB(reinterpret_cast<const GLubyte*>(name)));
    }
};
}  // namespace
std::unique_ptr<GlContext> make_gl_context() { return std::make_unique<Glx>(); }
}  // namespace rv
#endif
