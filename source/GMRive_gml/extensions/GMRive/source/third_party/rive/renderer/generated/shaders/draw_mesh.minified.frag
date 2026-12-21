#ifdef FRAGMENT
#if defined(FIXED_FUNCTION_COLOR_OUTPUT)&&!defined(ENABLE_CLIPPING)
#undef Fc
#else
#define Fc
#endif
C2
#ifndef FIXED_FUNCTION_COLOR_OUTPUT
U0(J3,H0);
#endif
y1(I5,e1);
#ifndef FIXED_FUNCTION_COLOR_OUTPUT
U0(d8,D4);
#endif
y1(C7,O3);D2
#ifdef DRAW_IMAGE_MESH
d4 c3(N5,B4,DC);e4 O5 C4(M5) P5 B6 C6
#endif
#ifdef FIXED_FUNCTION_COLOR_OUTPUT
#ifdef DRAW_IMAGE_MESH
v3(KB)
#else
v3(KB)
#endif
#else
#ifdef DRAW_IMAGE_MESH
U1(KB)
#else
U1(KB)
#endif
#endif
{
#ifdef FEATHER_ATLAS_BLIT
C(T0,d);
#if defined(ENABLE_MODULATED_IMAGE)
C(v1,U);
#endif
C(X2,c);
#endif
#ifdef ENABLE_CLIPPING
C(k4,g);
#endif
#ifdef ENABLE_CLIP_RECT
C(i1,d);
#endif
#if defined(FEATHER_ATLAS_BLIT)&&defined(ENABLE_ADVANCED_BLEND)
C(Y0,g);
#endif
#ifdef DRAW_IMAGE_MESH
C(V5,c);C(e2,i);
#ifdef ENABLE_ADVANCED_BLEND
C(T1,N);
#endif
#endif
#ifdef FEATHER_ATLAS_BLIT
i k=T9(
#ifdef ENABLE_MODULATED_IMAGE
v1,
#endif
#ifdef ENABLE_ADVANCED_BLEND
f4(Y0),
#endif
T0 K3);g l=clamp(p2(ID,Ab,X2,.0).x,O0(.0),O0(1.));
#endif
#ifdef DRAW_IMAGE_MESH
i k=h8(DC,M5,V5,j.Bf);g l=1.;
#endif
#ifdef ENABLE_CLIP_RECT
if(ENABLE_CLIP_RECT){g J5=max(X3(e5(i1)),O0(.0));l=min(J5,l);}
#endif
#ifdef Fc
Q2;
#endif
#if defined(ENABLE_CLIPPING)
if(ENABLE_CLIPPING&&k4!=.0){H V0=unpackHalf2x16(n1(e1));g W6=V0.y;g T5=max(W6==k4?V0.x:O0(.0),O0(.0));l=min(l,T5);}
#endif
#ifdef DRAW_IMAGE_MESH
k*=e2;
#endif
#if!defined(FIXED_FUNCTION_COLOR_OUTPUT)
i W0=d1(H0);
#ifdef ENABLE_ADVANCED_BLEND
#ifdef FEATHER_ATLAS_BLIT
N f2=f4(Y0);
#endif
#ifdef DRAW_IMAGE_MESH
N f2=T1;
#endif
if(ENABLE_ADVANCED_BLEND&&f2!=E3){
#ifdef DRAW_IMAGE_MESH
k.xyz=A6(k);
#endif
k.xyz=D5(k.xyz,W0,f2)*k.w;}
#endif
k*=l;k.xyz=Z2(k.xyz,k.w,Z.xy,j.a4,j.c4);k=W0*(1.-k.w)+k;X0(H0,k);
#endif
w2(e1);w2(O3);
#ifdef Fc
S2;
#endif
#ifdef FIXED_FUNCTION_COLOR_OUTPUT
k=(k*l);k.xyz=Z2(k.xyz,k.w,Z.xy,j.a4,j.c4);q2=k;x4
#else
g2;
#endif
}
#endif
