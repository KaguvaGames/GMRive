#pragma once

#include "color_ramp.glsl.exports.h"

namespace rive {
namespace gpu {
namespace glsl {
const char color_ramp[] = R"===(#ifdef AB
k1(h0)
#ifdef Ib
O(0,uint,YD);O(1,uint,ZD);O(2,uint,AE);O(3,uint,BE);
#else
O(0,B,LC);
#endif
l1
#endif
n2 E0 V(0,i,M7);S1
#ifdef AB
z4 A4 h5 i5 i Ci(uint k){return Be((B(k,k,k,k)>>B(16,8,0,24))&0xffu)/255.;}w1(WF,h0,F,G,q){
#ifdef Ib
P(q,F,YD,uint);P(q,F,ZD,uint);P(q,F,AE,uint);P(q,F,BE,uint);B LC=B(YD,ZD,AE,BE);
#else
P(q,F,LC,B);
#endif
c0(M7,i);int E9=G>>1;float x=float(E9<=1?LC.x&0xffffu:LC.x>>16)/65536.;float Jb=(G&1)==0?.0:1.;if(j.Ce<.0){Jb=1.-Jb;}uint N7=LC.y;float y=float(N7&~Di)+Jb;if((N7&De)!=0u&&E9==0){if((N7&Kb)!=0u) x=.0;else x-=j5;}if((N7&Ee)!=0u&&E9==3){if((N7&Kb)!=0u) x=1.;else x+=j5;}M7=Ci(E9<=1?LC.z:LC.w);d M=F9(c(x,y),2.,j.Ce);
#ifdef PC
M.y=-M.y;
#endif
g0(M7);H1(M);}
#endif
#ifdef FB
d4 e4 r2(i,XF){C(M7,i);v2(M7);}
#endif
)===";
} // namespace glsl
} // namespace gpu
} // namespace rive