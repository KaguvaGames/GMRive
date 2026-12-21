#pragma once

#include "blit_texture_as_draw.glsl.exports.h"

namespace rive {
namespace gpu {
namespace glsl {
const char blit_texture_as_draw[] = R"===(n2
#ifdef JD
E0 V(0,c,o2);
#endif
S1
#ifdef AB
z4 A4 h5 i5 k1(h0) l1 w1(UF,h0,F,G,q){c L2;L2.x=(G&1)==0?-1.:1.;L2.y=(G&2)==0?-1.:1.;
#ifdef JD
c0(o2,c);o2.x=L2.x*.5+.5;o2.y=L2.y*-.5+.5;g0(o2);
#endif
d M=d(L2,0,1);H1(M);}
#endif
#ifdef FB
d4
#ifdef XD
Ai(N5,B4,KC);
#else
c3(N5,B4,KC);
#endif
e4
#ifdef JD
O5 C4(Bi) P5
#endif
r2(i,VF){i C9;
#ifdef JD
C(o2,c);C9=J6(KC,Bi,o2,.0);
#elif defined(XD)
C9=(D9(KC,0,d0(floor(Z.xy)))+D9(KC,1,d0(floor(Z.xy)))+D9(KC,2,d0(floor(Z.xy)))+D9(KC,3,d0(floor(Z.xy))))*0.25;
#else
C9=E2(KC,d0(floor(Z.xy)));
#endif
v2(C9);}
#endif
)===";
} // namespace glsl
} // namespace gpu
} // namespace rive