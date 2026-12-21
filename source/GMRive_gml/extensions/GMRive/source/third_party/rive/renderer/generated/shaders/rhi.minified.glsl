#define TESS_SPOKE_SOURCE M9
#pragma warning(disable:3550)
#pragma warning(disable:4000)
#ifndef _ARE_TOKEN_NAMES_PRESERVED
#define g half
#define H half2
#define A half3
#define i half4
#define N ushort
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
#define N ushort
#define L float2x2
#define R7 half3x3
#define S7 half2x3
#define l5 half4x4
#endif
typedef U E5;
#ifdef ENABLE_MIN_16_PRECISION
#ifdef NEEDS_USHORT_DEFINE
typedef min16uint N;
#endif
#else
#ifdef NEEDS_USHORT_DEFINE
typedef uint N;
#endif
#endif
#define Kg(E,I) E##I
#define e inline
#define S0(J2) out J2
#define q3(J2) inout J2
#define k1(a) struct a{
#define O(f,a0,a) a0 a:Kg(tn,f)
#define l1 };
#define P(ja,F,a,a0) a0 a=F.a
#define z8(f,a) cbuffer a{struct{
#define ga(a) }a;}
#define n2 struct n0{
#define E0 noperspective
#define OPTIONALLY_FLAT nointerpolation
#define F3 nointerpolation
#define V(f,a0,a) a0 a:Kg(TEXCOORD,f)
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
#define v5(J,f,a) Texture2D<B>a
#define f7(J,f,a) Texture2D<d>a
#ifdef SOURCE_TEXTURE_MSAA
#define Ai(J,f,a) Texture2DMS<i>a
#endif
#define c3(J,f,a) Texture2D<i>a
#define Z5(J,f,a) Texture2D<g>a
#define Y5(J,f,a) Texture2DArray<g>a
#define U4(f,a) SamplerState a;
#define m4 U4
#define X6 U4
#define g7(J,f,a) U4(f,a)
#define C4(a) U4(B4,a)
#ifdef wn
#define D9(a,sl,m) a.xn(m,sl)
#endif
#define E2(a,m) a[m]
#define i6(a,p,m) a.Sample(p,m)
#define p2(a,p,m,f1) a.SampleLevel(p,m,f1)
#define j6(a,p,m,l2) a.SampleBias(p,m,l2)
#define Q7(a,p,R,h7,pa,f1) a.SampleLevel(p,U(R,0.5,h7),f1)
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
#if defined(FRAGMENT)&&defined(RENDER_MODE_DEPTH_STENCIL)
#ifdef SUPPORTS_SUBPASS_LOAD
#define tl (J3+1)
#define F4(a) [[vk::input_attachment_index(tl)]]SubpassInputMS<i>a
#define I4(a) Wb(l5(a.SubpassLoad(0),a.SubpassLoad(1),a.SubpassLoad(2),a.SubpassLoad(3)),Fa)
#elif defined(SUPPORTS_MSAA_DST_TEXEL_FETCH)
#define F4(a) Texture2DMS<i>a
#define I4(a) Wb(l5(a.Load(D,0),a.Load(D,1),a.Load(D,2),a.Load(D,3)),Fa)
#else
#define F4(a) Texture2D a
#define I4(a) a[D]
#endif
#endif
#define C2
#define D2
#ifdef ENABLE_TYPED_UAV_LOAD_STORE
#define U0(f,a) i3<zn i>a
#else
#define U0(f,a) i3<uint>a
#endif
#define Z4 U0
#define y1(f,a) i3<uint>a
#define w3 n1
#define x3 p1
#if COMPILER_METAL||FORCE_ATOMIC_BUFFER
#define Y2(f,a) RWBuffer<uint>a
#define w3(h) h[D0]
#define x3(h,r) h[D0]=r
#else
#define Y2 y1
#define w3 n1
#define x3 p1
#endif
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
#define G4 U0
#define H4 d1
#define W5 X0
#if COMPILER_METAL||FORCE_ATOMIC_BUFFER
e uint m6(RWBuffer<uint>S3,uint D0,uint x){uint j1;InterlockedMax(S3[D0],x,j1);return j1;}
#define K5(h,R) m6(h,D0,R)
e uint n6(RWBuffer<uint>S3,uint D0,uint x){uint j1;InterlockedAdd(S3[D0],x,j1);return j1;}
#define L5(h,R) n6(h,D0,R)
#else
e uint m6(i3<uint>S3,d0 D,uint x){uint j1;InterlockedMax(S3[D],x,j1);return j1;}
#define K5(h,R) m6(h,D,R)
e uint n6(i3<uint>S3,d0 D,uint x){uint j1;InterlockedAdd(S3[D],x,j1);return j1;}
#define L5(h,R) n6(h,D,R)
#endif
#define R2(h)
#define w2(h)
#define c6
#define G3
#define wa
#define xa
#define l4
#define q1
#ifdef SV_INSTANCE_ID_INCLUDES_BASE
#define od
#define pd(T3) (T3)
#else
#define od uint baseInstance;
#define pd(T3) ((T3)+baseInstance)
#endif
#if defined(ENABLE_BASE_VERTEX)&&!defined(SV_VERTEX_ID_INCLUDES_BASE)
#define qd uint baseVertex;
#define rd(j3) ((j3)+baseVertex)
#else
#define qd
#define rd(j3) (j3)
#endif
#ifdef NO_VARYING
#define w1(a,h0,F,G,q) od qd d a(h0 F,uint j3:SV_VertexID,uint T3:SV_InstanceID):SV_Position{uint G=rd(j3);uint q=pd(T3);
#define H1(o6) return o6;}
#else
#define w1(a,h0,F,G,q) od qd n0 a(h0 F,uint j3:SV_VertexID,uint T3:SV_InstanceID){uint G=rd(j3);uint q=pd(T3);n0 Y;
#define c9(a,h0,F,I1,k0,G,q) n0 a(h0 F,I1 k0,uint G:SV_VertexID){n0 Y;d L0;
#define B7(a,H3,I3,Z3,p3,I1,k0,G) n0 a(H3 I3,Z3 p3,I1 k0,uint G:SV_VertexID){n0 Y;d L0;
#define H1(o6) Y.L0=o6;}return Y;
#endif
#if COMPILER_DXC&&(COMPILER_VULKAN||COMPILER_GLSL_ES3_1)
#define td(sd) (sd)
#else
#define td(sd) (!(sd))
#endif
#ifdef NO_VARYING
#define r2(M0,a) EARLYDEPTHSTENCIL M0 a(d L0:SV_Position):SV_Target{c Z=L0.xy;
#define i7(M0,a) An M0 a(d L0:SV_Position,uint Fa:SV_Coverage,bool ud:SV_IsFrontFace):SV_Target{c Z=L0.xy;bool j7=td(ud);
#else
#define r2(M0,a) EARLYDEPTHSTENCIL M0 a(n0 Y,uint Fa:SV_Coverage):SV_Target{c Z=Y.L0.xy;d0 D=d0(floor(Z));uint D0=D.y*j.g6+D.x;
#define i7(M0,a) M0 a(n0 Y,uint Fa:SV_Coverage,bool ud:SV_IsFrontFace):SV_Target{c Z=Y.L0.xy;d0 D=d0(floor(Z));uint D0=D.y*j.g6+D.x;bool j7=td(ud);
#endif
#define v2(r) return r;}
#ifdef NEEDS_CLIP_DISTANCE
#define N6 ,out d gl_ClipDistance
#define K4 ,Y.hd
#else
#define N6
#define K4
#endif
#define D7 ,c Z
#define K3 ,Z
#define r4 ,d0 D
#define h2 ,D
#define U1(a) EARLYDEPTHSTENCIL void a(n0 Y){c Z=Y.L0.xy;d0 D=d0(floor(Z));uint D0=D.y*j.g6+D.x;
#if defined(FIXED_FUNCTION_COLOR_OUTPUT)&&defined(DRAW_IMAGE_MESH)
#define g2 x4
#else
#define g2 }
#endif
#define v3(a) EARLYDEPTHSTENCIL i a(n0 Y):SV_Target{c Z=Y.L0.xy;d0 D=d0(floor(Z));uint D0=D.y*j.g6+D.x;i q2;
#define x4 }return q2;
#ifdef COMPUTE
#define ya(a,R,k7,l7) [numthreads(R,k7,l7)]void a(C3 ad:SV_DispatchThreadID,C3 bd:SV_GroupThreadID,C3 G8:SV_GroupID,uint T2:SV_GroupIndex)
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
#define M2(J,f,B0,a) StructuredBuffer<B>a
#define n8(f,B0,a) StructuredBuffer<uint>a
#define i0(a,e0) a[e0]
#define i8(a,e0) a[e0]
#define C8(J,f,B0,a) RWStructuredBuffer<B>a
#define va(a,e0,r) a[e0]=(r)
e H unpackHalf2x16(uint u){uint y=(u>>16);uint x=u&0xffffu;return H(f16tof32(x),f16tof32(y));}e uint packHalf2x16(c N1){uint x=f32tof16(N1.x);uint y=f32tof16(N1.y);return(y<<16)|x;}e i unpackUnorm4x8(uint u){B Q0=B(u&0xffu,(u>>8)&0xffu,(u>>16)&0xffu,u>>24);return i(Q0)*(1./255.);}e uint bitfieldExtract(uint T4,int D3,int l6){return(T4>>D3)&((1u<<l6)-1u);}e c unpackUnorm2x16(uint u){J0 Q0=J0(u&0xffffu,u>>16);return c(Q0)*(1./65535.);}e uint packUnorm2x16(c N1){J0 Q0=J0(round(saturate(N1)*65535.));return(Q0.y<<16)|Q0.x;}e uint packUnorm4x8(i k){B Q0=(B(saturate(k)*255.)&0xff)<<B(0,8,16,24);Q0.xy|=Q0.zw;Q0.x|=Q0.y;return Q0.x;}e L inverse(L F1){L jd=L(F1[1][1],-F1[0][1],-F1[1][0],F1[0][0]);return jd*(1./determinant(F1));}e float mix(float x,float y,float s){return lerp(x,y,s);}e c mix(c x,c y,c s){return lerp(x,y,s);}e U mix(U x,U y,U s){return lerp(x,y,s);}e d mix(d x,d y,d s){return lerp(x,y,s);}e float fract(float x){return frac(x);}e c fract(c x){return frac(x);}e U fract(U x){return frac(x);}e d fract(d x){return frac(x);}e float mod(float x,float y){return fmod(x,y);}e float k3(float x){return sign(x);}e c k3(c x){return sign(x);}e U k3(U x){return sign(x);}e d k3(d x){return sign(x);}
#define sign k3
e float l3(float x){return abs(x);}e c l3(c x){return abs(x);}e U l3(U x){return abs(x);}e d l3(d x){return abs(x);}
#define abs l3
e float m3(float x){return sqrt(x);}e c m3(c x){return sqrt(x);}e U m3(U x){return sqrt(x);}e d m3(d x){return sqrt(x);}
#define sqrt m3
