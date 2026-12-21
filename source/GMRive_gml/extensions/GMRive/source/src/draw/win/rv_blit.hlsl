// Copies a picture over a render target. No vertex buffer. tools/make_d3d_shaders.py compiles it into rv_blit.h
Texture2D picture : register(t0);
SamplerState smp : register(s0);

struct V
{
    float4 pos : SV_Position;
    float2 uv : TEXCOORD0;
};

V vs_main(uint id : SV_VertexID)
{
    V o;
    o.uv = float2((id << 1) & 2, id & 2);
    o.pos = float4(o.uv * float2(2, -2) + float2(-1, 1), 0, 1);
    return o;
}

float4 ps_main(V i) : SV_Target
{
    return picture.Sample(smp, i.uv);
}
