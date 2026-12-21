#include "rv_core.h"

#include "../draw/rv_draw.h"

#include "rive/animation/linear_animation.hpp"
#include "rive/animation/linear_animation_instance.hpp"
#include "rive/animation/state_machine.hpp"
#include "rive/animation/state_machine_bool.hpp"
#include "rive/animation/state_machine_input_instance.hpp"
#include "rive/animation/state_machine_instance.hpp"
#include "rive/animation/state_machine_number.hpp"
#include "rive/animation/state_machine_trigger.hpp"
#include "rive/artboard.hpp"
#include "rive/assets/audio_asset.hpp"
#include "rive/assets/font_asset.hpp"
#include "rive/assets/image_asset.hpp"
#include "rive/bones/root_bone.hpp"
#include "rive/custom_property_boolean.hpp"
#include "rive/custom_property_number.hpp"
#include "rive/custom_property_string.hpp"
#include "rive/event.hpp"
#include "rive/event_report.hpp"
#include "rive/file.hpp"
#include "rive/file_asset_loader.hpp"
#include "rive/node.hpp"
#include "rive/open_url_event.hpp"
#include "rive/renderer/rive_renderer.hpp"
#include "rive/text/text_value_run.hpp"
#include "rive/viewmodel/runtime/viewmodel_instance_asset_image_runtime.hpp"
#include "rive/viewmodel/runtime/viewmodel_instance_boolean_runtime.hpp"
#include "rive/viewmodel/runtime/viewmodel_instance_color_runtime.hpp"
#include "rive/viewmodel/runtime/viewmodel_instance_enum_runtime.hpp"
#include "rive/viewmodel/runtime/viewmodel_instance_number_runtime.hpp"
#include "rive/viewmodel/runtime/viewmodel_instance_runtime.hpp"
#include "rive/viewmodel/runtime/viewmodel_instance_string_runtime.hpp"
#include "rive/viewmodel/runtime/viewmodel_instance_trigger_runtime.hpp"
#include "rive/viewmodel/runtime/viewmodel_runtime.hpp"

#include <cmath>
#include <cstdio>
#include <map>
#include <memory>
#include <vector>

using rive::rcp;

