// Windows: Rive's Direct3D 11 renderer on GameMaker's own device. Rive draws into a texture of ours, which is then copied over
// the surface that is GameMaker's target. While Rive draws, the device context has a state of its own (Direct3D 11.1), so nothing
// that GameMaker has set is touched.
#include "../rv_draw.h"

#include "rv_blit.h"

#include "rive/renderer/d3d11/render_context_d3d_impl.hpp"

#include <cstdio>
#include <d3d11_1.h>
#include <dxgi.h>
#include <wrl/client.h>

namespace rv
{
namespace
{
using Microsoft::WRL::ComPtr;

ComPtr<ID3D11Device> g_device;
ComPtr<ID3D11DeviceContext> g_context;

std::string hr_text(const char* what, HRESULT hr)
{
    char s[120];
    std::snprintf(s, sizeof s, "%s failed (0x%08lX)", what, static_cast<unsigned long>(hr));
    return s;
}

struct D3D11 final : Draw
{
    ComPtr<ID3D11Device1> dev;
    ComPtr<ID3D11DeviceContext1> ctx;
    ComPtr<ID3DDeviceContextState> ours, theirs;
    ComPtr<ID3D11VertexShader> vs;
    ComPtr<ID3D11PixelShader> ps;
    ComPtr<ID3D11SamplerState> point;
    ComPtr<ID3D11RasterizerState> rs;
    std::unique_ptr<rive::gpu::RenderContext> context;
    std::string card;
    struct Picture
    {
        int w = 0, h = 0;
        ComPtr<ID3D11Texture2D> texture;
        ComPtr<ID3D11ShaderResourceView> view;
        rive::rcp<rive::gpu::RenderTargetD3D> target;
    };
    Pictures<Picture> pictures;
    Picture* picture = nullptr;   // the one of this frame

    ~D3D11() override
    {
        // Rive lets go of its shaders and buffers, which must not be the ones in use
        if (context) context->releaseResources();
        pictures.all.clear();
        context.reset();
    }

    bool start(std::string& error) override
    {
        if (!g_device || !g_context) { error = "GameMaker does not draw with Direct3D 11"; return false; }
        if (FAILED(g_device.As(&dev)) || FAILED(g_context.As(&ctx))) { error = "Direct3D 11.1 is needed: Windows 8 or later"; return false; }
        const D3D_FEATURE_LEVEL level = dev->GetFeatureLevel();
        if (level < D3D_FEATURE_LEVEL_11_0) { error = "Rive's renderer needs a graphics card with Direct3D 11.0"; return false; }
        const UINT flags = dev->GetCreationFlags() & D3D11_CREATE_DEVICE_SINGLETHREADED ? D3D11_1_CREATE_DEVICE_CONTEXT_STATE_SINGLETHREADED : 0;
        HRESULT hr = dev->CreateDeviceContextState(flags, &level, 1, D3D11_SDK_VERSION, __uuidof(ID3D11Device1), nullptr, &ours);
        if (FAILED(hr)) { error = hr_text("CreateDeviceContextState", hr); return false; }

        hr = dev->CreateVertexShader(rv_blit_vs, sizeof rv_blit_vs, nullptr, &vs);
        if (SUCCEEDED(hr)) hr = dev->CreatePixelShader(rv_blit_ps, sizeof rv_blit_ps, nullptr, &ps);
        D3D11_SAMPLER_DESC sd{};
        sd.AddressU = sd.AddressV = sd.AddressW = D3D11_TEXTURE_ADDRESS_CLAMP;
        sd.ComparisonFunc = D3D11_COMPARISON_NEVER;
        sd.MaxLOD = D3D11_FLOAT32_MAX;
        sd.Filter = D3D11_FILTER_MIN_MAG_MIP_POINT;
        if (SUCCEEDED(hr)) hr = dev->CreateSamplerState(&sd, &point);
        D3D11_RASTERIZER_DESC rd{};
        rd.FillMode = D3D11_FILL_SOLID;
        rd.CullMode = D3D11_CULL_NONE;
        rd.DepthClipEnable = TRUE;
        if (SUCCEEDED(hr)) hr = dev->CreateRasterizerState(&rd, &rs);
        if (FAILED(hr)) { error = hr_text("making the shaders", hr); return false; }

        ComPtr<IDXGIDevice> dxgi;
        ComPtr<IDXGIAdapter> adapter;
        DXGI_ADAPTER_DESC desc{};
        rive::gpu::D3DContextOptions options;
        options.shaderCompilationMode = rive::gpu::ShaderCompilationMode::alwaysSynchronous;
        if (SUCCEEDED(dev.As(&dxgi)) && SUCCEEDED(dxgi->GetAdapter(&adapter)) && SUCCEEDED(adapter->GetDesc(&desc)))
        {
            options.isIntel = desc.VendorId == 0x163C || desc.VendorId == 0x8086 || desc.VendorId == 0x8087;
            char s[512] = {};
            WideCharToMultiByte(CP_UTF8, 0, desc.Description, -1, s, sizeof s - 1, nullptr, nullptr);
            card = s;
        }
        const Swap swap(*this);
        context = rive::gpu::RenderContextD3DImpl::MakeContext(g_device, g_context, options);
        if (!context) { error = "Rive's Direct3D 11 renderer did not start"; return false; }
        return true;
    }
    rive::gpu::RenderContext* rive() override { return context.get(); }

