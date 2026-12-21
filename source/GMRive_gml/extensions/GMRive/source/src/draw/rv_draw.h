// Where Rive's renderer meets GameMaker: one implementation per graphics API (win/, gl/, apple/).
// All functions are called on GameMaker's own thread, inside its drawing.
#pragma once
#include "rive/renderer/render_context.hpp"
#include "rive/renderer/render_target.hpp"
#include "rive/renderer/texture.hpp"

#include <memory>
#include <string>
#include <vector>

namespace rv
{
struct Draw
{
    virtual ~Draw() = default;
    // Makes Rive's renderer. false: `error` says why
    virtual bool start(std::string& error) = 0;
    virtual rive::gpu::RenderContext* rive() = 0;
    // Around everything in which Rive makes or frees something on the graphics card. Can be nested
    virtual void enter() {}
    virtual void leave() {}
    // A picture to draw into, premultiplied. The same one again while the size stays
    virtual rive::gpu::RenderTarget* target(int w, int h, std::string& error) = 0;
    // Rive's frame is described: hands it to the graphics card, and copies the picture over GameMaker's current surface
    virtual bool show(std::string& error) = 0;
    virtual std::string name() = 0;
};
std::unique_ptr<Draw> make_draw();
// Windows: GameMaker's ID3D11Device and ID3D11DeviceContext. true: they are others than before
bool set_graphics(void* device, void* context);

// The pictures of the last sizes that were asked for: a game that draws several players of different sizes gets the same ones
// back in every frame. P has `int w, h` and frees what it holds
template <class P> struct Pictures
{
    static constexpr std::size_t kMost = 8;
    struct Entry { std::unique_ptr<P> picture; unsigned used; };
    std::vector<Entry> all;
    unsigned now = 0;
    P* find(int w, int h)
    {
        ++now;
        for (std::size_t i = 0; i < all.size();)
        {
            if (now - all[i].used > 200) all.erase(all.begin() + static_cast<std::ptrdiff_t>(i));
            else ++i;
        }
        for (Entry& e : all)
            if (e.picture->w == w && e.picture->h == h) { e.used = now; return e.picture.get(); }
        return nullptr;
    }
    P* add(std::unique_ptr<P> p)
    {
        if (all.size() >= kMost)
        {
            std::size_t old = 0;
            for (std::size_t i = 1; i < all.size(); ++i) if (all[i].used < all[old].used) old = i;
            all.erase(all.begin() + static_cast<std::ptrdiff_t>(old));
        }
        all.push_back({std::move(p), now});
        return all.back().picture.get();
    }
};

struct Inside
{
    Draw* d;
    explicit Inside(Draw* draw) : d(draw) { if (d) d->enter(); }
    ~Inside() { if (d) d->leave(); }
    Inside(const Inside&) = delete;
    Inside& operator=(const Inside&) = delete;
};
}  // namespace rv
