// Mac and iPhone: Rive's Metal renderer draws into CVPixelBuffers (an IOSurface each). GameMaker draws with OpenGL or OpenGL ES; a
// texture cache shows the same memory there as a texture. The iPhone simulator can't do that: there the pixels are copied.
#include "../rv_draw.h"

#import <CoreVideo/CoreVideo.h>
#import <Foundation/Foundation.h>
#import <IOSurface/IOSurfaceRef.h>
#import <Metal/Metal.h>
#include <TargetConditionals.h>
#if TARGET_OS_IPHONE
#import <OpenGLES/EAGL.h>
#import <OpenGLES/ES2/glext.h>
#import <OpenGLES/ES3/gl.h>
#else
#import <OpenGL/OpenGL.h>
#import <OpenGL/gl3.h>
#endif

#include "rive/renderer/metal/render_context_metal_impl.h"

#include <cstdint>

namespace rv
{
namespace
{
#if TARGET_OS_IPHONE
using TextureRef = CVOpenGLESTextureRef;
constexpr GLenum kKind = GL_TEXTURE_2D, kBound = GL_TEXTURE_BINDING_2D;
EAGLContext* context_now() { return [EAGLContext currentContext]; }
bool modern() { return context_now().API >= kEAGLRenderingAPIOpenGLES3; }
bool fences() { return modern(); }
void shaders(const char*& v, const char*& p)
{
    v = "attribute vec2 p; varying highp vec2 uv; void main() { uv = p * 0.5 + 0.5; gl_Position = vec4(p, 0.0, 1.0); }";
    p = "precision mediump float; varying highp vec2 uv; uniform sampler2D t; void main() { gl_FragColor = texture2D(t, uv); }";
}
#else
using TextureRef = CVOpenGLTextureRef;
constexpr GLenum kKind = GL_TEXTURE_RECTANGLE, kBound = GL_TEXTURE_BINDING_RECTANGLE;   // what macOS gives for an IOSurface
CGLContextObj context_now() { return CGLGetCurrentContext(); }
bool core()
{
    GLint v = 0;
    if (CGLGetPixelFormat(context_now())) CGLDescribePixelFormat(CGLGetPixelFormat(context_now()), 0, kCGLPFAOpenGLProfile, &v);
    return v >= kCGLOGLPVersion_3_2_Core;
}
bool modern() { return core(); }
bool fences() { return true; }
void shaders(const char*& v, const char*& p)
{
    if (core())
    {
        v = "#version 150\nin vec2 p; out vec2 uv; void main() { uv = p * 0.5 + 0.5; gl_Position = vec4(p, 0.0, 1.0); }";
        p = "#version 150\nin vec2 uv; out vec4 c; uniform sampler2DRect t; uniform vec2 size; void main() { c = texture(t, uv * size); }";
        return;
    }
    v = "attribute vec2 p; varying vec2 uv; void main() { uv = p * 0.5 + 0.5; gl_Position = vec4(p, 0.0, 1.0); }";
    p = "#extension GL_ARB_texture_rectangle : enable\nvarying vec2 uv; uniform sampler2DRect t; uniform vec2 size; void main() { gl_FragColor = texture2DRect(t, uv * size); }";
}
#endif
#include "../gl/rv_blit_gl.h"

struct Slot
{
    CVPixelBufferRef pixels = nullptr;
    id<MTLTexture> metal = nil;
    TextureRef shown = nullptr;
    GLuint gl = 0;
    GLsync read = nullptr;   // OpenGL has finished reading it
};
// Metal does not know what OpenGL still has to read: each picture is there a few times, and they take turns
struct Picture
{
    static constexpr int kSlots = 3;
    int w = 0, h = 0, now = 0;
    Slot slots[kSlots];
    CFTypeRef cache = nullptr;
    bool copies = false;
    rive::rcp<rive::gpu::RenderTargetMetal> target;
    ~Picture()
    {
        target = nullptr;
        for (Slot& s : slots)
        {
            if (s.read) glDeleteSync(s.read);
            if (copies && s.gl) glDeleteTextures(1, &s.gl);
            if (s.shown) CFRelease(s.shown);
            s.metal = nil;
            if (s.pixels) CVPixelBufferRelease(s.pixels);
        }
        if (!cache) return;
#if TARGET_OS_IPHONE
        CVOpenGLESTextureCacheFlush((CVOpenGLESTextureCacheRef)cache, 0);
#else
        CVOpenGLTextureCacheFlush((CVOpenGLTextureCacheRef)cache, 0);
#endif
        CFRelease(cache);
    }
};

struct Metal final : Draw
{
    id<MTLDevice> gpu = nil;
    id<MTLCommandQueue> queue = nil;
    std::unique_ptr<rive::gpu::RenderContext> context;
    Pictures<Picture> pictures;
    Picture* picture = nullptr;
    Blitter blitter;
    std::vector<std::uint8_t> tight;

