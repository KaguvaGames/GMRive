#pragma once

#include "draw_clockwise_clip.frag.exports.h"

namespace rive {
namespace gpu {
namespace glsl {
const char draw_clockwise_clip_frag[] = R"===(#ifdef FB
C2
#ifndef DB
U0(J3,H0);
#endif
y1(I5,e1);
#ifndef DB
sc(d8,D4);
#endif
y1(C7,O3);D2 U1(KB){C(G2,H);g D1=-G2.x;
#ifdef HB
C(A2,g);g P3=A2;
#else
C(f0,Q3);g P3=f0.x;
#endif
Q2;H V0;g S5,T5;
#if defined(HB)&&defined(EC)
if(EC){T5=P3;}else
#endif
{V0=unpackHalf2x16(n1(e1));S5=V0.y;g n5=S5==D1?V0.x:O0(.0);T5=n5+P3;}
#ifdef CD
g U5=G2.y;if(CD&&U5!=.0){g E4=.0;
#if defined(HB)&&defined(EC)
if(EC){V0=unpackHalf2x16(n1(e1));S5=V0.y;}
#endif
if(S5!=D1){E4=S5==U5?V0.x:.0;p1(O3,packHalf2x16(V2(E4,qj)));}else{E4=unpackHalf2x16(n1(O3)).x;w2(O3);}T5=min(T5,E4);}else
#endif
{w2(O3);}p1(e1,packHalf2x16(V2(T5,D1)));
#ifndef DB
R2(H0);
#endif
S2;g2;}
#endif
)===";
} // namespace glsl
} // namespace gpu
} // namespace rive