namespace rv
{
namespace
{
constexpr double kDegrees = 57.295779513082320876798154814105;
constexpr int kMostPixels = 16384;

std::string g_error;
Listener g_listener;
std::unique_ptr<Draw> g_draw;
int g_next = 0;

void tell(Told what, int handle, const std::string& name, const std::string& json)
{
    if (g_listener) g_listener(what, handle, name, json);
}

// ---------------------------------------------------------------------------------------------------------------- JSON
void text(std::string& o, std::string_view s)
{
    o += '"';
    for (const char c : s)
    {
        if (c == '"' || c == '\\') { o += '\\'; o += c; }
        else if (static_cast<unsigned char>(c) < 0x20)
        {
            char b[8];
            std::snprintf(b, sizeof b, "\\u%04x", static_cast<unsigned>(c));
            o += b;
        }
        else o += c;
    }
    o += '"';
}
std::string number(double v)
{
    if (!std::isfinite(v)) return "0";
    char b[40];
    std::snprintf(b, sizeof b, "%.9g", v);
    for (char* c = b; *c; ++c) if (*c == ',') *c = '.';   // some systems' languages
    return b;
}

// ------------------------------------------------------------------------------------------------------------- factory
// Rive makes nearly everything on the processor. The things that go to the graphics card need its context to be the
// current one, and Rive may ask for them in the middle of an advance (a coloured letter of a font)
struct Factory final : rive::Factory
{
    static rive::Factory* r() { return g_draw->rive(); }
    rcp<rive::RenderBuffer> makeRenderBuffer(rive::RenderBufferType t, rive::RenderBufferFlags f, std::size_t n) override
    {
        const Inside in(g_draw.get());
        return r()->makeRenderBuffer(t, f, n);
    }
    rcp<rive::ImageMeshInstances> makeImageMeshInstances(std::size_t n) override
    {
        const Inside in(g_draw.get());
        return r()->makeImageMeshInstances(n);
    }
    rcp<rive::RenderImage> decodeImage(rive::Span<const std::uint8_t> s) override
    {
        const Inside in(g_draw.get());
        return r()->decodeImage(s);
    }
    rcp<rive::RenderImage> onMakeImageFromPixels(std::uint32_t w, std::uint32_t h, rive::Span<const std::uint8_t> s) override
    {
        const Inside in(g_draw.get());
        return r()->makeImageFromPixels(w, h, s);
    }
    rcp<rive::RenderShader> makeLinearGradient(float a, float b, float c, float d, const rive::ColorInt* col, const float* s, std::size_t n) override
    {
        return r()->makeLinearGradient(a, b, c, d, col, s, n);
    }
    rcp<rive::RenderShader> makeRadialGradient(float a, float b, float c, const rive::ColorInt* col, const float* s, std::size_t n) override
    {
        return r()->makeRadialGradient(a, b, c, col, s, n);
    }
    rcp<rive::RenderShader> makeAngularGradient(const rive::ColorInt* col, const float* s, std::size_t n) override { return r()->makeAngularGradient(col, s, n); }
    rcp<rive::RenderPath> makeRenderPath(rive::RawPath& p, rive::FillRule f) override { return r()->makeRenderPath(p, f); }
    rcp<rive::RenderPath> makeEmptyRenderPath() override { return r()->makeEmptyRenderPath(); }
    rcp<rive::RenderPaint> makeRenderPaint() override { return r()->makeRenderPaint(); }
};
Factory g_factory;

// ------------------------------------------------------------------------------------------------------------- objects
// Only remembers which assets came with the file
struct Loader final : rive::FileAssetLoader
{
    std::map<const rive::FileAsset*, bool> inside;
    bool loadContents(rive::FileAsset& a, rive::Span<const std::uint8_t> data, rive::Factory*) override
    {
        inside[&a] = data.size() > 0;
        return false;   // Rive decodes what is in the file
    }
};
struct File
{
    rcp<rive::File> rive;
    rcp<Loader> loader;
};
struct Watched
{
    std::string path;
    rive::ViewModelInstanceValueRuntime* value;
};
struct Player
{
    rcp<rive::File> file;   // lives as long as its players
    std::unique_ptr<rive::ArtboardInstance> artboard;
    std::unique_ptr<rive::StateMachineInstance> machine;
    std::unique_ptr<rive::LinearAnimationInstance> animation;
    rcp<rive::ViewModelInstanceRuntime> data;
    std::vector<Watched> watched;
    bool changed = true;      // by the game, since the last advance
    bool moving = true;       // what the last advance said
    double picture = 0;
    std::size_t told = 0;   // events of this step that the game knows
    std::uint32_t over = 0;   // fingers that were over something that listens
    Player() = default;
    Player(const Player&) = delete;
    Player& operator=(const Player&) = delete;
    ~Player()
    {
        watched.clear();
        machine.reset();
        animation.reset();
        artboard.reset();
        data = nullptr;
    }
};
std::map<int, File> g_files;
std::map<int, std::unique_ptr<Player>> g_players;

File* file_of(int id)
{
    const auto i = g_files.find(id);
    if (i != g_files.end()) return &i->second;
    fail(InvalidHandle, "there is no file " + std::to_string(id));
    return nullptr;
}
Player* player_of(int id)
{
    const auto i = g_players.find(id);
    if (i != g_players.end()) return i->second.get();
    fail(InvalidHandle, "there is no player " + std::to_string(id));
    return nullptr;
}
std::string str(std::string_view s) { return std::string(s); }

// ---------------------------------------------------------------------------------------------------------- describing
const char* kind_of(const rive::StateMachineInput* i)
{
    return i->is<rive::StateMachineNumber>() ? "number" : i->is<rive::StateMachineBool>() ? "bool" : "trigger";
}
// The numbers of RiveData
int data_kind(rive::DataType t)
{
    switch (t)
    {
        case rive::DataType::string: return 1;
        case rive::DataType::number: return 2;
        case rive::DataType::boolean: return 3;
        case rive::DataType::color: return 4;
        case rive::DataType::list: return 5;
        case rive::DataType::enumType: return 6;
        case rive::DataType::trigger: return 7;
        case rive::DataType::viewModel: return 8;
        case rive::DataType::integer: return 9;
        case rive::DataType::symbolListIndex: return 10;
        case rive::DataType::assetImage: return 11;
        case rive::DataType::artboard: return 12;
        case rive::DataType::assetFont: return 13;
        default: return 0;
    }
}

// ------------------------------------------------------------------------------------------------------------- drawing
struct Frame
{
    bool open = false;
    int w = 0, h = 0;
    std::unique_ptr<rive::RiveRenderer> renderer;
} g_frame;
}  // namespace

void listen(Listener l) { g_listener = std::move(l); }
int fail(int code, const std::string& why)
{
    g_error = why;
    return code;
}
const std::string& last_error() { return g_error; }

int init()
{
    if (g_draw) return Ok;
    auto d = make_draw();
    std::string why;
    if (!d || !d->start(why)) return fail(Graphics, why.empty() ? "Rive's renderer can't be used on this device" : why);
    g_draw = std::move(d);
    return Ok;
}
void shutdown()
{
    if (!g_draw) return;
    if (g_frame.open)
    {
        g_frame.renderer.reset();
        g_frame.open = false;
        g_draw->leave();
    }
    {
        const Inside in(g_draw.get());
        g_players.clear();
        g_files.clear();
    }
    g_draw.reset();
}
bool ready() { return g_draw != nullptr; }
std::string renderer() { return g_draw ? g_draw->name() : ""; }
void graphics_changed()
{
    if (!g_draw) return;
    shutdown();
    init();
}

// --------------------------------------------------------------------------------------------------------------- files
int file_open(const std::uint8_t* data, std::size_t size)
{
    if (!g_draw) { fail(NotReady, "rive_init was not called, or failed"); return 0; }
    if (!data || !size) { fail(InvalidArgument, "no bytes"); return 0; }
    File f;
    f.loader = rive::make_rcp<Loader>();
    rive::ImportResult result = rive::ImportResult::malformed;
    const Inside in(g_draw.get());
    f.rive = rive::File::import({data, size}, &g_factory, &result, rcp<rive::FileAssetLoader>(f.loader));
    if (!f.rive || result != rive::ImportResult::success)
    {
        fail(InvalidData, result == rive::ImportResult::unsupportedVersion ? "the file is of another major version of Rive than this extension" : "not a .riv file, or damaged");
        return 0;
    }
    const int id = ++g_next;
    g_files[id] = std::move(f);
    tell(Told::File, id, "", "");
    return id;
}
int file_destroy(int id)
{
    if (!file_of(id)) return InvalidHandle;
    const Inside in(g_draw.get());
    g_files.erase(id);
    return Ok;
}
int file_state(int id) { return g_files.count(id) ? 2 : 0; }

std::string file_describe(int id)
{
    File* f = file_of(id);
    if (!f) return "{}";
    const Inside in(g_draw.get());
    std::string o = "{\"artboards\":[";
    const auto comma = [&o] { if (o.back() != '[') o += ','; };
    for (std::size_t i = 0; i < f->rive->artboardCount(); ++i)
    {
        // an instance: the file's own artboards are only read when they are first used
        const auto a = f->rive->artboardAt(i);
        if (!a) continue;
        comma();
        o += "{\"name\":";
        text(o, a->name());
        o += ",\"width\":" + number(static_cast<double>(a->width())) + ",\"height\":" + number(static_cast<double>(a->height())) + ",\"animations\":[";
        for (std::size_t n = 0; n < a->animationCount(); ++n)
        {
            const rive::LinearAnimation* l = a->animation(n);
            comma();
            o += "{\"name\":";
            text(o, l->name());
            o += ",\"duration\":" + number(static_cast<double>(l->durationSeconds())) + ",\"fps\":" + std::to_string(l->fps()) + ",\"loop\":" + std::to_string(l->loopValue()) + "}";
        }
        o += "],\"state_machines\":[";
        for (std::size_t n = 0; n < a->stateMachineCount(); ++n)
        {
            const rive::StateMachine* s = a->stateMachine(n);
            comma();
            o += "{\"name\":";
            text(o, s->name());
            o += ",\"inputs\":[";
            for (std::size_t k = 0; k < s->inputCount(); ++k)
            {
                const rive::StateMachineInput* x = s->input(k);
                comma();
                o += "{\"name\":";
                text(o, x->name());
                o += ",\"type\":\"" + std::string(kind_of(x)) + "\"}";
            }
            o += "]}";
        }
        o += "]}";
    }
    o += "],\"view_models\":[";
    for (std::size_t i = 0; i < f->rive->viewModelCount(); ++i)
    {
        rive::ViewModelRuntime* v = f->rive->viewModelByIndex(i);
        if (!v) continue;
        comma();
        o += "{\"name\":";
        text(o, v->name());
        o += ",\"instances\":[";
        for (const std::string& n : v->instanceNames()) { comma(); text(o, n); }
        o += "],\"properties\":[";
        for (const rive::PropertyData& p : v->properties())
        {
            comma();
            o += "{\"name\":";
            text(o, p.name);
            o += ",\"type\":" + std::to_string(data_kind(p.type)) + "}";
        }
        o += "]}";
    }
    o += "],\"assets\":[";
    for (const auto& a : f->rive->assets())
    {
        const char* kind = a->is<rive::ImageAsset>() ? "image" : a->is<rive::FontAsset>() ? "font" : a->is<rive::AudioAsset>() ? "audio" : nullptr;
        if (!kind) continue;
        comma();
        o += "{\"name\":";
        text(o, a->name());
        o += ",\"file\":";
        text(o, a->uniqueFilename());
        const auto inside = f->loader->inside.find(a.get());
        o += ",\"type\":\"" + std::string(kind) + "\",\"inside\":" + (inside != f->loader->inside.end() && inside->second ? "true}" : "false}");
    }
    return o + "]}";
}

int file_set_asset(int id, std::string_view name, const std::uint8_t* data, std::size_t size)
{
    File* f = file_of(id);
    if (!f) return InvalidHandle;
    if (!data || !size) return fail(InvalidArgument, "no bytes");
    const Inside in(g_draw.get());
    for (const auto& a : f->rive->assets())
    {
        if (a->name() != name && a->uniqueName() != name && a->uniqueFilename() != name) continue;
        if (a->is<rive::ImageAsset>())
        {
            auto image = g_factory.decodeImage({data, size});
            if (!image) return fail(InvalidData, "not a picture that Rive can read (PNG, JPEG, WebP)");
            a->as<rive::ImageAsset>()->renderImage(image);
        }
        else if (a->is<rive::FontAsset>())
        {
            auto font = g_factory.decodeFont(rive::Span<const std::uint8_t>(data, size));
            if (!font) return fail(InvalidData, "not a font that Rive can read (TTF, OTF)");
            a->as<rive::FontAsset>()->font(font);
        }
        else return fail(NotSupported, "only pictures and fonts can be given to a file");
        for (auto& p : g_players) p.second->changed = true;
        return Ok;
    }
    return fail(NotFound, "the file has no asset \"" + str(name) + "\"");
}

// ------------------------------------------------------------------------------------------------------------- players
int player_create(int id, std::string_view board, std::string_view scene, bool animation)
{
    File* f = file_of(id);
    if (!f) return 0;
    const Inside in(g_draw.get());
    auto p = std::make_unique<Player>();
    p->file = f->rive;
    p->artboard = board.empty() ? f->rive->artboardDefault() : f->rive->artboardNamed(str(board));
    if (!p->artboard)
    {
        fail(NotFound, board.empty() ? "the file has no artboard" : "the file has no artboard \"" + str(board) + "\"");
        return 0;
    }
    if (animation)
    {
        p->animation = scene.empty() ? p->artboard->animationAt(0) : p->artboard->animationNamed(str(scene));
        if (!p->animation) { fail(NotFound, "the artboard has no animation \"" + str(scene) + "\""); return 0; }
    }
    else if (!scene.empty())
    {
        p->machine = p->artboard->stateMachineNamed(str(scene));
        if (!p->machine) { fail(NotFound, "the artboard has no state machine \"" + str(scene) + "\""); return 0; }
    }
    else
    {
        p->machine = p->artboard->defaultStateMachine();
        if (!p->machine && p->artboard->stateMachineCount()) p->machine = p->artboard->stateMachineAt(0);
        if (!p->machine && p->artboard->animationCount()) p->animation = p->artboard->animationAt(0);
    }
    const int n = ++g_next;
    g_players[n] = std::move(p);
    return n;
}
int player_destroy(int id)
{
    if (!player_of(id)) return InvalidHandle;
    const Inside in(g_draw.get());
    g_players.erase(id);
    return Ok;
}
bool player_exists(int id) { return g_players.count(id) != 0; }

namespace
{
void tell_event(int id, rive::Event* e, float delay)
{
    std::string o = "{\"delay\":" + number(static_cast<double>(delay));
    if (e->is<rive::OpenUrlEvent>())
    {
        const auto* u = e->as<rive::OpenUrlEvent>();
        o += ",\"url\":";
        text(o, u->url());
        static const char* const targets[] = {"_blank", "_parent", "_self", "_top"};
        o += ",\"target\":\"" + std::string(targets[u->targetValue() & 3]) + "\"";
    }
    o += ",\"properties\":{";
    for (const rive::Component* c : e->children())   // customProperties() is only filled for scripts
    {
        std::string v;
        if (c->is<rive::CustomPropertyNumber>()) v = number(static_cast<double>(c->as<rive::CustomPropertyNumber>()->propertyValue()));
        else if (c->is<rive::CustomPropertyBoolean>()) v = c->as<rive::CustomPropertyBoolean>()->propertyValue() ? "true" : "false";
        else if (c->is<rive::CustomPropertyString>()) text(v, c->as<rive::CustomPropertyString>()->propertyValue());
        else continue;
        if (o.back() != '{') o += ',';
        text(o, c->name());
        o += ':' + v;
    }
    tell(Told::Event, id, e->name(), o + "}}");
}
// Rive keeps events until the next step. The pointer makes some between two steps: they are gone after it
void tell_events(int id, Player& p)
{
    const std::size_t n = p.machine->reportedEventCount();
    for (std::size_t i = p.told; i < n; ++i)
    {
        const rive::EventReport r = p.machine->reportedEventAt(i);
        if (r.event()) tell_event(id, r.event(), r.secondsDelay());
    }
    p.told = n;
}
}  // namespace

bool player_advance(int id, double seconds)
{
    Player* p = player_of(id);
    if (!p) return false;
    if (!(seconds >= 0)) seconds = 0;
    const auto s = static_cast<float>(seconds);
    bool moves = false;
    if (p->machine)
    {
        tell_events(id, *p);
        moves = p->machine->advanceAndApply(s);
        p->told = 0;
        tell_events(id, *p);
    }
    else if (p->animation) moves = p->animation->advanceAndApply(s) && p->animation->keepGoing();
    else moves = p->artboard->advance(s);
    for (const Watched& w : p->watched)
        if (w.value->hasChanged())
        {
            w.value->clearChanges();
            tell(Told::Data, id, w.path, "");
        }
    // The step in which something comes to rest says "nothing moves", but has moved it. didChange: since the last drawing
    const bool changed = moves || p->moving || p->changed || p->artboard->didChange();
    p->moving = moves;
    p->changed = false;
    if (changed) p->picture += 1;
    return changed;
}
double player_picture(int id)
{
    Player* p = player_of(id);
    return p ? p->picture : 0;
}
double player_size(int id, bool height)
{
    Player* p = player_of(id);
    return !p ? 0.0 : static_cast<double>(height ? p->artboard->height() : p->artboard->width());
}
int player_resize(int id, double w, double h)
{
    Player* p = player_of(id);
    if (!p) return InvalidHandle;
    if (w < 0) p->artboard->resetSize();
    else
    {
        if (!(w > 0 && h > 0 && w <= 1e6 && h <= 1e6)) return fail(InvalidArgument, "the size of an artboard has to be above 0");
        p->artboard->width(static_cast<float>(w));
        p->artboard->height(static_cast<float>(h));
    }
    p->changed = true;
    return Ok;
}

namespace
{
rive::SMIInput* input_of(Player* p, std::string_view name, std::string_view path)
{
    if (!path.empty()) return p->artboard->input(str(name), str(path));
    if (p->machine)
        for (std::size_t i = 0; i < p->machine->inputCount(); ++i)
            if (p->machine->input(i) && p->machine->input(i)->name() == name) return p->machine->input(i);
    return nullptr;
}
int no_input(std::string_view name) { return fail(NotFound, "the state machine has no input \"" + str(name) + "\""); }
int input_kind(const rive::SMIInput* i)
{
    switch (i->inputCoreType())
    {
        case rive::StateMachineNumber::typeKey: return 1;
        case rive::StateMachineBool::typeKey: return 2;
        case rive::StateMachineTrigger::typeKey: return 3;
        default: return 0;
    }
}
}  // namespace

int input_set(int id, std::string_view name, std::string_view path, double value)
{
    Player* p = player_of(id);
    if (!p) return InvalidHandle;
    if (!std::isfinite(value)) return fail(InvalidArgument, "not a number");
    rive::SMIInput* i = input_of(p, name, path);
    if (!i) return no_input(name);
    switch (input_kind(i))
    {
        case 1: static_cast<rive::SMINumber*>(i)->value(static_cast<float>(value)); break;
        case 2: static_cast<rive::SMIBool*>(i)->value(value > 0.5); break;
        case 3: if (value > 0.5) static_cast<rive::SMITrigger*>(i)->fire(); break;
        default: return fail(WrongType, "an input of an unknown kind");
    }
    p->changed = true;
    return Ok;
}
double input_get(int id, std::string_view name, std::string_view path)
{
    Player* p = player_of(id);
    if (!p) return 0;
    const rive::SMIInput* i = input_of(p, name, path);
    if (!i) { no_input(name); return 0; }
    const int k = input_kind(i);
    if (k == 1) return static_cast<double>(static_cast<const rive::SMINumber*>(i)->value());
    return k == 2 && static_cast<const rive::SMIBool*>(i)->value() ? 1.0 : 0.0;
}
int input_type(int id, std::string_view name, std::string_view path)
{
    Player* p = player_of(id);
    const rive::SMIInput* i = p ? input_of(p, name, path) : nullptr;
    return i ? input_kind(i) : 0;
}

int pointer(int id, int what, double x, double y, int finger)
{
    Player* p = player_of(id);
    if (!p) return InvalidHandle;
    if (what < 0 || what > 3) return fail(InvalidArgument, "an unknown RivePointer");
    if (!std::isfinite(x) || !std::isfinite(y)) return fail(InvalidArgument, "the place of the pointer is not a number");
    if (!p->machine) return Ok;
    const rive::Vec2D at(static_cast<float>(x), static_cast<float>(y));
    const std::uint32_t bit = finger >= 0 && finger < 32 ? 1u << finger : 0u;
    rive::HitResult hit = rive::HitResult::none;
    if (what == 0) hit = p->machine->pointerMove(at, 0, finger);
    else if (what == 1) p->machine->pointerDown(at, finger);
    else if (what == 2) p->machine->pointerUp(at, finger);
    else p->machine->pointerExit(at, finger);
    // a mouse that moves where nothing listens must not keep the picture awake
    const bool over = hit != rive::HitResult::none;
    if (what != 0 || over || (p->over & bit)) p->changed = true;
    p->over = over ? p->over | bit : p->over & ~bit;
    return Ok;
}
bool hit_test(int id, double x, double y)
{
    Player* p = player_of(id);
    return p && p->machine && p->machine->listensToButtonAt({static_cast<float>(x), static_cast<float>(y)}, rive::PointerButton::primary);
}

namespace
{
rive::TextValueRun* run_of(Player* p, std::string_view name, std::string_view path)
{
    rive::TextValueRun* r = path.empty() ? p->artboard->find<rive::TextValueRun>(str(name)) : p->artboard->getTextRun(str(name), str(path));
    if (!r) fail(NotFound, "the artboard has no text run \"" + str(name) + "\"");
    return r;
}
}  // namespace
int text_set(int id, std::string_view name, std::string_view path, std::string_view value)
{
    Player* p = player_of(id);
    if (!p) return InvalidHandle;
    rive::TextValueRun* r = run_of(p, name, path);
    if (!r) return NotFound;
    r->text(str(value));
    p->changed = true;
    return Ok;
}
std::string text_get(int id, std::string_view name, std::string_view path)
{
    Player* p = player_of(id);
    rive::TextValueRun* r = p ? run_of(p, name, path) : nullptr;
    return r ? r->text() : std::string();
}

namespace
{
rive::TransformComponent* node_of(Player* p, std::string_view name)
{
    auto* n = p->artboard->find<rive::TransformComponent>(str(name));
    if (!n) fail(NotFound, "the artboard has no node \"" + str(name) + "\"");
    return n;
}
}  // namespace
int node_set(int id, std::string_view name, int what, double value)
{
    Player* p = player_of(id);
    if (!p) return InvalidHandle;
    if (!std::isfinite(value)) return fail(InvalidArgument, "not a number");
    rive::TransformComponent* n = node_of(p, name);
    if (!n) return NotFound;
    const auto v = static_cast<float>(value);
    switch (what)
    {
        case 0:
        case 1:
            if (n->is<rive::Node>()) what ? n->as<rive::Node>()->y(v) : n->as<rive::Node>()->x(v);
            else if (n->is<rive::RootBone>()) what ? n->as<rive::RootBone>()->y(v) : n->as<rive::RootBone>()->x(v);
            else return fail(WrongType, "only nodes and root bones can be moved");
            break;
        case 2: n->rotation(static_cast<float>(value / kDegrees)); break;
        case 3: n->scaleX(v); break;
        case 4: n->scaleY(v); break;
        default: return fail(InvalidArgument, "this RiveNode can only be read");
    }
    p->changed = true;
    return Ok;
}
double node_get(int id, std::string_view name, int what)
{
    Player* p = player_of(id);
    rive::TransformComponent* n = p ? node_of(p, name) : nullptr;
    if (!n) return 0;
    float v = 0;
    switch (what)
    {
        case 0: v = n->is<rive::Node>() ? n->as<rive::Node>()->x() : n->is<rive::RootBone>() ? n->as<rive::RootBone>()->x() : 0.f; break;
        case 1: v = n->is<rive::Node>() ? n->as<rive::Node>()->y() : n->is<rive::RootBone>() ? n->as<rive::RootBone>()->y() : 0.f; break;
        case 2: return static_cast<double>(n->rotation()) * kDegrees;
        case 3: v = n->scaleX(); break;
        case 4: v = n->scaleY(); break;
        case 5: v = n->worldTransform()[4]; break;
        case 6: v = n->worldTransform()[5]; break;
        default: fail(InvalidArgument, "an unknown RiveNode");
    }
    return static_cast<double>(v);
}

int apply_animation(int id, std::string_view name, double time, double mix)
{
    Player* p = player_of(id);
    if (!p) return InvalidHandle;
    if (!std::isfinite(time) || !std::isfinite(mix)) return fail(InvalidArgument, "not a number");
    const auto a = p->artboard->animationNamed(str(name));
    if (!a) return fail(NotFound, "the artboard has no animation \"" + str(name) + "\"");
    a->time(static_cast<float>(time));
    a->apply(static_cast<float>(mix < 0 ? 0 : mix > 1 ? 1 : mix));
    p->artboard->advance(0.f);
    p->picture += 1;
    return Ok;
}
double get_time(int id)
{
    Player* p = player_of(id);
    return p && p->animation ? static_cast<double>(p->animation->time()) : 0.0;
}
int set_time(int id, double time)
{
    Player* p = player_of(id);
    if (!p) return InvalidHandle;
    if (!p->animation) return fail(WrongType, "only players of one animation have a time");
    if (!std::isfinite(time)) return fail(InvalidArgument, "not a number");
    p->animation->time(static_cast<float>(time));
    p->changed = true;
    return Ok;
}

// --------------------------------------------------------------------------------------------------------- view models
int bind(int id, std::string_view model, std::string_view instance)
{
    Player* p = player_of(id);
    if (!p) return InvalidHandle;
    rive::ViewModelRuntime* v = model.empty() ? p->file->defaultArtboardViewModel(p->artboard.get()) : p->file->viewModelByName(str(model));
    if (!v) return fail(NotFound, model.empty() ? "the artboard has no view model" : "the file has no view model \"" + str(model) + "\"");
    auto i = instance.empty() ? v->createDefaultInstance() : v->createInstanceFromName(str(instance));
    if (!i && instance.empty()) i = v->createInstance();
    if (!i) return fail(NotFound, "the view model has no instance \"" + str(instance) + "\"");
    p->watched.clear();
    if (p->machine) p->machine->bindViewModelInstance(i->instance());
    else p->artboard->bindViewModelInstance(i->instance());
    p->data = i;
    p->changed = true;
    return Ok;
}
namespace
{
rive::ViewModelInstanceValueRuntime* value_of(Player* p, std::string_view path)
{
    if (!p->data) { fail(NotReady, "rive_player_bind first"); return nullptr; }
    auto* v = p->data->property(str(path));
    if (!v) fail(NotFound, "the view model has no value \"" + str(path) + "\"");
    return v;
}
template <class T> T* as(rive::ViewModelInstanceValueRuntime* v) { return static_cast<T*>(v); }
}  // namespace
int data_type(int id, std::string_view path)
{
    Player* p = player_of(id);
    auto* v = p ? value_of(p, path) : nullptr;
    return v ? data_kind(v->dataType()) : 0;
}
int data_set_number(int id, std::string_view path, double value)
{
    Player* p = player_of(id);
    if (!p) return InvalidHandle;
    auto* v = value_of(p, path);
    if (!v) return p->data ? NotFound : NotReady;
    if (!std::isfinite(value)) return fail(InvalidArgument, "not a number");
    switch (v->dataType())
    {
        case rive::DataType::number: as<rive::ViewModelInstanceNumberRuntime>(v)->value(static_cast<float>(value)); break;
        case rive::DataType::boolean: as<rive::ViewModelInstanceBooleanRuntime>(v)->value(value > 0.5); break;
        case rive::DataType::color: as<rive::ViewModelInstanceColorRuntime>(v)->value(static_cast<int>(static_cast<std::uint32_t>(static_cast<std::int64_t>(value)))); break;
        case rive::DataType::trigger: if (value > 0.5) as<rive::ViewModelInstanceTriggerRuntime>(v)->trigger(); break;
        case rive::DataType::enumType:
        {
            auto* e = as<rive::ViewModelInstanceEnumRuntime>(v);
            if (value < 0 || value >= static_cast<double>(e->values().size())) return fail(InvalidArgument, "\"" + str(path) + "\" has no choice of that number");
            e->valueIndex(static_cast<std::uint32_t>(value));
            break;
        }
        default: return fail(WrongType, "\"" + str(path) + "\" is not a number");
    }
    p->changed = true;
    return Ok;
}
int data_set_text(int id, std::string_view path, std::string_view value)
{
    Player* p = player_of(id);
    if (!p) return InvalidHandle;
    auto* v = value_of(p, path);
    if (!v) return p->data ? NotFound : NotReady;
    if (v->dataType() == rive::DataType::string) as<rive::ViewModelInstanceStringRuntime>(v)->value(str(value));
    else if (v->dataType() == rive::DataType::enumType)
    {
        auto* e = as<rive::ViewModelInstanceEnumRuntime>(v);
        bool known = false;
        for (const std::string& s : e->values()) known = known || s == value;
        if (!known) return fail(InvalidArgument, "\"" + str(path) + "\" has no choice \"" + str(value) + "\"");
        e->value(str(value));
    }
    else return fail(WrongType, "\"" + str(path) + "\" is not a text");
    p->changed = true;
    return Ok;
}
double data_get_number(int id, std::string_view path)
{
    Player* p = player_of(id);
    auto* v = p ? value_of(p, path) : nullptr;
    if (!v) return 0;
    switch (v->dataType())
    {
        case rive::DataType::number: return static_cast<double>(as<rive::ViewModelInstanceNumberRuntime>(v)->value());
        case rive::DataType::boolean: return as<rive::ViewModelInstanceBooleanRuntime>(v)->value() ? 1 : 0;
        case rive::DataType::color: return static_cast<std::uint32_t>(as<rive::ViewModelInstanceColorRuntime>(v)->value());
        case rive::DataType::enumType: return as<rive::ViewModelInstanceEnumRuntime>(v)->valueIndex();
        default: fail(WrongType, "\"" + str(path) + "\" is not a number"); return 0;
    }
}
std::string data_get_text(int id, std::string_view path)
{
    Player* p = player_of(id);
    auto* v = p ? value_of(p, path) : nullptr;
    if (!v) return "";
    if (v->dataType() == rive::DataType::string) return as<rive::ViewModelInstanceStringRuntime>(v)->value();
    if (v->dataType() == rive::DataType::enumType) return as<rive::ViewModelInstanceEnumRuntime>(v)->value();
    fail(WrongType, "\"" + str(path) + "\" is not a text");
    return "";
}
int data_set_image(int id, std::string_view path, const std::uint8_t* data, std::size_t size)
{
    Player* p = player_of(id);
    if (!p) return InvalidHandle;
    auto* v = value_of(p, path);
    if (!v) return p->data ? NotFound : NotReady;
    if (v->dataType() != rive::DataType::assetImage) return fail(WrongType, "\"" + str(path) + "\" is not a picture");
    const Inside in(g_draw.get());
    const auto image = data && size ? g_factory.decodeImage({data, size}) : nullptr;
    if (!image) return fail(InvalidData, "not a picture that Rive can read (PNG, JPEG, WebP)");
    as<rive::ViewModelInstanceAssetImageRuntime>(v)->value(image.get());
    p->changed = true;
    return Ok;
}
int data_watch(int id, std::string_view path)
{
    Player* p = player_of(id);
    if (!p) return InvalidHandle;
    auto* v = value_of(p, path);
    if (!v) return p->data ? NotFound : NotReady;
    for (const Watched& w : p->watched) if (w.value == v) return Ok;
    v->clearChanges();
    p->watched.push_back({str(path), v});
    return Ok;
}

// ------------------------------------------------------------------------------------------------------------- drawing
int draw_begin(int w, int h, unsigned argb)
{
    if (!g_draw) return fail(NotReady, "rive_init was not called, or failed");
    if (g_frame.open) return fail(InvalidArgument, "the last drawing was not ended");
    if (w < 1 || h < 1 || w > kMostPixels || h > kMostPixels) return fail(InvalidArgument, "a picture of " + std::to_string(w) + " x " + std::to_string(h) + " can't be drawn");
    g_draw->enter();
    std::string why;
    if (!g_draw->target(w, h, why)) { g_draw->leave(); return fail(Graphics, why); }
    rive::gpu::RenderContext::FrameDescriptor d;
    d.renderTargetWidth = static_cast<std::uint32_t>(w);
    d.renderTargetHeight = static_cast<std::uint32_t>(h);
    d.loadAction = rive::gpu::LoadAction::clear;
    d.clearColor = argb;
    d.ditherMode = rive::gpu::DitherMode::none;
    g_draw->rive()->beginFrame(d);
    g_frame.renderer = std::make_unique<rive::RiveRenderer>(g_draw->rive());
    g_frame.open = true;
    g_frame.w = w;
    g_frame.h = h;
    return Ok;
}
int draw_player(int id, const float m[6], const float clip[4])
{
    if (!g_frame.open) return fail(InvalidArgument, "drawing was not begun");
    Player* p = player_of(id);
    if (!p) return InvalidHandle;
    for (int i = 0; i < 6; ++i) if (!std::isfinite(m[i])) return fail(InvalidArgument, "the place of the player is not a number");
    rive::Renderer& r = *g_frame.renderer;
    r.save();
    if (clip[0] > 0 || clip[1] > 0 || clip[0] + clip[2] < static_cast<float>(g_frame.w) || clip[1] + clip[3] < static_cast<float>(g_frame.h))
    {
        rive::RawPath rect;
        rect.addRect({clip[0], clip[1], clip[0] + clip[2], clip[1] + clip[3]});
        const auto path = g_factory.makeRenderPath(rect, rive::FillRule::nonZero);
        r.clipPath(path.get());
    }
    r.transform(rive::Mat2D(m[0], m[1], m[2], m[3], m[4], m[5]));
    p->artboard->draw(&r);
    r.restore();
    return Ok;
}
int draw_end()
{
    if (!g_frame.open) return fail(InvalidArgument, "drawing was not begun");
    g_frame.renderer.reset();
    g_frame.open = false;
    std::string why;
    const bool ok = g_draw->show(why);   // draw_begin entered; show leaves, as it ends in GameMaker's context
    return ok ? static_cast<int>(Ok) : fail(Graphics, why);
}
}  // namespace rv
