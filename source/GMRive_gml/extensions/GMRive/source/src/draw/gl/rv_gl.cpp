// Linux and Android: Rive's OpenGL renderer in a context of its own (rv_context.h). It draws into a texture that GameMaker's
// context sees too, and draws over its surface. Where they can't share, the pixels are copied.
#include "../rv_draw.h"
#include "rv_context.h"

#include "rive/renderer/gl/gles3.hpp"
#include "rive/renderer/gl/render_context_gl_impl.hpp"
#include "rive/renderer/gl/render_target_gl.hpp"

#include <cstdint>
#include <cstdlib>

namespace rv
{
namespace
{
constexpr GLenum kKind = GL_TEXTURE_2D, kBound = GL_TEXTURE_BINDING_2D;
int major_version()
{
    const char* s = reinterpret_cast<const char*>(glGetString(GL_VERSION));
    if (!s) return 0;
    while (*s && (*s < '0' || *s > '9')) ++s;
    return std::atoi(s);
}
bool g_modern = false;   // GameMaker's context has vertex array and sampler objects, and fences
bool modern() { return g_modern; }
// OpenGL's pictures start at the bottom, GameMaker's surfaces at the top
void shaders(const char*& v, const char*& p)
{
#if defined(__ANDROID__)
    v = "attribute vec2 p; varying highp vec2 uv; void main() { uv = vec2(p.x * 0.5 + 0.5, 0.5 - p.y * 0.5); gl_Position = vec4(p, 0.0, 1.0); }";
    p = "precision mediump float; varying highp vec2 uv; uniform sampler2D t; void main() { gl_FragColor = texture2D(t, uv); }";
#else
    v = "attribute vec2 p; varying vec2 uv; void main() { uv = vec2(p.x * 0.5 + 0.5, 0.5 - p.y * 0.5); gl_Position = vec4(p, 0.0, 1.0); }";
    p = "varying vec2 uv; uniform sampler2D t; void main() { gl_FragColor = texture2D(t, uv); }";
#endif
}
#include "rv_blit_gl.h"

struct Picture
{
    int w = 0, h = 0;
    GLuint texture = 0;
    GLsync read = nullptr;   // GameMaker has drawn it
    rive::rcp<rive::gpu::TextureRenderTargetGL> target;
    ~Picture()
    {
        target = nullptr;
        if (read) glDeleteSync(read);
        if (texture) glDeleteTextures(1, &texture);
    }
};

struct Gl final : Draw
{
    std::unique_ptr<GlContext> own;
    std::unique_ptr<rive::gpu::RenderContext> context;
    Pictures<Picture> pictures;
    Picture* picture = nullptr;
    Blitter blitter;
    GLuint park = 0, parked = 0;              // see hand_over
    GLuint copy = 0, copy_from = 0;           // where pixels are copied: a texture of GameMaker's, a framebuffer of ours
    std::vector<std::uint8_t> pixels;
    std::string card;
    int depth = 0;

    ~Gl() override
    {
        if (!own) return;
        enter();
        if (context) context->releaseResources();
        pictures.all.clear();
        if (park) { glDeleteFramebuffers(1, &park); glDeleteTextures(1, &parked); }
        if (copy_from) glDeleteFramebuffers(1, &copy_from);
        context.reset();
        glFinish();
        leave();
        blitter.free();
        if (copy) glDeleteTextures(1, &copy);
        own.reset();
    }
    void enter() override { if (depth++ == 0) own->enter(); }
    void leave() override { if (--depth == 0) own->leave(); }

    bool start(std::string& error) override
    {
        own = make_gl_context();
        if (!own->make(error)) { own.reset(); return false; }
        enter();
#if defined(RIVE_DESKTOP_GL)
        static GlContext* loading;
        loading = own.get();
        const bool loaded = gladLoadCustomLoader([](const char* name) { return reinterpret_cast<GLADapiproc>(loading->function(name)); }) != 0;
#else
        const bool loaded = true;
#endif
        if (loaded)
        {
            const char* r = reinterpret_cast<const char*>(glGetString(GL_RENDERER));
            const char* v = reinterpret_cast<const char*>(glGetString(GL_VERSION));
            card = std::string(r ? r : "?") + ", " + (v ? v : "?");
            rive::gpu::RenderContextGLImpl::ContextOptions options;
            options.shaderCompilationMode = rive::gpu::ShaderCompilationMode::alwaysSynchronous;
            context = rive::gpu::RenderContextGLImpl::MakeContext(options);
        }
        leave();
        if (!context) { error = "Rive's OpenGL renderer did not start: " + card; return false; }
        g_modern = major_version() >= 3;
        return true;
    }
    rive::gpu::RenderContext* rive() override { return context.get(); }
    rive::gpu::RenderContextGLImpl* impl() { return context->static_impl_cast<rive::gpu::RenderContextGLImpl>(); }

