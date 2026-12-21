// An OpenGL context of our own beside GameMaker's: whatever Rive sets in it, GameMaker's stays as it was. The two share their
// textures. rv_glx.cpp is Linux, rv_egl.cpp Android.
#pragma once
#include <memory>
#include <string>

namespace rv
{
struct GlContext
{
    virtual ~GlContext() = default;            // ends it; GameMaker's is current afterwards
    // GameMaker's context is current. Ours is not made current yet
    virtual bool make(std::string& error) = 0;
    virtual bool enter() = 0;                  // ours is current
    virtual void leave() = 0;                  // GameMaker's again
    virtual bool shares() = 0;                 // after enter: GameMaker's context of now can see our textures
    virtual void* function(const char* name) = 0;
};
std::unique_ptr<GlContext> make_gl_context();
}  // namespace rv
