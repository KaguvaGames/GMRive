#pragma once

#include "draw_raster_order_path.frag.exports.h"

namespace rive {
namespace gpu {
namespace glsl {
const char draw_raster_order_path_frag[] = R"===(#ifdef FB
C2 U0(J3,H0);y1(I5,e1);U0(d8,D4);y1(C7,y8);D2 U1(KB){C(T0,d);
#ifdef IB
C(v1,U);
#endif
#ifdef HB
C(A2,g);
#else
C(f0,Q3);
#endif
C(G0,g);
#ifdef S
C(G2,H);
#endif
#ifdef CB
C(i1,d);
#endif
#ifdef K
C(Y0,g);
#endif
#if!defined(HB)
Q2;
#endif
H e8=unpackHalf2x16(n1(y8));g U9=e8.y;g A0=U9==G0?e8.x:O0(.0);
#ifdef HB
A0+=A2;w2(y8);
#else
A0=pk(A0,f0 q1);p1(y8,packHalf2x16(V2(A0,G0)));
#endif
g l;
#ifdef CE
if(CE){l=Qb(A0,O0(.0),O0(1.));}else
#endif
{l=abs(A0);
#ifdef AD
if(AD&&G0<.0){l=1.-O0(abs(fract(l*.5)*2.+-1.));}
#endif
l=min(l,O0(1.));}
#ifdef S
if(S&&G2.x<.0){g D1=-G2.x;
#ifdef CD
if(CD){g U5=G2.y;if(U5!=.0){H V0=unpackHalf2x16(n1(e1));g W6=V0.y;g E4;if(W6!=D1){E4=W6==U5?V0.x:.0;
#ifndef HB
X0(D4,x1(E4,.0,.0,.0));
#endif
}else{E4=d1(D4).x;
#ifndef HB
R2(D4);
#endif
}l=min(l,E4);}}
#endif
p1(e1,packHalf2x16(V2(l,D1)));R2(H0);}else
#endif
{
#ifdef S
if(S){g D1=G2.x;if(D1!=.0){H V0=unpackHalf2x16(n1(e1));g W6=V0.y;l=(W6==D1)?min(V0.x,l):O0(.0);}}
#endif
#ifdef CB
if(CB){g J5=X3(e5(i1));l=clamp(J5,O0(.0),l);}
#endif
i k=T9(
#ifdef IB
v1,
#endif
#ifdef K
f4(Y0),
#endif
T0 K3);i W0;if(U9!=G0){W0=d1(H0);
#ifndef HB
X0(D4,W0);
#endif
}else{W0=d1(D4);
#ifndef HB
R2(D4);
#endif
}
#ifdef K
if(K&&Y0!=H9(E3)){k.xyz=D5(k.xyz,W0,f4(Y0))*k.w;}
#endif
k*=l;g fa=k.w;k+=W0*(1.-fa);k.xyz=Z2(k.xyz,fa,Z.xy,j.a4,j.c4);X0(H0,k);w2(e1);}
#if!defined(HB)
S2;
#endif
g2;}
#endif
)===";
} // namespace glsl
} // namespace gpu
} // namespace rive