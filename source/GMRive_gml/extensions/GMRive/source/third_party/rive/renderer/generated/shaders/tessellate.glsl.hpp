#pragma once

#include "tessellate.glsl.exports.h"

namespace rive {
namespace gpu {
namespace glsl {
const char tessellate[] = R"===(#ifdef AB
k1(h0) O(0,d,PD);O(1,d,QD);O(2,d,DD);
#ifdef Ib
O(3,uint,NE);O(4,uint,OE);O(5,uint,PE);O(6,uint,QE);
#else
O(3,B,GC);
#endif
l1
#endif
#if defined(AB)||defined(FB)
n2 E0 V(0,d,q7);E0 V(1,d,r7);E0 V(2,d,B5);E0 V(3,d,v6);E0 V(4,d,R8);F3 V(5,J0,v7);S1
#endif
#ifdef AB
w1(RG,h0,F,G,q){P(q,F,PD,d);P(q,F,QD,d);P(q,F,DD,d);
#ifdef Ib
P(q,F,NE,uint);P(q,F,OE,uint);P(q,F,PE,uint);P(q,F,QE,uint);B GC=B(NE,OE,PE,QE);
#else
P(q,F,GC,B);
#endif
c0(q7,d);c0(r7,d);c0(B5,d);c0(v6,d);c0(R8,d);c0(v7,J0);c m0=PD.xy;c q0=PD.zw;c v0=QD.xy;c z0=QD.zw;bool Yg=G<4;float y=Yg?DD.z:DD.w;int Ad=int(Yg?GC.x:GC.y);
#ifdef Mb
int Zg=Ad<<16;if(GC.z==0xffffffffu){--Zg;}float S8=float(Zg>>16);
#else
float S8=float(Ad<<16>>16);
#endif
float T8=float(Ad>>16);c L2=c((G&1)==0?S8:T8,(G&2)==0?y+1.:y);if((T8-S8)*j.mg<.0){L2.y=2.*y+1.-L2.y;}c Q1=DD.xy;uint R1;uint B1;uint Z0;float m2;float y2;float a1;d K2;uint A5;Sg(m0,q0,v0,z0,Q1,GC.z,GC.w,j.x5,T8<S8,R1,B1,Z0,m2,y2,a1,K2,A5 G3);uint v=GC.w;q7=d(m0,q0);r7=d(v0,z0);B5=d(float(R1)-abs(T8-L2.x),float(R1),(Z0<<10)|B1,m2);v6=d(Q1,y2,a1);R8=K2;if(T8<S8){v|=e3;}v7=J0(v,A5);d M=F9(L2,2./Zi,j.mg);
#ifdef PC
M.y=-M.y;
#endif
g0(q7);g0(r7);g0(B5);g0(v6);g0(R8);g0(v7);H1(M);}
#endif
#ifdef FB
d4 e4 r2(B,SG){C(q7,d);C(r7,d);C(B5,d);C(v6,d);C(R8,d);C(v7,J0);float n3=floor(B5.x);float R1=B5.y;uint ah=uint(B5.z);float B1=float(ah&0x3ffu);float Z0=float(ah>>10);float m2=B5.w;c Q1=v6.xy;float y2=v6.z;float a1=v6.w;B W4=Xg(q7.xy,q7.zw,r7.xy,r7.zw,Q1,n3,R1,B1,Z0,m2,y2,a1,R8,v7.y,v7.x,j.x5);v2(W4);}
#endif
)===";
} // namespace glsl
} // namespace gpu
} // namespace rive