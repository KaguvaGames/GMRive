#define TESS_SPOKE_SOURCE M9
#ifndef _ARE_TOKEN_NAMES_PRESERVED
#define g half
#define H half2
#define A half3
#define i half4
#define N ushort
#define c float2
#define U float3
#define E5 packed_float3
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
#define e inline
#define S0(J2) thread J2&
#define q3(J2) thread J2&
#define equal(E,I) ((E)==(I))
#define notEqual(E,I) ((E)!=(I))
#define lessThan(E,I) ((E)<(I))
#define greaterThan(E,I) ((E)>(I))
#define l0(E,I) ((E)*(I))
#define inversesqrt rsqrt
#define z8(f,a) struct a{
#define ga(a) };
#define k1(a) struct a{
#define O(f,a0,a) a0 a
#define l1 };
#define P(ja,F,a,a0) a0 a=F[ja].a
#define n2 struct n0{
#define V(f,a0,a) a0 a
#define F3 [[flat]]
#define E0 [[center_no_perspective]]
#ifndef OPTIONALLY_FLAT
#define OPTIONALLY_FLAT
#endif
#define S1 d L0[[position]][[invariant]];};
#define c0(a,a0) thread a0&a=Y.a
#define g0(a)
#define C(a,a0) a0 a=Y.a
#define h5 struct J8{
#define i5 };
#define B6 struct K8{
#define C6 };
#define qa struct Cg{
#define ra };
#define M2(J,f,B0,a) constant B*a[[buffer(P0(f))]]
#define n8(f,B0,a) constant uint*a[[buffer(P0(f))]]
#define i0(a,e0) c2.a[e0]
#define i8(a,e0) c2.a[e0]
#define C8(J,f,B0,a) device B*a[[buffer(P0(f))]]
#define va(a,e0,r) c2.a[e0]=(r)
#define z4 struct L8{
#define A4 };
#define d4 struct z5{
#define e4 };
#define ka struct Dg{
#define la };
#define ma struct el{
#define na };
#define S4(a0,a,k6) a0 a[k6]
#define za threadgroup el fl
#define P1(a) fl.a
#define m7 threadgroup_barrier(mem_flags::mem_threadgroup)
#define O5 struct Ba{
#define P5 };
#define v5(J,f,a) [[texture(f)]]texture2d<uint>a
#define f7(J,f,a) [[texture(f)]]texture2d<float>a
#define c3(J,f,a) [[texture(f)]]texture2d<g>a
#define Z5(J,f,a) [[texture(f)]]texture2d<g>a
#define Y5(J,f,a) [[texture(f)]]texture1d_array<g>a
#define m4(h6,a) constexpr sampler a(filter::linear,mip_filter::none);
#define X6(h6,a) constexpr sampler a(filter::linear,mip_filter::none,address::repeat);
#define g7(J,f,a) [[sampler(f)]]sampler a;
#define C4(a) [[sampler(B4)]]sampler a;
#define E2(w0,m) N0.w0.read(J0(m))
#define i6(w0,p,m) N0.w0.sample(p,m)
#define p2(w0,p,m,f1) N0.w0.sample(p,m,level(f1))
#define j6(w0,p,m,l2) N0.w0.sample(p,m,bias(l2))
#define x9(w0,p,m) N0.w0.sample(p6.p,m)
#define J6(w0,p,m,f1) N0.w0.sample(p6.p,m,level(f1))
#define h8(w0,p,m,l2) N0.w0.sample(p6.p,m,bias(l2))
#define Q7(w0,p,R,h7,pa,f1) N0.w0.sample(p,R,h7)
#define c6 ,constant OB&j,L8 N0,J8 c2
#define G3 ,j,N0,c2
#define wa ,constant OB&j,Dg N0,Cg c2
#define xa ,j,N0,c2
#ifdef ENABLE_BASE_VERTEX
#define w1(a,h0,F,G,q) __attribute__((visibility("default"))) n0 vertex a(uint j3[[vertex_id]],uint q[[instance_id]],constant uint&gl[[buffer(P0(c8))]],constant OB&j[[buffer(P0(A3))]],L8 N0,J8 c2){uint G=j3+gl;n0 Y;
#elif defined(ENABLE_INSTANCE_INDEX)
#define w1(a,h0,F,G,q) __attribute__((visibility("default"))) n0 vertex a(uint G[[vertex_id]],uint q[[instance_id]],constant uint&hl[[buffer(P0(c8))]],constant OB&j[[buffer(P0(A3))]],constant h0*F[[buffer(0)]],L8 N0,J8 c2){q+=hl;n0 Y;
#else
#define w1(a,h0,F,G,q) __attribute__((visibility("default"))) n0 vertex a(uint G[[vertex_id]],uint q[[instance_id]],constant OB&j[[buffer(P0(A3))]],constant h0*F[[buffer(0)]],L8 N0,J8 c2){n0 Y;
#endif
#define c9(a,h0,F,I1,k0,G,q) __attribute__((visibility("default"))) n0 vertex a(uint G[[vertex_id]],uint q[[instance_id]],constant OB&j[[buffer(P0(A3))]],constant h0*F[[buffer(0)]],const device I1*k0[[buffer(2)]],L8 N0,J8 c2){n0 Y;
#define B7(a,H3,I3,Z3,p3,I1,k0,G) __attribute__((visibility("default"))) n0 vertex a(uint G[[vertex_id]],uint q[[instance_id]],constant OB&j[[buffer(P0(A3))]],constant H3*I3[[buffer(0)]],constant Z3*p3[[buffer(1)]],const device I1*k0[[buffer(2)]]){n0 Y;
#define H1(o6) Y.L0=o6;}return Y;
#if defined(RENDER_MODE_DEPTH_STENCIL)&&!defined(STENCIL_DRAW)
#if defined(DRAW_INTERIOR_TRIANGLES)||defined(FEATHER_ATLAS_BLIT)
#define Eg ,K8 c2
#else
#define Eg
#endif
#ifdef RENDER_TO_UAV
#ifdef PLS_IMPL_DEVICE_BUFFER_RASTER_ORDERED
#define G4(f,a) device uint*a[[buffer(P0(f+m5)),raster_order_group(0)]]
#else
#define G4(f,a) device uint*a[[buffer(P0(f+m5))]]
#endif
e i Fg(i k,uint il){return il!=0u?k.zyxw:k;}
#define H4(h) Fg(unpackUnorm4x8(R0.h[D0]),Gg)
#define W5(h,r) R0.h[D0]=packUnorm4x8(Fg(r,Gg))
#define kd(M0) void
#define Ca ,Z1 R0,constant uint&Gg[[buffer(P0(c8))]]
#define ld J0 D=J0(metal::floor(Z));uint D0=D.y*j.g6+D.x;
#define v2(r) }
#elif defined(DST_COLOR_FROM_TEXTURE)
#define F4(a) c3(o1,tf,a)
#define I4(a) E2(a,Z)
#define Ca
#define kd(M0) M0
#define ld
#else
#define F4(a)
#define I4(a) jl
#if defined(ENABLE_ADVANCED_BLEND)&&!defined(FIXED_FUNCTION_COLOR_OUTPUT)
#define Ca ,i jl[[color(0)]]
#else
#define Ca
#endif
#define kd(M0) M0
#define ld
#endif
#define r2(M0,a) [[early_fragment_tests]]kd(M0) __attribute__((visibility("default"))) fragment a(n0 Y[[stage_in]],constant OB&j[[buffer(P0(A3))]],z5 N0,Ba p6 Eg Ca){c Z[[maybe_unused]]=Y.L0.xy;ld
#else
#define r2(M0,a) M0 __attribute__((visibility("default"))) fragment a(n0 Y[[stage_in]],constant OB&j[[buffer(P0(A3))]],z5 N0){
#endif
#define i7(M0,a) M0 __attribute__((visibility("default"))) fragment a(n0 Y[[stage_in]],z5 N0,bool j7[[front_facing]]){
#ifndef v2
#define v2(r) return r;}
#endif
#define D7 ,constant OB&j,c Z,z5 N0,K8 c2,Ba p6
#define K3 ,j,Z,N0,c2,p6
#define l4 ,z5 N0
#define q1 ,N0
#define N6
#define K4
#ifdef PLS_IMPL_DEVICE_BUFFER
#define C2 struct Z1{
#ifdef PLS_IMPL_DEVICE_BUFFER_RASTER_ORDERED
#define U0(f,a) device uint*a[[buffer(P0(f+m5)),raster_order_group(0)]]
#define y1(f,a) device uint*a[[buffer(P0(f+m5)),raster_order_group(0)]]
#define Y2(f,a) device atomic_uint*a[[buffer(P0(f+m5)),raster_order_group(0)]]
#else
#define U0(f,a) device uint*a[[buffer(P0(f+m5))]]
#define y1(f,a) device uint*a[[buffer(P0(f+m5))]]
#define Y2(f,a) device atomic_uint*a[[buffer(P0(f+m5))]]
#endif
#define D2 };
#define r4 ,Z1 R0,uint D0
#define h2 ,R0,D0
#define d1(h) unpackUnorm4x8(R0.h[D0])
#define n1(h) R0.h[D0]
#define w3(h) atomic_load_explicit(&R0.h[D0],memory_order::memory_order_relaxed)
#define X0(h,r) R0.h[D0]=packUnorm4x8(r)
#define p1(h,r) R0.h[D0]=(r)
#define x3(h,r) atomic_store_explicit(&R0.h[D0],r,memory_order::memory_order_relaxed)
#define R2(h)
#define w2(h)
#define K5(h,R) atomic_fetch_max_explicit(&R0.h[D0],R,memory_order::memory_order_relaxed)
#define L5(h,R) atomic_fetch_add_explicit(&R0.h[D0],R,memory_order::memory_order_relaxed)
#define Q2
#define S2
#define Da(a) __attribute__((visibility("default"))) fragment a(Z1 R0,constant OB&j[[buffer(P0(A3))]],n0 Y[[stage_in]],z5 N0,Ba p6,K8 c2){c Z=Y.L0.xy;J0 D=J0(metal::floor(Z));uint D0=D.y*j.g6+D.x;
#define U1(a) void Da(a)
#define g2 }
#define v3(a) i Da(a){i q2;
#define x4 }return q2;g2
#else
#define C2 struct Z1{
#define U0(f,a) [[color(f)]]i a
#define y1(f,a) [[color(f)]]uint a
#define Y2 y1
#define D2 };
#define r4 ,thread Z1&q6,thread Z1&R0
#define h2 ,q6,R0
#define d1(h) q6.h
#define n1(h) q6.h
#define w3(h) n1
#define X0(h,r) R0.h=(r)
#define p1(h,r) R0.h=(r)
#define x3(h) p1
#define R2(h) R0.h=q6.h
#define w2(h) R0.h=q6.h
e uint m6(thread uint&C0,uint x){uint j1=C0;C0=metal::max(j1,x);return j1;}
#define K5(h,R) m6(R0.h,R)
e uint n6(thread uint&C0,uint x){uint j1=C0;C0=j1+x;return j1;}
#define L5(h,R) n6(R0.h,R)
#define Q2
#define S2
#define Da(a,...) Z1 __attribute__((visibility("default"))) fragment a(__VA_ARGS__){c Z[[maybe_unused]]=Y.L0.xy;Z1 R0;
#if defined(RENDER_MODE_DEPTH_STENCIL)&&defined(RENDER_TO_UAV)&&!defined(STENCIL_DRAW)
#define U1(a) r2(void,a)
#define g2 }
#else
#define U1(a,...) Da(a,Z1 q6,constant OB&j[[buffer(P0(A3))]],n0 Y[[stage_in]],Ba p6,z5 N0,K8 c2)
#define g2 }return R0;
#endif
#define ml(a,...) struct kl{i ll[[k(0)]];Z1 R0;};kl __attribute__((visibility("default"))) fragment a(__VA_ARGS__){c Z[[maybe_unused]]=Y.L0.xy;i q2;Z1 R0;
#define v3(a) ml(a,Z1 q6,constant OB&j[[buffer(P0(A3))]],n0 Y[[stage_in]],z5 N0,K8 c2)
#define x4 }return{.ll=q2,.R0=R0};
#endif
#ifdef COMPUTE
#define ya(a,R,k7,l7) __attribute__((visibility("default"))) kernel void a(C3 ad[[thread_position_in_grid]],C3 bd[[thread_position_in_threadgroup]],C3 G8[[threadgroup_position_in_grid]],uint T2[[thread_index_in_threadgroup]],constant OB&j[[buffer(P0(A3))]],Dg N0,Cg c2)
#endif
#define Z4 U0
#define discard discard_fragment()
using namespace metal;template<int k2>e vec<uint,k2>floatBitsToUint(vec<float,k2>x){return as_type<vec<uint,k2>>(x);}template<int k2>e vec<int,k2>floatBitsToInt(vec<float,k2>x){return as_type<vec<int,k2>>(x);}e uint floatBitsToUint(float x){return as_type<uint>(x);}e int floatBitsToInt(float x){return as_type<int>(x);}template<int k2>e vec<float,k2>uintBitsToFloat(vec<uint,k2>x){return as_type<vec<float,k2>>(x);}e float uintBitsToFloat(uint x){return as_type<float>(x);}e H unpackHalf2x16(uint x){return as_type<H>(x);}e uint packHalf2x16(H x){return as_type<uint>(x);}e i unpackUnorm4x8(uint x){return unpack_unorm4x8_to_half(x);}e uint bitfieldExtract(uint T4,int D3,int l6){return extract_bits(T4,uint(D3),uint(l6));}e uint packUnorm4x8(i x){return pack_half_to_unorm4x8(x);}e c unpackUnorm2x16(uint x){return unpack_unorm2x16_to_float(x);}e uint packUnorm2x16(c x){return pack_float_to_unorm2x16(x);}e L inverse(L F1){L md=L(F1[1][1],-F1[0][1],-F1[1][0],F1[0][0]);float nl=(md[0][0]*F1[0][0])+(md[0][1]*F1[1][0]);return md*(1/nl);}e A mix(A n,A b,e7 G1){A M8;for(int o0=0;o0<3;++o0) M8[o0]=G1[o0]?b[o0]:n[o0];return M8;}e c mix(c n,c b,k5 G1){c M8;for(int o0=0;o0<2;++o0) M8[o0]=G1[o0]?b[o0]:n[o0];return M8;}e c mix(c n,c b,float t){return mix(n,b,c(t));}e float mod(float x,float y){return fmod(x,y);}