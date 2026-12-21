#define Mb
#ifndef GLSL_VERSION
#define GLSL_VERSION __VERSION__
#endif
#if defined(TARGET_SPIRV)&&!defined(TESS_SPOKE_SOURCE)
#ifdef TARGET_WGSL
#define TESS_SPOKE_SOURCE M9
#else
#define TESS_SPOKE_SOURCE N9
#endif
#endif
#define c vec2
#define U vec3
#define E5 vec3
#define d vec4
#define g mediump float
#define H mediump vec2
#define A mediump vec3
#define i mediump vec4
#define R7 mediump mat3x3
#define S7 mediump mat2x3
#define l5 mediump mat4x4
#define d0 ivec2
#define O6 ivec4
#define J0 uvec2
#define C3 uvec3
#define B uvec4
#define N mediump uint
#define k5 bvec2
#define e7 bvec3
#define A8 bvec4
#define L mat2
#define e
#define S0(J2) out J2
#define q3(J2) inout J2
#ifdef GL_ANGLE_base_vertex_base_instance_shader_builtin
#extension GL_ANGLE_base_vertex_base_instance_shader_builtin:require
#endif
#ifdef ENABLE_KHR_BLEND
#extension GL_KHR_blend_equation_advanced:require
#endif
#ifdef ATLAS_RENDER_TARGET_R32UI_FRAMEBUFFER_FETCH
#extension GL_EXT_shader_framebuffer_fetch:require
#elif defined(ATLAS_RENDER_TARGET_R8_PLS_EXT)
#extension GL_EXT_shader_pixel_local_storage:require
#elif defined(ATLAS_RENDER_TARGET_R32UI_PLS_ANGLE)
#extension GL_ANGLE_shader_pixel_local_storage:require
#elif defined(ATLAS_RENDER_TARGET_R32I_ATOMIC_TEXTURE)
#ifdef GL_ARB_shader_image_load_store
#extension GL_ARB_shader_image_load_store:require
#endif
#ifdef GL_OES_shader_image_atomic
#extension GL_OES_shader_image_atomic:require
#endif
#endif
#if defined(RENDER_MODE_DEPTH_STENCIL)&&defined(ENABLE_CLIP_RECT)&&defined(GL_ES)&&!defined(DISABLE_CLIP_DISTANCE_FOR_UBERSHADERS)
#ifdef GL_EXT_clip_cull_distance
#extension GL_EXT_clip_cull_distance:require
#elif defined(GL_ANGLE_clip_cull_distance)
#extension GL_ANGLE_clip_cull_distance:require
#endif
#endif
#if GLSL_VERSION>=310
#define z8(f,a) layout(binding=f,std140) uniform a{
#else
#define z8(f,a) layout(std140) uniform a{
#endif
#define ga(a) }a;
#define k1(a)
#define O(f,a0,a) layout(location=f) in a0 a
#define l1
#define P(ja,F,a,a0)
#ifdef VERTEX
#if GLSL_VERSION>=310
#define V(f,a0,a) layout(location=f) out a0 a
#else
#define V(f,a0,a) out a0 a
#endif
#else
#if GLSL_VERSION>=310
#define V(f,a0,a) layout(location=f) in a0 a
#else
#define V(f,a0,a) in a0 a
#endif
#endif
#define F3 flat
#define n2
#define S1
#ifdef TARGET_SPIRV
#define E0
#else
#ifdef GL_NV_shader_noperspective_interpolation
#extension GL_NV_shader_noperspective_interpolation:require
#define E0 noperspective
#else
#define E0
#endif
#endif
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
#ifdef TARGET_SPIRV
#define v5(J,f,a) layout(set=J,binding=f) uniform highp utexture2D a
#define f7(J,f,a) layout(set=J,binding=f) uniform highp texture2D a
#define c3(J,f,a) layout(set=J,binding=f) uniform mediump texture2D a
#define Z5(J,f,a) layout(binding=f) uniform mediump texture2D a
#define Yc(J,f,a) layout(binding=f) uniform highp utexture2D a
#if defined(FRAGMENT)&&defined(RENDER_MODE_DEPTH_STENCIL)
#endif
#elif GLSL_VERSION>=310
#define v5(J,f,a) layout(binding=f) uniform highp usampler2D a
#define f7(J,f,a) layout(binding=f) uniform highp sampler2D a
#define c3(J,f,a) layout(binding=f) uniform mediump sampler2D a
#define Z5(J,f,a) layout(binding=f) uniform mediump sampler2D a
#define Yc(J,f,a) layout(binding=f) uniform highp usampler2D a
#else
#define v5(J,f,a) uniform highp usampler2D a
#define f7(J,f,a) uniform highp sampler2D a
#define c3(J,f,a) uniform mediump sampler2D a
#define Z5(J,f,a) uniform mediump sampler2D a
#define Yc(J,f,a) uniform highp usampler2D a
#endif
#ifdef TARGET_SPIRV
#define g7(J,f,a) layout(set=J,binding=f) uniform mediump sampler a;
#ifdef USE_WEBGPU_SAMPLERS
#define m4(h6,a) layout(set=xj,binding=h6) uniform mediump sampler a;
#define X6 m4
#define C4(a) g7(N5,wj,a)
#else
#define m4(h6,a) layout(set=o1,binding=h6) uniform mediump sampler a;
#define X6 m4
#define C4(a) g7(N5,B4,a)
#endif
#define i6(a,p,m) texture(sampler2D(a,p),m)
#define p2(a,p,m,f1) textureLod(sampler2D(a,p),m,f1)
#define j6(a,p,m,l2) texture(sampler2D(a,p),m,l2)
#if defined(FRAGMENT)&&defined(RENDER_MODE_DEPTH_STENCIL)&&defined(MSAA_DST_COLOR)
#extension GL_OES_sample_variables:require
#endif
#else
#define m4(h6,a)
#define X6(h6,a)
#define g7(J,f,a)
#define C4(a)
#define i6(a,p,m) texture(a,m)
#define p2(a,p,m,f1) textureLod(a,m,f1)
#define j6(a,p,m,l2) texture(a,m,l2)
#endif
#define x9(w0,p,m) i6(w0,p,m)
#define J6(w0,p,m,f1) p2(w0,p,m,f1)
#define h8(w0,p,m,l2) j6(w0,p,m,l2)
#define Y5(J,f,a) Z5(J,f,a)
#define Q7(a,p,R,h7,pa,f1) p2(a,p,c(R,pa),f1)
#define Uk(J,f,a) v5(J,f,a)
#define l4
#define q1
#define E2(a,m) texelFetch(a,m,0)
#ifdef TARGET_SPIRV
#elif GLSL_VERSION>=310
#else
#endif
#define h5
#define i5
#define B6
#define C6
#define qa
#define ra
#ifdef DISABLE_SHADER_STORAGE_BUFFERS
#define M2(J,f,B0,a) v5(J,f,a)
#define n8(f,B0,a) Yc(o1,f,a)
#define i0(a,e0) E2(a,d0((e0)&dc,(e0)>>cc))
#define i8(a,e0) E2(a,d0((e0)&dc,(e0)>>cc)).x
#else
#ifdef GL_ARB_shader_storage_buffer_object
#extension GL_ARB_shader_storage_buffer_object:require
#endif
#ifdef TARGET_SPIRV
#define M2(J,f,B0,a) layout(std430,set=J,binding=f) readonly buffer B0{B A1[];}a
#else
#define M2(J,f,B0,a) layout(std430,binding=f) readonly buffer B0{B A1[];}a
#endif
#define n8(f,B0,a) layout(std430,binding=f) readonly buffer B0{uint A1[];}a
#define i0(a,e0) a.A1[e0]
#define i8(a,e0) a.A1[e0]
#endif
#ifndef DISABLE_SHADER_STORAGE_BUFFERS
#ifdef TARGET_SPIRV
#define C8(J,f,B0,a) layout(std430,set=J,binding=f) writeonly buffer B0{B A1[];}a
#else
#define C8(J,f,B0,a) layout(std430,binding=f) writeonly buffer B0{B A1[];}a
#endif
#define va(a,e0,r) a.A1[e0]=(r)
#endif
#ifdef PLS_IMPL_STORAGE_BUFFER
#define U1(a) void main(){d0 D=ivec2(floor(Z));int D0=int(Pk(uvec2(D),(j.g6+(rc-1u))&~(rc-1u)));
#define g2 }
#define r4 ,int D0
#define h2 ,D0
#ifdef TARGET_WGSL
#define Y2(f,a) layout(std430,set=N3,binding=f) buffer a##vg{uint A1[];}a
#elif defined(TARGET_SPIRV)
#define Y2(f,a) layout(std430,set=N3,binding=f) coherent buffer a##vg{uint A1[];}a
#else
#define Y2(f,a) layout(std430,binding=f) coherent buffer a##vg{uint A1[];}a
#endif
#define G4 Y2
#define w3(h) h.A1[D0]
#define x3(h,r) h.A1[D0]=r
#define H4(h) unpackUnorm4x8(w3(h))
#define W5(h,r) x3(h,packUnorm4x8(r))
#define K5(h,R) atomicMax(h.A1[D0],R)
#define L5(h,R) atomicAdd(h.A1[D0],R)
#elif defined(PLS_IMPL_STORAGE_TEXTURE)||defined(USING_PLS_STORAGE_TEXTURES)
#ifdef GL_ARB_shader_image_load_store
#extension GL_ARB_shader_image_load_store:require
#endif
#define U1(a) void main(){d0 D=ivec2(floor(Z));
#define g2 }
#define r4 ,d0 D
#define h2 ,D
#ifdef TARGET_SPIRV
#define G4(f,a) layout(set=N3,binding=f,rgba8) uniform mediump coherent image2D a
#define Y2(f,a) layout(set=N3,binding=f,r32ui) uniform highp coherent uimage2D a
#define wg(f,a) layout(set=N3,binding=f,rgb10_a2) uniform mediump coherent image2D a
#else
#define G4(f,a) layout(binding=f,rgba8) uniform mediump coherent image2D a
#define Y2(f,a) layout(binding=f,r32ui) uniform highp coherent uimage2D a
#define wg(f,a) layout(binding=f,rgb10_a2) uniform mediump coherent image2D a;
#endif
#define w3(h) imageLoad(h,D).x
#define x3(h,r) imageStore(h,D,uvec4(r))
#define H4(h) imageLoad(h,D)
#define W5(h,r) imageStore(h,D,r)
#define K5(h,R) imageAtomicMax(h,D,R)
#define L5(h,R) imageAtomicAdd(h,D,R)
#else
#define U1(a) void main()
#define g2
#define r4
#define h2
#endif
#ifdef PLS_IMPL_ANGLE
#extension GL_ANGLE_shader_pixel_local_storage:require
#define C2
#define U0(f,a) layout(binding=f,rgba8) uniform mediump pixelLocalANGLE a
#define y1(f,a) layout(binding=f,r32ui) uniform highp upixelLocalANGLE a
#define D2
#define d1(h) pixelLocalLoadANGLE(h)
#define n1(h) pixelLocalLoadANGLE(h).x
#define X0(h,r) pixelLocalStoreANGLE(h,r)
#define p1(h,r) pixelLocalStoreANGLE(h,uvec4(r))
#define R2(h)
#define w2(h)
#define Q2
#define S2
#endif
#ifdef PLS_IMPL_EXT_NATIVE
#ifdef FIXED_FUNCTION_COLOR_OUTPUT
#extension GL_EXT_shader_pixel_local_storage2:require
#else
#extension GL_EXT_shader_pixel_local_storage:require
#endif
#define C2 __pixel_localEXT Z1{
#define U0(f,a) layout(rgba8) mediump vec4 a
#define sc(f,a) layout(rgb10_a2) mediump vec4 a
#define y1(f,a) layout(r32ui) highp uint a
#define D2 };
#define d1(h) h
#define n1(h) h
#define X0(h,r) h=(r)
#define p1(h,r) h=(r)
#define R2(h) h=h
#define w2(h) h=h
#define Q2
#define S2
#ifdef FIXED_FUNCTION_COLOR_OUTPUT
#define v3(a) layout(location=0,rgba8) out i q2;U1(a)
#endif
#endif
#if defined(PLS_IMPL_STORAGE_TEXTURE)||defined(PLS_IMPL_STORAGE_BUFFER)
#define C2
#define D2
#define U0 G4
#define y1 Y2
#define sc wg
#define d1 H4
#define X0 W5
#define n1 w3
#define p1 x3
#define R2(h)
#define w2(h)
#if defined(GL_ARB_fragment_shader_interlock)
#extension GL_ARB_fragment_shader_interlock:require
#define Q2 beginInvocationInterlockARB()
#define S2 endInvocationInterlockARB()
#elif defined(GL_INTEL_fragment_shader_ordering)
#extension GL_INTEL_fragment_shader_ordering:require
#define Q2 beginFragmentShaderOrderingINTEL()
#define S2
#else
#define Q2
#define S2
#endif
#endif
#ifdef PLS_IMPL_SUBPASS_LOAD
#define C2
#define Z4(f,a) layout(input_attachment_index=f,binding=f,set=N3) uniform mediump subpassInput D8##a
#define Vk(f,a) layout(location=f) out mediump vec4 a
#define U0(f,a) Z4(f,a);Vk(f,a)
#define y1(f,a) layout(input_attachment_index=f,binding=f,set=N3) uniform highp usubpassInput D8##a;layout(location=f) out highp uvec4 a
#define D2
#define d1(h) subpassLoad(D8##h)
#define n1(h) subpassLoad(D8##h).x
#define X0(h,r) h=(r)
#define p1(h,r) h.x=(r)
#define R2(h) X0(h,subpassLoad(D8##h))
#define w2(h) p1(h,subpassLoad(D8##h).x)
#define Q2
#define S2
#endif
#ifdef PLS_IMPL_NONE
#define C2
#define U0(f,a) layout(location=f) out mediump vec4 a
#define y1(f,a) layout(location=f) out highp uvec4 a
#define D2
#define d1(h) vec4(0)
#define n1(h) 0u
#define X0(h,r) h=(r)
#define p1(h,r) h.x=(r)
#define R2(h) h=vec4(0)
#define w2(h) h.x=0u
#define Q2
#define S2
#endif
#ifndef Z4
#define Z4 U0
#endif
#ifdef TARGET_SPIRV
#define Zc gl_VertexIndex
#ifdef ENABLE_INSTANCE_INDEX
#define E8 gl_InstanceIndex
#else
#define E8 0
#endif
#else
#ifdef ENABLE_BASE_VERTEX
uniform highp int CF;
#define Zc (gl_VertexID+CF)
#else
#define Zc gl_VertexID
#endif
#ifdef ENABLE_INSTANCE_INDEX
#ifdef BASE_INSTANCE_UNIFORM_NAME
uniform highp int BASE_INSTANCE_UNIFORM_NAME;
#define E8 (gl_InstanceID+BASE_INSTANCE_UNIFORM_NAME)
#else
#define E8 (gl_InstanceID+gl_BaseInstance)
#endif
#else
#define E8 0
#endif
#endif
#define c6
#define G3
#define wa
#define xa
#define N6
#define K4
#define w1(a,h0,F,i4,T6) void main(){int i4=Zc;int T6=E8;
#define c9(a,h0,F,I1,k0,i4,T6) w1(a,h0,F,i4,T6)
#define B7(a,H3,I3,Z3,p3,I1,k0,i4) w1(a,H3,I3,i4,T6)
#define c0(a,a0)
#define g0(a)
#define C(a,a0)
#define H1(L0) gl_Position=L0;}
#define r2(M0,a) layout(location=0) out M0 Wk;void main()
#define i7(M0,a) r2(M0,a)
#define j7 gl_FrontFacing
#define v2(r) Wk=r
#define Z gl_FragCoord.xy
#define D7
#define K3
#if defined(PLS_IMPL_STORAGE_TEXTURE)||defined(PLS_IMPL_STORAGE_BUFFER)
#define Af(F8,h,r) if(!(F8)){X0(h,r);}
#define zf(F8,h,r) if(!(F8)){p1(h,r);}
#else
#define Af(F8,h,r) X0(h,r);
#define zf(F8,h,r) p1(h,r);
#endif
#ifndef v3
#define v3(a) layout(location=0) out i q2;U1(a)
#endif
#define x4 g2
#if defined(TARGET_SPIRV)&&!defined(TARGET_WGSL)
#ifdef MSAA_DST_COLOR
#define F4(a) layout(input_attachment_index=0,binding=J3,set=N3) uniform mediump subpassInputMS a
#define I4(a) Wb(mat4(subpassLoad(a,0),subpassLoad(a,1),subpassLoad(a,2),subpassLoad(a,3)),gl_SampleMaskIn[0])
#else
#define F4(a) layout(input_attachment_index=0,binding=J3,set=N3) uniform mediump subpassInput a
#define I4(a) subpassLoad(a)
#endif
#else
#define F4(a) c3(o1,tf,a)
#define I4(a) texelFetch(a,ivec2(floor(Z.xy)),0)
#endif
#ifdef COMPUTE
#define ad gl_GlobalInvocationID
#define bd gl_LocalInvocationID
#define G8 gl_WorkGroupID
#define T2 gl_LocalInvocationIndex
#define ya(a,R,k7,l7) layout(local_size_x=R,local_size_y=k7,local_size_z=l7) in;void main()
#define S4(a0,a,k6) shared a0 a[k6]
#define za
#define P1(a) a
#define m7 memoryBarrierShared();barrier()
#endif
#define l0(E,I) ((E)*(I))
precision highp float;precision highp int;
#if GLSL_VERSION<310
e i Xk(uint u){B Q0=B(u&0xffu,(u>>8)&0xffu,(u>>16)&0xffu,u>>24);return d(Q0)*(1./255.);}
#define unpackUnorm4x8 Xk
#endif
#ifndef TARGET_SPIRV
e uint Yk(uint T4,int D3,int l6){return(T4>>D3)&((1u<<l6)-1u);}
#define bitfieldExtract Yk
#endif
