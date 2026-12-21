#define TESS_SPOKE_SOURCE N9
#pragma warning(disable:3550)
#pragma warning(disable:4000)
#ifndef _ARE_TOKEN_NAMES_PRESERVED
#define g half
#define H half2
#define A half3
#define i half4
#define c float2
#define U float3
#define d float4
#define k5 bool2
#define e7 bool3
#define A8 bool4
#define J0 uint2
#define C3 uint3
#define B uint4
#define d0 int2
#define O6 int4
#define L float2x2
#define R7 half3x3
#define S7 half2x3
#define l5 half4x4
#endif
typedef U E5;
#ifdef ENABLE_MIN_16_PRECISION
#define N min16uint
#else
#define N uint
#endif
#define e inline
#define S0(J2) out J2
#define q3(J2) inout J2
#define k1(a) struct a{
#define O(f,a0,a) a0 a:a
#define l1 };
#define P(ja,F,a,a0) a0 a=F.a
#define gd(f) register(b##f)
#define z8(f,a) cbuffer a:gd(f){struct{
#define ga(a) }a;}
#define n2 struct n0{
#define E0 noperspective
#define OPTIONALLY_FLAT nointerpolation
#define F3 nointerpolation
#define V(f,a0,a) a0 a:TEXCOORD##f
#ifdef NEEDS_CLIP_DISTANCE
#define S1 d L0:SV_Position;d hd:SV_ClipDistance;};
#else
#define S1 d L0:SV_Position;};
#endif
#define c0(a,a0) a0 a
#define g0(a) Y.a=a
#define C(a,a0) a0 a=Y.a
#ifdef VERTEX
#define z4
#define A4
#endif
#ifdef FRAGMENT
#define d4
#define e4
#endif
#ifdef COMPUTE
#define ka
#define la
#define ma
#define na
#endif
#define O5
#define P5
#define v5(J,f,a) uniform Texture2D<B>a:register(t##f)
#define f7(J,f,a) uniform Texture2D<d>a:register(t##f)
#define c3(J,f,a) uniform Texture2D<unorm d>a:register(t##f)
#define Z5(J,f,a) uniform Texture2D<g>a:register(t##f)
#define Y5(J,f,a) uniform Texture1DArray<g>a:register(t##f)
#define U4(f,a) SamplerState a:register(s##f);
#define m4 U4
#define X6 U4
#define g7(J,f,a) U4(f,a)
#define C4(a) U4(B4,a)
#define E2(a,m) a[m]
#define i6(a,p,m) a.Sample(p,m)
#define p2(a,p,m,f1) a.SampleLevel(p,m,f1)
#define j6(a,p,m,l2) a.SampleBias(p,m,l2)
#define Q7(a,p,R,h7,pa,f1) a.SampleLevel(p,c(R,h7),f1)
#define x9(w0,p,m) i6(w0,p,m)
#define J6(w0,p,m,f1) p2(w0,p,m,f1)
#define h8(w0,p,m,l2) j6(w0,p,m,l2)
#define Q2
#define S2
#ifdef ENABLE_RASTERIZER_ORDERED_VIEWS
#define i3 RasterizerOrderedTexture2D
#else
#define i3 RWTexture2D
#endif
#define C2
#ifdef ENABLE_TYPED_UAV_LOAD_STORE
#define U0(f,a) uniform i3<unorm i>a:register(u##f)
#else
#define U0(f,a) uniform i3<uint>a:register(u##f)
#endif
#define Z4 U0
#define G4 U0
#define H4 d1
#define W5 X0
#define y1(f,a) uniform i3<uint>a:register(u##f)
#define Y2 y1
#define w3 n1
#define x3 p1
#define D2
#ifdef ENABLE_TYPED_UAV_LOAD_STORE
#define d1(h) h[D]
#else
#define d1(h) unpackUnorm4x8(h[D])
#endif
#define n1(h) h[D]
#ifdef ENABLE_TYPED_UAV_LOAD_STORE
#define X0(h,r) h[D]=(r)
#else
#define X0(h,r) h[D]=packUnorm4x8(r)
#endif
#define p1(h,r) h[D]=(r)
e uint m6(i3<uint>S3,d0 D,uint x){uint j1;InterlockedMax(S3[D],x,j1);return j1;}
#define K5(h,R) m6(h,D,R)
e uint n6(i3<uint>S3,d0 D,uint x){uint j1;InterlockedAdd(S3[D],x,j1);return j1;}
#define L5(h,R) n6(h,D,R)
#define R2(h)
#define w2(h)
#define c6
#define G3
#define wa
#define xa
#define l4
#define q1
#ifdef NEEDS_CLIP_DISTANCE
#define N6 ,out d gl_ClipDistance
#define K4 ,Y.hd
#else
#define N6
#define K4
#endif
#ifdef ENABLE_BASE_VERTEX
#define w1(a,h0,F,G,q) cbuffer bl:gd(c8){uint id;uint Bg;uint a##cl;uint a##dl;}n0 main(h0 F,uint j3:SV_VertexID,uint T3:SV_InstanceID){uint q=T3+id;uint G=j3+Bg;n0 Y;
#else
#define w1(a,h0,F,G,q) cbuffer bl:gd(c8){uint id;uint Bg;uint a##cl;uint a##dl;}n0 main(h0 F,uint j3:SV_VertexID,uint T3:SV_InstanceID){uint q=T3+id;uint G=j3;n0 Y;
#endif
#define c9(a,h0,F,I1,k0,G,q) n0 main(h0 F,I1 k0,uint G:SV_VertexID){n0 Y;d L0;
#define B7(a,H3,I3,Z3,p3,I1,k0,G) n0 main(H3 I3,Z3 p3,I1 k0,uint G:SV_VertexID){n0 Y;d L0;
#define H1(o6) Y.L0=o6;}return Y;
#ifdef RENDER_MODE_DEPTH_STENCIL
#define r2(M0,a) [earlydepthstencil]M0 main(n0 Y):SV_Target{c Z=Y.L0.xy;d0 D=d0(floor(Z));
#else
#define r2(M0,a) M0 main(n0 Y):SV_Target{
#endif
#define i7(M0,a) M0 main(n0 Y,bool j7:SV_IsFrontFace):SV_Target{
#define v2(r) return r;}
#define D7 ,c Z
#define K3 ,Z
#define r4 ,d0 D
#define h2 ,D
#define U1(a) [earlydepthstencil]void main(n0 Y){c Z=Y.L0.xy;d0 D=d0(floor(Z));
#define g2 }
#define v3(a) [earlydepthstencil]i main(n0 Y):SV_Target{c Z=Y.L0.xy;d0 D=d0(floor(Z));i q2;
#define x4 }return q2;
#ifdef COMPUTE
#define ya(a,R,k7,l7) [numthreads(R,k7,l7)]void main(C3 ad:SV_DispatchThreadID,C3 bd:SV_GroupThreadID,C3 G8:SV_GroupID,uint T2:SV_GroupIndex)
#define S4(a0,a,k6) groupshared a0 a[k6]
#define za
#define P1(a) a
#define m7 GroupMemoryBarrierWithGroupSync()
#endif
#define uintBitsToFloat asfloat
#define floatBitsToInt asint
#define floatBitsToUint asuint
#define inversesqrt rsqrt
#define equal(E,I) ((E)==(I))
#define notEqual(E,I) ((E)!=(I))
#define lessThan(E,I) ((E)<(I))
#define greaterThan(E,I) ((E)>(I))
#define l0(E,I) mul(I,E)
#define h5
#define i5
#define B6
#define C6
#define qa
#define ra
#define M2(J,f,B0,a) StructuredBuffer<B>a:register(t##f)
#define n8(f,B0,a) StructuredBuffer<uint>a:register(t##f)
#define i0(a,e0) a[e0]
#define i8(a,e0) a[e0]
#define C8(J,f,B0,a) RWStructuredBuffer<B>a:register(u##f)
#define va(a,e0,r) a[e0]=(r)
e H unpackHalf2x16(uint u){uint y=(u>>16);uint x=u&0xffffu;return H(f16tof32(x),f16tof32(y));}e uint packHalf2x16(c N1){uint x=f32tof16(N1.x);uint y=f32tof16(N1.y);return(y<<16)|x;}e i unpackUnorm4x8(uint u){B Q0=B(u&0xffu,(u>>8)&0xffu,(u>>16)&0xffu,u>>24);return i(Q0)*(1./255.);}e uint bitfieldExtract(uint T4,int D3,int l6){return(T4>>D3)&((1u<<l6)-1u);}e c unpackUnorm2x16(uint u){J0 Q0=J0(u&0xffffu,u>>16);return c(Q0)*(1./65535.);}e uint packUnorm2x16(c N1){J0 Q0=J0(round(saturate(N1)*65535.));return(Q0.y<<16)|Q0.x;}e uint packUnorm4x8(i k){B Q0=(B(saturate(k)*255.)&0xff)<<B(0,8,16,24);Q0.xy|=Q0.zw;Q0.x|=Q0.y;return Q0.x;}e L inverse(L F1){L jd=L(F1[1][1],-F1[0][1],-F1[1][0],F1[0][0]);return jd*(1./determinant(F1));}e float mix(float x,float y,bool s){return s?y:x;}e c mix(c x,c y,k5 s){return s?y:x;}e U mix(U x,U y,e7 s){return s?y:x;}e d mix(d x,d y,A8 s){return s?y:x;}e g mix(g x,g y,bool s){return s?y:x;}e H mix(H x,H y,k5 s){return s?y:x;}e A mix(A x,A y,e7 s){return s?y:x;}e i mix(i x,i y,A8 s){return s?y:x;}e float mix(float x,float y,float s){return lerp(x,y,s);}e c mix(c x,c y,c s){return lerp(x,y,s);}e U mix(U x,U y,U s){return lerp(x,y,s);}e d mix(d x,d y,d s){return lerp(x,y,s);}e g mix(g x,g y,g s){return lerp(x,y,s);}e H mix(H x,H y,H s){return lerp(x,y,s);}e A mix(A x,A y,A s){return lerp(x,y,s);}e i mix(i x,i y,i s){return lerp(x,y,s);}e float fract(float x){return frac(x);}e c fract(c x){return frac(x);}e U fract(U x){return frac(x);}e d fract(d x){return frac(x);}e g fract(g x){return frac(x);}e H fract(H x){return H(frac(x));}e A fract(A x){return A(frac(x));}e i fract(i x){return i(frac(x));}e float mod(float x,float y){return fmod(x,y);}e g k3(g x){return sign(x);}e H k3(H x){return H(sign(x));}e A k3(A x){return A(sign(x));}e i k3(i x){return i(sign(x));}e float k3(float x){return sign(x);}e c k3(c x){return sign(x);}e U k3(U x){return sign(x);}e d k3(d x){return sign(x);}
#define sign k3
e g l3(g x){return abs(x);}e H l3(H x){return H(abs(x));}e A l3(A x){return A(abs(x));}e i l3(i x){return i(abs(x));}e float l3(float x){return abs(x);}e c l3(c x){return abs(x);}e U l3(U x){return abs(x);}e d l3(d x){return abs(x);}
#define abs l3
e g m3(g x){return sqrt(x);}e H m3(H x){return H(sqrt(x));}e A m3(A x){return A(sqrt(x));}e i m3(i x){return i(sqrt(x));}e float m3(float x){return sqrt(x);}e c m3(c x){return sqrt(x);}e U m3(U x){return sqrt(x);}e d m3(d x){return sqrt(x);}
#define sqrt m3