    rive::gpu::RenderTarget* target(int w, int h, std::string& error) override
    {
        picture = pictures.find(w, h);
        if (picture) return picture->target.get();
        auto p = std::make_unique<Picture>();
        p->w = w;
        p->h = h;
        while (glGetError() != GL_NO_ERROR) {}
        glActiveTexture(GL_TEXTURE0);
        glGenTextures(1, &p->texture);
        glBindTexture(kKind, p->texture);
        glTexStorage2D(kKind, 1, GL_RGBA8, w, h);
        for (const GLenum f : {GL_TEXTURE_MIN_FILTER, GL_TEXTURE_MAG_FILTER}) glTexParameteri(kKind, f, GL_NEAREST);
        for (const GLenum f : {GL_TEXTURE_WRAP_S, GL_TEXTURE_WRAP_T}) glTexParameteri(kKind, f, GL_CLAMP_TO_EDGE);
        const GLenum bad = glGetError();
        impl()->invalidateGLState();
        if (bad != GL_NO_ERROR) { error = "OpenGL has no memory for the picture: " + std::to_string(bad); return nullptr; }
        p->target = rive::make_rcp<rive::gpu::TextureRenderTargetGL>(static_cast<std::uint32_t>(w), static_cast<std::uint32_t>(h));
        p->target->setTargetTexture(p->texture);
        picture = pictures.add(std::move(p));
        return picture->target.get();
    }
    // Some drivers (VMware's) only write a drawn picture back to where other contexts see it when something else is drawn to:
    // clears a picture of one pixel
    void hand_over()
    {
        if (!park)
        {
            glGenTextures(1, &parked);
            glActiveTexture(GL_TEXTURE0);
            glBindTexture(kKind, parked);
            glTexStorage2D(kKind, 1, GL_RGBA8, 1, 1);
            glGenFramebuffers(1, &park);
            glBindFramebuffer(GL_FRAMEBUFFER, park);
            glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, kKind, parked, 0);
        }
        glBindFramebuffer(GL_FRAMEBUFFER, park);
        glDisable(GL_SCISSOR_TEST);
        glColorMask(1, 1, 1, 1);
        glClear(GL_COLOR_BUFFER_BIT);
    }
    void read_pixels()
    {
        if (!copy_from) glGenFramebuffers(1, &copy_from);
        glBindFramebuffer(GL_FRAMEBUFFER, copy_from);
        glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, kKind, picture->texture, 0);
        pixels.resize(static_cast<std::size_t>(picture->w) * static_cast<std::size_t>(picture->h) * 4);
        glPixelStorei(GL_PACK_ALIGNMENT, 4);
        glPixelStorei(GL_PACK_ROW_LENGTH, 0);
        glReadPixels(0, 0, picture->w, picture->h, GL_RGBA, GL_UNSIGNED_BYTE, pixels.data());
    }
    void write_pixels()   // in GameMaker's context
    {
        GLint bound = 0, align = 4;
        glGetIntegerv(kBound, &bound);
        glGetIntegerv(GL_UNPACK_ALIGNMENT, &align);
        if (!copy) glGenTextures(1, &copy);
        glBindTexture(kKind, copy);
        glPixelStorei(GL_UNPACK_ALIGNMENT, 4);
        glTexImage2D(kKind, 0, GL_RGBA, picture->w, picture->h, 0, GL_RGBA, GL_UNSIGNED_BYTE, pixels.data());
        for (const GLenum f : {GL_TEXTURE_MIN_FILTER, GL_TEXTURE_MAG_FILTER}) glTexParameteri(kKind, f, GL_NEAREST);
        for (const GLenum f : {GL_TEXTURE_WRAP_S, GL_TEXTURE_WRAP_T}) glTexParameteri(kKind, f, GL_CLAMP_TO_EDGE);
        glPixelStorei(GL_UNPACK_ALIGNMENT, align);
        glBindTexture(kKind, static_cast<GLuint>(bound));
    }

    bool shared_before = true;
    bool show(std::string& error) override
    {
        if (picture->read)
        {
            glWaitSync(picture->read, 0, GL_TIMEOUT_IGNORED);
            glDeleteSync(picture->read);
            picture->read = nullptr;
        }
        rive::gpu::RenderContext::FlushResources f;
        f.renderTarget = picture->target.get();
        context->flush(f);
        const bool shares = own->shares();
        GLsync drawn = nullptr;
        if (shares)
        {
            hand_over();
            if (g_modern) { drawn = glFenceSync(GL_SYNC_GPU_COMMANDS_COMPLETE, 0); glFlush(); }
            else glFinish();
        }
        else read_pixels();
        while (glGetError() != GL_NO_ERROR) {}
        impl()->invalidateGLState();
        depth = 1;
        leave();
        // now in GameMaker's
        if (shared_before && !shares) { blitter = {}; copy = 0; }   // they were in a context that is gone
        shared_before = shares;
        if (!blitter.make(error)) return false;
        if (drawn) { glWaitSync(drawn, 0, GL_TIMEOUT_IGNORED); glDeleteSync(drawn); }
        if (!shares) write_pixels();
        if (!blitter.draw(shares ? picture->texture : copy, picture->w, picture->h)) { error = "OpenGL could not draw the picture"; return false; }
        if (shares && g_modern) { picture->read = glFenceSync(GL_SYNC_GPU_COMMANDS_COMPLETE, 0); glFlush(); }
        else if (shares) glFlush();
        return true;
    }
    std::string name() override { return "Rive Renderer, " + card; }
};
}  // namespace

std::unique_ptr<Draw> make_draw() { return std::make_unique<Gl>(); }
bool set_graphics(void*, void*) { return false; }
}  // namespace rv
