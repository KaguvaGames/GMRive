#pragma once

#include "draw_image_mesh.vert.exports.h"

namespace rive {
namespace gpu {
namespace glsl {
const char draw_image_mesh_vert[] = R"===(#ifdef AB
k1(H3) O(0,c,TC);l1 k1(Z3) O(1,c,UC);l1 k1(I1) O(bb,d,ZB);O(cb,d,SB);O(db,d,PB);O(eb,uint,AC);O(fb,uint,BC);O(gb,uint,CC);O(hb,uint,OC);O(ob,d,JC);l1
#endif
n2 E0 V(0,c,V5);
#ifdef S
MB V(1,g,k4);
#endif
#if defined(CB)&&!defined(BB)
E0 V(2,d,i1);
#endif
MB V(3,i,e2);
#ifdef K
F3 V(4,N,T1);
#endif
S1
#ifdef AB
z4 A4 B7(YB,H3,I3,Z3,p3,I1,k0,G){P(G,I3,TC,c);P(G,p3,UC,c);P(q,k0,ZB,d);P(q,k0,SB,d);P(q,k0,PB,d);P(q,k0,AC,uint);P(q,k0,BC,uint);P(q,k0,CC,uint);P(q,k0,OC,uint);P(q,k0,JC,d);c0(V5,c);
#ifdef S
c0(k4,g);
#endif
#if defined(CB)&&!defined(BB)
c0(i1,d);
#endif
c0(e2,i);
#ifdef K
c0(T1,N);
#endif
c y0=l0(m1(ZB),TC)+PB.xy;V5=UC*JC.zw+JC.xy;
#ifdef S
if(S){k4=I9(BC,j.M6);}
#endif
#ifdef CB
if(CB){
#ifndef BB
i1=d9(m1(SB),PB.zw,y0 K4);
#else
Vb(m1(SB),PB.zw,y0 K4);
#endif
}
#endif
d M=p4(y0);
#ifdef PC
M.y=-M.y;
#endif
#ifdef BB
M.z=J9(OC,0xffu);
#endif
e2=unpackUnorm4x8(AC);
#ifdef K
T1=d2(CC);
#endif
g0(V5);
#ifdef S
g0(k4);
#endif
#if defined(CB)&&!defined(BB)
g0(i1);
#endif
g0(e2);
#ifdef K
g0(T1);
#endif
H1(M);}
#endif
)===";
} // namespace glsl
} // namespace gpu
} // namespace rive