#ifdef VERTEX
k1(h0) O(0,d,WB);O(1,d,XB);l1
#endif
n2 E0 V(0,d,f0);S1
#ifdef VERTEX
w1(HG,h0,F,G,q){P(G,F,WB,d);P(G,F,XB,d);c0(f0,d);d M;uint j0;c y0;if(ab(WB,XB,q,j0,y0,f0 G3)){B ql=i0(GB,j0*K0+2u);U x8=uintBitsToFloat(ql.xyz);y0=y0*x8.x+x8.yz;M=F9(y0,j.ng.x,j.ng.y);
#ifdef POST_INVERT_Y
M.y=-M.y;
#endif
}else{M=d(j.o3,j.o3,j.o3,j.o3);}g0(f0);H1(M);}
#endif
#ifdef FRAGMENT
#ifdef ATLAS_FEATHERED_FILL
e g n7(d T,bool rl l4){g l=r9(T q1);if(!rl) l=-l;return l;}
#endif
#ifdef ATLAS_RENDER_TARGET_R32UI_FRAMEBUFFER_FETCH
layout(location=0) inout B A0;
#ifdef ATLAS_FEATHERED_FILL
void main(){float l=uintBitsToFloat(A0.x);l+=n7(f0,gl_FrontFacing q1);A0.x=floatBitsToUint(l);}
#endif
#ifdef ATLAS_FEATHERED_STROKE
void main(){float l=uintBitsToFloat(A0.x);l=max(l,d5(f0));A0.x=floatBitsToUint(l);}
#endif
#elif defined(ATLAS_RENDER_TARGET_R8_PLS_EXT)
__pixel_localEXT Z1{layout(r32f) float A0;};
#ifdef ATLAS_FEATHERED_FILL
void main(){A0+=n7(f0,gl_FrontFacing q1);}
#endif
#ifdef ATLAS_FEATHERED_STROKE
void main(){A0=max(A0,d5(f0));}
#endif
#elif defined(ATLAS_RENDER_TARGET_R32UI_PLS_ANGLE)
layout(binding=0,r32ui) uniform highp upixelLocalANGLE A0;
#ifdef ATLAS_FEATHERED_FILL
void main(){float l=uintBitsToFloat(pixelLocalLoadANGLE(A0).x);l+=n7(f0,gl_FrontFacing q1);pixelLocalStoreANGLE(A0,B(floatBitsToUint(l)));}
#endif
#ifdef ATLAS_FEATHERED_STROKE
void main(){float l=uintBitsToFloat(pixelLocalLoadANGLE(A0).x);l=max(l,d5(f0));pixelLocalStoreANGLE(A0,B(floatBitsToUint(l)));}
#endif
#elif defined(ATLAS_RENDER_TARGET_R32I_ATOMIC_TEXTURE)
layout(binding=0,r32i) uniform highp coherent iimage2D Ea;ivec2 Hg(){return ivec2(floor(Z));}int Ig(float l){return int(l*vf);}
#ifdef ATLAS_FEATHERED_FILL
void main(){int l=Ig(n7(f0,gl_FrontFacing q1));imageAtomicAdd(Ea,Hg(),l);}
#endif
#ifdef ATLAS_FEATHERED_STROKE
void main(){int l=Ig(d5(f0));imageAtomicMax(Ea,Hg(),l);}
#endif
#elif defined(ATLAS_RENDER_TARGET_RGBA8_UNORM)
#ifdef ATLAS_FEATHERED_FILL
i7(i,LF){C(f0,d);g l=n7(f0,j7 q1);if(abs(l)>kj-1e-3){v2(l>.0?x1(.0,.0,1./255.,.0):x1(.0,.0,.0,1./255.));}else{l*=1./qc;v2(x1(max(l,.0),max(-l,.0),.0,.0));}}
#endif
#ifdef ATLAS_FEATHERED_STROKE
r2(i,MF){C(f0,d);g l=d5(f0 q1);l*=1./qc;v2(x1(l,.0,.0,.0));}
#endif
#else
#ifdef ATLAS_FEATHERED_FILL
i7(float,LF){C(f0,d);v2(n7(f0,j7 q1));}
#endif
#ifdef ATLAS_FEATHERED_STROKE
r2(float,MF){C(f0,d);v2(d5(f0 q1));}
#endif
#endif
#endif
