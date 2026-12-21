#pragma once

#include "draw_depthstencil_mesh.frag.exports.h"

namespace rive {
namespace gpu {
namespace glsl {
const char draw_depthstencil_mesh_frag[] = R"===(#ifdef FB
#ifdef NB
d4 c3(N5,B4,DC);
#if defined(K)&&!defined(DB)&&!defined(LB)
F4(LD);
#endif
e4
#ifdef LB
C2 G4(J3,MC);D2
#endif
O5 C4(M5) P5
#endif
#ifdef LB
U1(KB)
#else
r2(i,KB)
#endif
{
#ifdef NB
C(V5,c);C(e2,i);
#ifdef K
C(T1,N);
#endif
#else
C(T0,d);
#ifdef IB
C(v1,U);
#endif
#ifdef EB
C(X2,c);
#endif
#ifdef K
C(Y0,g);
#endif
#endif
#ifdef NB
i k=h8(DC,M5,V5,j.Bf)*e2;
#else
g l=
#ifdef EB
clamp(p2(ID,Ab,X2,.0).x,O0(.0),O0(1.));
#else
1.;
#endif
i k=T9(
#ifdef IB
v1,
#endif
#ifdef K
f4(Y0),
#endif
T0 K3);
#endif
#if defined(K)&&!defined(DB)
#ifdef NB
k.xyz=A6(k);N f2=T1;
#else
N f2=f4(Y0);
#endif
#ifdef LB
i W0=H4(MC);
#else
i W0=I4(LD);
#endif
k.xyz=D5(k.xyz,W0,f2)*k.w;
#elif defined(LB)
i W0=H4(MC);
#endif
#ifndef NB
k*=l;
#endif
k.xyz=Z2(k.xyz,k.w,Z.xy,j.a4,j.c4);
#ifdef LB
if(any(notEqual(k,x1(.0)))){W5(MC,wb(k,W0));}
#endif
#ifdef LB
g2
#else
v2(k);
#endif
}
#endif
)===";
} // namespace glsl
} // namespace gpu
} // namespace rive