    ~Metal() override
    {
        if (context) context->releaseResources();
        if (context_now()) { pictures.all.clear(); blitter.free(); }
        context.reset();
    }
    bool start(std::string& error) override
    {
        if (!context_now()) { error = "GameMaker does not draw with OpenGL here"; return false; }
        gpu = MTLCreateSystemDefaultDevice();
        if (!gpu) { error = "there is no Metal on this device"; return false; }
        queue = [gpu newCommandQueue];
        rive::gpu::RenderContextMetalImpl::ContextOptions options;
        options.shaderCompilationMode = rive::gpu::ShaderCompilationMode::alwaysSynchronous;
        context = rive::gpu::RenderContextMetalImpl::MakeContext(gpu, options);
        if (!context) { error = "Rive's Metal renderer did not start"; return false; }
        return true;
    }
    rive::gpu::RenderContext* rive() override { return context.get(); }

    static NSDictionary* attributes()
    {
        return @{(id)kCVPixelBufferIOSurfacePropertiesKey : @{}, (id)kCVPixelBufferMetalCompatibilityKey : @YES,
#if TARGET_OS_IPHONE
                 (id)kCVPixelBufferOpenGLESCompatibilityKey : @YES
#else
                 (id)kCVPixelBufferOpenGLCompatibilityKey : @YES
#endif
        };
    }
    bool make(Picture& p, std::string& error)
    {
        CVReturn r = 0;
#if TARGET_OS_IPHONE
        CVOpenGLESTextureCacheRef c = nullptr;
        r = CVOpenGLESTextureCacheCreate(kCFAllocatorDefault, nullptr, context_now(), nullptr, &c);
#else
        CVOpenGLTextureCacheRef c = nullptr;
        r = CVOpenGLTextureCacheCreate(kCFAllocatorDefault, nullptr, context_now(), CGLGetPixelFormat(context_now()), nullptr, &c);
#endif
        if (r) { error = "the texture cache of OpenGL failed: " + std::to_string(r); return false; }
        p.cache = c;
        const auto w = static_cast<std::size_t>(p.w), h = static_cast<std::size_t>(p.h);
        MTLTextureDescriptor* d = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatBGRA8Unorm width:w height:h mipmapped:NO];
        d.usage = MTLTextureUsageRenderTarget | MTLTextureUsageShaderRead;
#if TARGET_OS_IPHONE
        d.storageMode = MTLStorageModeShared;
#endif
        GLint bound = 0;
        glGetIntegerv(kBound, &bound);
        for (Slot& s : p.slots)
        {
            r = CVPixelBufferCreate(kCFAllocatorDefault, w, h, kCVPixelFormatType_32BGRA, (__bridge CFDictionaryRef)attributes(), &s.pixels);
            if (r) { error = "no memory for the picture: " + std::to_string(r); break; }
            s.metal = [gpu newTextureWithDescriptor:d iosurface:CVPixelBufferGetIOSurface(s.pixels) plane:0];
            if (!s.metal) { error = "Metal can't draw into the picture"; break; }
#if TARGET_OS_IPHONE
            r = CVOpenGLESTextureCacheCreateTextureFromImage(kCFAllocatorDefault, c, s.pixels, nullptr, GL_TEXTURE_2D, GL_RGBA, p.w, p.h, GL_BGRA_EXT, GL_UNSIGNED_BYTE, 0, &s.shown);
            if (!r) s.gl = CVOpenGLESTextureGetName(s.shown);
#else
            r = CVOpenGLTextureCacheCreateTextureFromImage(kCFAllocatorDefault, c, s.pixels, nullptr, &s.shown);
            if (!r && CVOpenGLTextureGetTarget(s.shown) != kKind) { error = "OpenGL gave an unexpected kind of texture"; break; }
            if (!r) s.gl = CVOpenGLTextureGetName(s.shown);
#endif
            if (r == kCVReturnPixelBufferNotOpenGLCompatible)
            {
                p.copies = true;
                glGenTextures(1, &s.gl);
                r = 0;
            }
            if (r) { error = "OpenGL can't show the picture: " + std::to_string(r); break; }
            glBindTexture(kKind, s.gl);
            for (const GLenum f : {GL_TEXTURE_MIN_FILTER, GL_TEXTURE_MAG_FILTER}) glTexParameteri(kKind, f, GL_NEAREST);
            for (const GLenum f : {GL_TEXTURE_WRAP_S, GL_TEXTURE_WRAP_T}) glTexParameteri(kKind, f, GL_CLAMP_TO_EDGE);
        }
        glBindTexture(kKind, static_cast<GLuint>(bound));
        if (!error.empty()) return false;
        p.target = context->static_impl_cast<rive::gpu::RenderContextMetalImpl>()->makeRenderTarget(MTLPixelFormatBGRA8Unorm, static_cast<std::uint32_t>(p.w), static_cast<std::uint32_t>(p.h));
        return true;
    }
    rive::gpu::RenderTarget* target(int w, int h, std::string& error) override
    {
        if (!context_now()) { error = "GameMaker has no OpenGL context here"; return nullptr; }
        picture = pictures.find(w, h);
        if (!picture)
        {
            auto p = std::make_unique<Picture>();
            p->w = w;
            p->h = h;
            if (!make(*p, error)) return nullptr;
            picture = pictures.add(std::move(p));
        }
        picture->now = (picture->now + 1) % Picture::kSlots;
        Slot& s = picture->slots[picture->now];
        if (s.read)
        {
            glClientWaitSync(s.read, GL_SYNC_FLUSH_COMMANDS_BIT, 1000000000ull);
            glDeleteSync(s.read);
            s.read = nullptr;
        }
        picture->target->setTargetTexture(s.metal);
        return picture->target.get();
    }
    void copy(const Slot& s)
    {
        CVPixelBufferLockBaseAddress(s.pixels, kCVPixelBufferLock_ReadOnly);
        const auto* from = static_cast<const std::uint8_t*>(CVPixelBufferGetBaseAddress(s.pixels));
        const std::size_t row = CVPixelBufferGetBytesPerRow(s.pixels), wide = static_cast<std::size_t>(picture->w) * 4, high = static_cast<std::size_t>(picture->h);
        tight.resize(wide * high);
        for (std::size_t y = 0; y < high; ++y)
            for (std::size_t x = 0; x < wide; x += 4)
            {
                const std::uint8_t* a = from + y * row + x;
                std::uint8_t* b = &tight[y * wide + x];
                b[0] = a[2]; b[1] = a[1]; b[2] = a[0]; b[3] = a[3];
            }
        CVPixelBufferUnlockBaseAddress(s.pixels, kCVPixelBufferLock_ReadOnly);
        GLint bound = 0, align = 4;
        glGetIntegerv(kBound, &bound);
        glGetIntegerv(GL_UNPACK_ALIGNMENT, &align);
        glPixelStorei(GL_UNPACK_ALIGNMENT, 4);
        glBindTexture(kKind, s.gl);
        glTexImage2D(kKind, 0, GL_RGBA, picture->w, picture->h, 0, GL_RGBA, GL_UNSIGNED_BYTE, tight.data());
        glBindTexture(kKind, static_cast<GLuint>(bound));
        glPixelStorei(GL_UNPACK_ALIGNMENT, align);
    }
    bool show(std::string& error) override
    {
        @autoreleasepool
        {
            id<MTLCommandBuffer> commands = [queue commandBuffer];
            rive::gpu::RenderContext::FlushResources f;
            f.renderTarget = picture->target.get();
            f.externalCommandBuffer = (__bridge void*)commands;
            context->flush(f);
            [commands commit];
            // OpenGL does not wait for Metal by itself
            [commands waitUntilCompleted];
            if (commands.error) { error = std::string("Metal: ") + commands.error.localizedDescription.UTF8String; return false; }
        }
        if (!blitter.make(error)) return false;
        Slot& s = picture->slots[picture->now];
        if (picture->copies) copy(s);
        if (!blitter.draw(s.gl, picture->w, picture->h)) { error = "OpenGL could not draw the picture"; return false; }
        if (picture->copies) return true;
        if (fences()) s.read = glFenceSync(GL_SYNC_GPU_COMMANDS_COMPLETE, 0);
        if (s.read) glFlush();
        else glFinish();
        return true;
    }
    std::string name() override { return std::string("Rive Renderer, Metal, ") + gpu.name.UTF8String; }
};
}  // namespace

std::unique_ptr<Draw> make_draw() { return std::make_unique<Metal>(); }
bool set_graphics(void*, void*) { return false; }
}  // namespace rv
