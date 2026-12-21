#pragma once

#include "draw_mesh.frag.exports.h"

namespace rive {
namespace gpu {
namespace glsl {
const char draw_mesh_frag[] = R"===(#ifdef FB
#if defined(DB)&&!defined(S)
#undef Fc
#else
#define Fc
#endif
C2
#ifndef DB
U0(J3,H0);
#endif
y1(I5,e1);
#ifndef DB
U0(d8,D4);
#endif
y1(C7,O3);D2
#ifdef NB
d4 c3(N5,B4,DC);e4 O5 C4(M5) P5 B6 C6
#endif
#ifdef DB
#ifdef NB
v3(KB)
#else
v3(KB)
#endif
#else
#ifdef NB
U1(KB)
#else
U1(KB)
#endif
#endif
{
#ifdef EB
C(T0,d);
#if defined(IB)
C(v1,U);
#endif
C(X2,c);
#endif
#ifdef S
C(k4,g);
#endif
#ifdef CB
C(i1,d);
#endif
#if defined(EB)&&defined(K)
C(Y0,g);
#endif
#ifdef NB
C(V5,c);C(e2,i);
#ifdef K
C(T1,N);
#endif
#endif
#ifdef EB
i k=T9(
#ifdef IB
v1,
#endif
#ifdef K
f4(Y0),
#endif
T0 K3);g l=clamp(p2(ID,Ab,X2,.0).x,O0(.0),O0(1.));
#endif
#ifdef NB
i k=h8(DC,M5,V5,j.Bf);g l=1.;
#endif
#ifdef CB
if(CB){g J5=max(X3(e5(i1)),O0(.0));l=min(J5,l);}
#endif
#ifdef Fc
Q2;
#endif
#if defined(S)
if(S&&k4!=.0){H V0=unpackHalf2x16(n1(e1));g W6=V0.y;g T5=max(W6==k4?V0.x:O0(.0),O0(.0));l=min(l,T5);}
#endif
#ifdef NB
k*=e2;
#endif
#if!defined(DB)
i W0=d1(H0);
#ifdef K
#ifdef EB
N f2=f4(Y0);
#endif
#ifdef NB
N f2=T1;
#endif
if(K&&f2!=E3){
#ifdef NB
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
#ifdef DB
k=(k*l);k.xyz=Z2(k.xyz,k.w,Z.xy,j.a4,j.c4);q2=k;x4
#else
g2;
#endif
}
#endif
)===";
} // namespace glsl
} // namespace gpu
} // namespace rive