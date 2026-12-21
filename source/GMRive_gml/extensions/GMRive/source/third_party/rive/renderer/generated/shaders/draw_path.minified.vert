#undef Q3
#ifdef ENABLE_FEATHER
#define Q3 d
#else
#define Q3 H
#endif
#ifdef VERTEX
k1(h0)
#if defined(DRAW_INTERIOR_TRIANGLES)||defined(FEATHER_ATLAS_BLIT)
O(0,E5,RB);
#else
O(0,d,WB);O(1,d,XB);
#endif
l1
#endif
n2 E0 V(0,d,T0);
#ifdef FEATHER_ATLAS_BLIT
E0 V(1,c,X2);
#elif!defined(RENDER_MODE_DEPTH_STENCIL)
#ifdef DRAW_INTERIOR_TRIANGLES
OPTIONALLY_FLAT V(1,g,A2);
#else
E0 V(2,Q3,f0);
#endif
OPTIONALLY_FLAT V(3,g,G0);
#endif
#ifdef ENABLE_CLIPPING
#ifdef FEATHER_ATLAS_BLIT
OPTIONALLY_FLAT V(4,g,k4);
#else
OPTIONALLY_FLAT V(4,H,G2);
#endif
#endif
#if defined(ENABLE_CLIP_RECT)&&!defined(RENDER_MODE_DEPTH_STENCIL)
E0 V(5,d,i1);
#endif
#ifdef ENABLE_ADVANCED_BLEND
OPTIONALLY_FLAT V(6,g,Y0);
#endif
#ifdef ENABLE_MODULATED_IMAGE
E0 V(7,U,v1);
#endif
S1
#ifdef VERTEX
w1(YB,h0,F,G,q){
#if defined(DRAW_INTERIOR_TRIANGLES)||defined(FEATHER_ATLAS_BLIT)
P(G,F,RB,U);
#else
P(G,F,WB,d);P(G,F,XB,d);
#endif
c0(T0,d);
#if defined(ENABLE_MODULATED_IMAGE)
c0(v1,U);
#endif
#ifdef FEATHER_ATLAS_BLIT
c0(X2,c);
#elif!defined(RENDER_MODE_DEPTH_STENCIL)
#ifdef DRAW_INTERIOR_TRIANGLES
c0(A2,g);
#else
c0(f0,Q3);
#endif
c0(G0,g);
#endif
#ifdef ENABLE_CLIPPING
#ifdef FEATHER_ATLAS_BLIT
c0(k4,g);
#else
c0(G2,H);
#endif
#endif
#if defined(ENABLE_CLIP_RECT)&&!defined(RENDER_MODE_DEPTH_STENCIL)
c0(i1,d);
#endif
#ifdef ENABLE_ADVANCED_BLEND
c0(Y0,g);
#endif
bool If=false;uint j0;c y0;
#ifdef RENDER_MODE_DEPTH_STENCIL
N V6;
#endif
#ifdef FEATHER_ATLAS_BLIT
y0=ce(RB,j0,
#ifdef RENDER_MODE_DEPTH_STENCIL
V6,
#endif
X2 G3);
#elif defined(DRAW_INTERIOR_TRIANGLES)
y0=de(RB,j0
#ifdef RENDER_MODE_DEPTH_STENCIL
,V6
#else
,A2
#endif
G3);
#else
d T;If=!ab(WB,XB,q,j0,y0
#ifndef RENDER_MODE_DEPTH_STENCIL
,T
#else
,V6
#endif
G3);
#ifndef RENDER_MODE_DEPTH_STENCIL
#ifdef ENABLE_FEATHER
f0=T;
#else
f0.xy=a9(T.xy);
#endif
#endif
#endif
J0 K1=i0(GB,j0*K0+1u).zw;
#if!defined(FEATHER_ATLAS_BLIT)&&!defined(RENDER_MODE_DEPTH_STENCIL)
G0=I9(j0,j.M6);if((K1.x&ub)!=0u) G0=-G0;
#endif
uint B2=K1.x&0xfu;
#ifdef ENABLE_CLIPPING
if(ENABLE_CLIPPING){uint ok=(B2==k9?K1.y:K1.x)>>16;g D1=I9(ok,j.M6);if(B2==k9) D1=-D1;
#ifdef FEATHER_ATLAS_BLIT
k4=D1;
#else
G2.x=D1;
#endif
}
#endif
#ifdef ENABLE_ADVANCED_BLEND
if(ENABLE_ADVANCED_BLEND){Y0=float((K1.x>>4)&0xfu);}
#endif
c p0=y0;
#ifdef ENABLE_RENDER_TARGET_BOTTOM_UP
if(j.lb!=0u){p0.y=float(j.mb)-p0.y;}
#endif
#ifdef ENABLE_CLIP_RECT
if(ENABLE_CLIP_RECT){L M3=m1(uintBitsToFloat(i0(GB,j0*K0+5u)));d g4=uintBitsToFloat(i0(GB,j0*K0+6u));
#ifndef RENDER_MODE_DEPTH_STENCIL
i1=d9(M3,g4.xy,p0);
#else
Vb(M3,g4.xy,p0 K4);
#endif
}
#endif
if(B2==vb){T0=d(unpackUnorm4x8(K1.y));}
#if defined(ENABLE_CLIPPING)&&!defined(FEATHER_ATLAS_BLIT)
else if(ENABLE_CLIPPING&&B2==k9){g U5=I9(K1.x>>16,j.M6);G2.y=U5;}
#endif
else{L Ac=m1(uintBitsToFloat(i0(GB,j0*K0+3u)));d k8=uintBitsToFloat(i0(GB,j0*K0+4u));float w4=uintBitsToFloat(K1.y);T0=nb(p0,Ac,k8.xy,k8.zw,B2,w4,1.0);}
#if defined(ENABLE_MODULATED_IMAGE)
if(ENABLE_MODULATED_IMAGE&&(K1.x&qf)!=0u){L Bc=m1(uintBitsToFloat(i0(GB,j0*K0+7u)));d l8=uintBitsToFloat(i0(GB,j0*K0+8u));c B3=l0(Bc,p0)+l8.xy;float Cc=1.+l8.z;v1=U(B3.x,B3.y,Cc);}else{v1=U(0.0,0.0,0.0);}
#endif
d M;if(!If){M=p4(y0);
#ifdef POST_INVERT_Y
M.y=-M.y;
#endif
#ifdef RENDER_MODE_DEPTH_STENCIL
M.z=J9(V6,0xffu);
#endif
}else{M=d(j.o3,j.o3,j.o3,j.o3);}g0(T0);
#if defined(ENABLE_MODULATED_IMAGE)
g0(v1);
#endif
#ifdef FEATHER_ATLAS_BLIT
g0(X2);
#elif!defined(RENDER_MODE_DEPTH_STENCIL)
#ifdef DRAW_INTERIOR_TRIANGLES
g0(A2);
#else
g0(f0);
#endif
g0(G0);
#endif
#ifdef ENABLE_CLIPPING
#ifdef FEATHER_ATLAS_BLIT
g0(k4);
#else
g0(G2);
#endif
#endif
#if defined(ENABLE_CLIP_RECT)&&!defined(RENDER_MODE_DEPTH_STENCIL)
g0(i1);
#endif
#ifdef ENABLE_ADVANCED_BLEND
g0(Y0);
#endif
H1(M);}
#endif
#ifdef FRAGMENT
B6 C6 e i T9(
#ifdef ENABLE_MODULATED_IMAGE
U Gc,
#endif
#ifdef ENABLE_ADVANCED_BLEND
N f2,
#endif
d aa D7){
#ifdef ENABLE_ADVANCED_BLEND
bool N2=ENABLE_ADVANCED_BLEND&&f2!=E3;
#else
const bool N2=false;
#endif
i k;if(aa.w>=.0){k=e5(aa);}else{c Cb=Db(aa,j.m9,j.n9);k=p2(BD,o9,Cb,.0);if(!N2){g w4=Hf(aa);k.xyz*=k.w;k.w*=w4;}}
#if defined(ENABLE_MODULATED_IMAGE)
if(ENABLE_MODULATED_IMAGE&&Gc.z>0.0){g Dc=Gc.z-1.;i W1=J6(DC,M5,Gc.xy,Dc);if(N2) W1=x1(A6(W1),W1.w);k*=W1;}
#endif
return k;}
#if!defined(DRAW_INTERIOR_TRIANGLES)&&!defined(FEATHER_ATLAS_BLIT)
e g Jf(Q3 T l4){
#ifdef ENABLE_FEATHER
if(ENABLE_FEATHER&&ke(T)) return d5(T q1);else
#endif
return min(T.x,T.y);}e g Kf(Q3 T l4){
#if defined(ENABLE_FEATHER)
if(ENABLE_FEATHER&&le(T)) return r9(T q1);else
#endif
return T.x;}e g Vj(Q3 T l4){if(E7(T)) return Jf(T q1);else return Kf(T q1);}e g pk(g n5,Q3 T l4){if(E7(T)){g P3=Jf(T q1);return max(P3,n5);}else{g P3=Kf(T q1);return n5+P3;}}
#endif
#endif
