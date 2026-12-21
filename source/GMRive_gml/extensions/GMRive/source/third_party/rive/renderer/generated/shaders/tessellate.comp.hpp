#pragma once

#include "tessellate.comp.exports.h"

namespace rive {
namespace gpu {
namespace glsl {
const char tessellate_comp[] = R"===(ma S4(uint,o7,z3);S4(d,Lg,z3);S4(d,Mg,z3);S4(d,Ng,z3);S4(d,Og,z3);S4(B,Pg,z3);na ya(QG,z3,1,1){za;uint Ll=G8.y*j.Tk+G8.x;uint Qg=Ll*uint(z3);uint N8=Qg+T2;uint vd=0u;if(N8<j.Sk){d O8=uintBitsToFloat(i0(SC,N8*4u));d P8=uintBitsToFloat(i0(SC,N8*4u+1u));B wd=i0(SC,N8*4u+2u);c Q1=uintBitsToFloat(wd.xy);B r6=i0(SC,N8*4u+3u);c m0=O8.xy;c q0=O8.zw;c v0=P8.xy;c z0=P8.zw;uint R1;uint B1;uint Z0;float m2;float y2;float a1;d K2;uint A5;bool Rg=wd.z!=Xb;bool Ml=wd.w!=Xb;bool U3=!Rg;Sg(m0,q0,v0,z0,Q1,r6.z,r6.w,j.x5,U3,R1,B1,Z0,m2,y2,a1,K2,A5 xa);P1(Lg)[T2]=d(m0,q0);P1(Mg)[T2]=d(v0,z0);P1(Ng)[T2]=d(Q1,y2,a1);P1(Og)[T2]=K2;P1(Pg)[T2]=B(R1,B1|(Z0<<16),floatBitsToUint(m2),A5);if(Rg){vd+=r6.x;}if(Ml){vd+=r6.x;}}P1(o7)[T2]=vd;m7;for(uint D3=1u;D3<uint(z3);D3<<=1){uint Tg=0u;if(T2>=D3){Tg=P1(o7)[T2-D3];}m7;P1(o7)[T2]+=Tg;m7;}uint Nl=P1(o7)[z3-1];for(uint Ga=T2;Ga<Nl;Ga+=uint(z3)){uint o0=0u;for(uint step=uint(z3)>>1;step!=0u;step>>=1){if(P1(o7)[o0+step-1u]<=Ga){o0+=step;}}uint p7=Ga-(o0!=0u?P1(o7)[o0-1u]:0u);uint Ug=Qg+o0;J0 xd=i0(SC,Ug*4u+2u).zw;B r6=i0(SC,Ug*4u+3u);d O8=P1(Lg)[o0];d P8=P1(Mg)[o0];d yd=P1(Ng)[o0];d K2=P1(Og)[o0];B Q8=P1(Pg)[o0];uint Vg=r6.x;uint Wg=xd.x!=Xb?Vg:0u;float R1=float(Q8.x);uint v=r6.w;uint zd;float n3;if(p7<Wg){zd=xd.x+p7;n3=R1-float(Vg)+float(p7);}else{p7-=Wg;zd=xd.y+p7;n3=R1-1.-float(p7);v|=e3;}B W4=Xg(O8.xy,O8.zw,P8.xy,P8.zw,yd.xy,n3,R1,float(Q8.y&0xffffu),float(Q8.y>>16),uintBitsToFloat(Q8.z),yd.z,yd.w,K2,Q8.w,v,j.x5);va(QF,zd,W4);}}
)===";
} // namespace glsl
} // namespace gpu
} // namespace rive