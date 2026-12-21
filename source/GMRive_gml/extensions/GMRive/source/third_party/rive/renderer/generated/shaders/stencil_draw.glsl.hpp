#pragma once

#include "stencil_draw.glsl.exports.h"

namespace rive {
namespace gpu {
namespace glsl {
const char stencil_draw[] = R"===(n2 S1
#ifdef AB
k1(h0) O(0,E5,RB);l1 z4 A4 h5 i5 w1(OG,h0,F,G,q){P(G,F,RB,E5);d M=p4(RB.xy);uint Kl=floatBitsToUint(RB.z)&0xffffu;M.z=J9(Kl,0xffu);H1(M);}
#endif
#ifdef FB
d4 e4 r2(i,PG){v2(x1(.0));}
#endif
)===";
} // namespace glsl
} // namespace gpu
} // namespace rive