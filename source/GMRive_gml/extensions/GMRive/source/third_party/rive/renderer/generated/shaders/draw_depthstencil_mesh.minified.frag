#ifdef FRAGMENT
#ifdef DRAW_IMAGE_MESH
d4 c3(N5,B4,DC);
#if defined(ENABLE_ADVANCED_BLEND)&&!defined(FIXED_FUNCTION_COLOR_OUTPUT)&&!defined(RENDER_TO_UAV)
F4(LD);
#endif
e4
#ifdef RENDER_TO_UAV
C2 G4(J3,MC);D2
#endif
O5 C4(M5) P5
#endif
#ifdef RENDER_TO_UAV
U1(KB)
#else
r2(i,KB)
#endif
{
#ifdef DRAW_IMAGE_MESH
C(V5,c);C(e2,i);
#ifdef ENABLE_ADVANCED_BLEND
C(T1,N);
#endif
#else
C(T0,d);
#ifdef ENABLE_MODULATED_IMAGE
C(v1,U);
#endif
#ifdef FEATHER_ATLAS_BLIT
C(X2,c);
#endif
#ifdef ENABLE_ADVANCED_BLEND
C(Y0,g);
#endif
#endif
#ifdef DRAW_IMAGE_MESH
i k=h8(DC,M5,V5,j.Bf)*e2;
#else
g l=
#ifdef FEATHER_ATLAS_BLIT
clamp(p2(ID,Ab,X2,.0).x,O0(.0),O0(1.));
#else
1.;
#endif
i k=T9(
#ifdef ENABLE_MODULATED_IMAGE
v1,
#endif
#ifdef ENABLE_ADVANCED_BLEND
f4(Y0),
#endif
T0 K3);
#endif
#if defined(ENABLE_ADVANCED_BLEND)&&!defined(FIXED_FUNCTION_COLOR_OUTPUT)
#ifdef DRAW_IMAGE_MESH
k.xyz=A6(k);N f2=T1;
#else
N f2=f4(Y0);
#endif
#ifdef RENDER_TO_UAV
i W0=H4(MC);
#else
i W0=I4(LD);
#endif
k.xyz=D5(k.xyz,W0,f2)*k.w;
#elif defined(RENDER_TO_UAV)
i W0=H4(MC);
#endif
#ifndef DRAW_IMAGE_MESH
k*=l;
#endif
k.xyz=Z2(k.xyz,k.w,Z.xy,j.a4,j.c4);
#ifdef RENDER_TO_UAV
if(any(notEqual(k,x1(.0)))){W5(MC,wb(k,W0));}
#endif
#ifdef RENDER_TO_UAV
g2
#else
v2(k);
#endif
}
#endif