    // Our state in the device context, GameMaker's again at the end of the scope
    struct Swap
    {
        D3D11& d;
        ComPtr<ID3DDeviceContextState> was;
        explicit Swap(D3D11& draw) : d(draw) { d.ctx->SwapDeviceContextState(d.ours.Get(), &was); }
        ~Swap() { d.ctx->SwapDeviceContextState(was.Get(), nullptr); }
        Swap(const Swap&) = delete;
        Swap& operator=(const Swap&) = delete;
    };

    rive::gpu::RenderTarget* target(int width, int height, std::string& error) override
    {
        picture = pictures.find(width, height);
        if (picture) return picture->target.get();
        auto p = std::make_unique<Picture>();
        p->w = width;
        p->h = height;
        D3D11_TEXTURE2D_DESC d{};
        d.Width = static_cast<UINT>(width);
        d.Height = static_cast<UINT>(height);
        d.MipLevels = d.ArraySize = 1;
        d.Format = DXGI_FORMAT_R8G8B8A8_UNORM;
        d.SampleDesc.Count = 1;
        d.Usage = D3D11_USAGE_DEFAULT;
        d.BindFlags = D3D11_BIND_RENDER_TARGET | D3D11_BIND_SHADER_RESOURCE | D3D11_BIND_UNORDERED_ACCESS;
        HRESULT hr = dev->CreateTexture2D(&d, nullptr, &p->texture);
        if (SUCCEEDED(hr)) hr = dev->CreateShaderResourceView(p->texture.Get(), nullptr, &p->view);
        if (FAILED(hr)) { error = hr_text("making the picture", hr); return nullptr; }
        p->target = context->static_impl_cast<rive::gpu::RenderContextD3DImpl>()->makeRenderTarget(d.Width, d.Height);
        p->target->setTargetTexture(p->texture);
        picture = pictures.add(std::move(p));
        return picture->target.get();
    }

    bool show(std::string& error) override
    {
        ComPtr<ID3D11RenderTargetView> out;
        ctx->OMGetRenderTargets(1, &out, nullptr);
        D3D11_TEXTURE2D_DESC td{};
        if (out)
        {
            ComPtr<ID3D11Resource> res;
            ComPtr<ID3D11Texture2D> t;
            out->GetResource(&res);
            if (SUCCEEDED(res.As(&t))) t->GetDesc(&td);
        }
        const Swap swap(*this);
        // even without a surface: Rive's frame has to end
        ctx->ClearState();
        rive::gpu::RenderContext::FlushResources f;
        f.renderTarget = picture->target.get();
        context->flush(f);
        ctx->ClearState();
        if (!td.Width) { error = "no surface is the target"; return false; }
        ID3D11RenderTargetView* o = out.Get();
        ctx->OMSetRenderTargets(1, &o, nullptr);
        const D3D11_VIEWPORT vp{0, 0, static_cast<float>(td.Width), static_cast<float>(td.Height), 0, 1};
        ctx->RSSetViewports(1, &vp);
        ctx->RSSetState(rs.Get());
        ctx->IASetPrimitiveTopology(D3D11_PRIMITIVE_TOPOLOGY_TRIANGLELIST);
        ctx->VSSetShader(vs.Get(), nullptr, 0);
        ctx->PSSetShader(ps.Get(), nullptr, 0);
        ctx->PSSetSamplers(0, 1, point.GetAddressOf());
        ctx->PSSetShaderResources(0, 1, picture->view.GetAddressOf());
        ctx->Draw(3, 0);
        ctx->ClearState();   // nothing of GameMaker's stays bound in our state
        const HRESULT hr = dev->GetDeviceRemovedReason();
        if (FAILED(hr)) { error = hr_text("Direct3D", hr); return false; }
        return true;
    }
    std::string name() override { return "Rive Renderer, Direct3D 11, " + card; }
};
}  // namespace

std::unique_ptr<Draw> make_draw() { return std::make_unique<D3D11>(); }
bool set_graphics(void* device, void* context)
{
    auto* d = static_cast<ID3D11Device*>(device);
    auto* c = static_cast<ID3D11DeviceContext*>(context);
    if (g_device.Get() == d && g_context.Get() == c) return false;
    g_device = d;
    g_context = c;
    return true;
}
}  // namespace rv
