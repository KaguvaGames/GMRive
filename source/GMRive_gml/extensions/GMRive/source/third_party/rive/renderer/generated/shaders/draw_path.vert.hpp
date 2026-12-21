#pragma once

#include "draw_path.vert.exports.h"

namespace rive {
namespace gpu {
namespace glsl {
const char draw_path_vert[] = R"===(#undef Q3
#ifdef JB
#define Q3 d
#else
#define Q3 H
#endif
#ifdef AB
k1(h0)
#if defined(HB)||defined(EB)
O(0,E5,RB);
#else
O(0,d,WB);O(1,d,XB);
#endif
l1
#endif
n2 E0 V(0,d,T0);
#ifdef EB
E0 V(1,c,X2);
#elif!defined(BB)
#ifdef HB
MB V(1,g,A2);
#else
E0 V(2,Q3,f0);
#endif
MB V(3,g,G0);
#endif
#ifdef S
#ifdef EB
MB V(4,g,k4);
#else
MB V(4,H,G2);
#endif
#endif
#if defined(CB)&&!defined(BB)
E0 V(5,d,i1);
#endif
#ifdef K
MB V(6,g,Y0);
#endif
#ifdef IB
E0 V(7,U,v1);
#endif
S1
#ifdef AB
w1(YB,h0,F,G,q){
#if defined(HB)||defined(EB)
P(G,F,RB,U);
#else
P(G,F,WB,d);P(G,F,XB,d);
#endif
c0(T0,d);
#if defined(IB)
c0(v1,U);
#endif
#ifdef EB
c0(X2,c);
#elif!defined(BB)
#ifdef HB
c0(A2,g);
#else
c0(f0,Q3);
#endif
c0(G0,g);
#endif
#ifdef S
#ifdef EB
c0(k4,g);
#else
c0(G2,H);
#endif
#endif
#if defined(CB)&&!defined(BB)
c0(i1,d);
#endif
#ifdef K
c0(Y0,g);
#endif
bool If=false;uint j0;c y0;
#ifdef BB
N V6;
#endif
#ifdef EB
y0=ce(RB,j0,
#ifdef BB
V6,
#endif
X2 G3);
#elif defined(HB)
y0=de(RB,j0
#ifdef BB
,V6
#else
,A2
#endif
G3);
#else
d T;If=!ab(WB,XB,q,j0,y0
#ifndef BB
,T
#else
,V6
#endif
G3);
#ifndef BB
#ifdef JB
f0=T;
#else
f0.xy=a9(T.xy);
#endif
#endif
#endif
J0 K1=i0(GB,j0*K0+1u).zw;
#if!defined(EB)&&!defined(BB)
G0=I9(j0,j.M6);if((K1.x&ub)!=0u) G0=-G0;
#endif
uint B2=K1.x&0xfu;
#ifdef S
if(S){uint ok=(B2==k9?K1.y:K1.x)>>16;g D1=I9(ok,j.M6);if(B2==k9) D1=-D1;
#ifdef EB
k4=D1;
#else
G2.x=D1;
#endif
}
#endif
#ifdef K
if(K){Y0=float((K1.x>>4)&0xfu);}
#endif
c p0=y0;
#ifdef UD
if(j.lb!=0u){p0.y=float(j.mb)-p0.y;}
#endif
#ifdef CB
if(CB){L M3=m1(uintBitsToFloat(i0(GB,j0*K0+5u)));d g4=uintBitsToFloat(i0(GB,j0*K0+6u));
#ifndef BB
i1=d9(M3,g4.xy,p0);
#else
Vb(M3,g4.xy,p0 K4);
#endif
}
#endif
if(B2==vb){T0=d(unpackUnorm4x8(K1.y));}
#if defined(S)&&!defined(EB)
else if(S&&B2==k9){g U5=I9(K1.x>>16,j.M6);G2.y=U5;}
#endif
else{L Ac=m1(uintBitsToFloat(i0(GB,j0*K0+3u)));d k8=uintBitsToFloat(i0(GB,j0*K0+4u));float w4=uintBitsToFloat(K1.y);T0=nb(p0,Ac,k8.xy,k8.zw,B2,w4,1.0);}
#if defined(IB)
if(IB&&(K1.x&qf)!=0u){L Bc=m1(uintBitsToFloat(i0(GB,j0*K0+7u)));d l8=uintBitsToFloat(i0(GB,j0*K0+8u));c B3=l0(Bc,p0)+l8.xy;float Cc=1.+l8.z;v1=U(B3.x,B3.y,Cc);}else{v1=U(0.0,0.0,0.0);}
#endif
d M;if(!If){M=p4(y0);
#ifdef PC
M.y=-M.y;
#endif
#ifdef BB
M.z=J9(V6,0xffu);
#endif
}else{M=d(j.o3,j.o3,j.o3,j.o3);}g0(T0);
#if defined(IB)
g0(v1);
#endif
#ifdef EB
g0(X2);
#elif!defined(BB)
#ifdef HB
g0(A2);
#else
g0(f0);
#endif
g0(G0);
#endif
#ifdef S
#ifdef EB
g0(k4);
#else
g0(G2);
#endif
#endif
#if defined(CB)&&!defined(BB)
g0(i1);
#endif
#ifdef K
g0(Y0);
#endif
H1(M);}
#endif
#ifdef FB
B6 C6 e i T9(
#ifdef IB
U Gc,
#endif
#ifdef K
N f2,
#endif
d aa D7){
#ifdef K
bool N2=K&&f2!=E3;
#else
const bool N2=false;
#endif
i k;if(aa.w>=.0){k=e5(aa);}else{c Cb=Db(aa,j.m9,j.n9);k=p2(BD,o9,Cb,.0);if(!N2){g w4=Hf(aa);k.xyz*=k.w;k.w*=w4;}}
#if defined(IB)
if(IB&&Gc.z>0.0){g Dc=Gc.z-1.;i W1=J6(DC,M5,Gc.xy,Dc);if(N2) W1=x1(A6(W1),W1.w);k*=W1;}
#endif
return k;}
#if!defined(HB)&&!defined(EB)
e g Jf(Q3 T l4){
#ifdef JB
if(JB&&ke(T)) return d5(T q1);else
#endif
return min(T.x,T.y);}e g Kf(Q3 T l4){
#if defined(JB)
if(JB&&le(T)) return r9(T q1);else
#endif
return T.x;}e g Vj(Q3 T l4){if(E7(T)) return Jf(T q1);else return Kf(T q1);}e g pk(g n5,Q3 T l4){if(E7(T)){g P3=Jf(T q1);return max(P3,n5);}else{g P3=Kf(T q1);return n5+P3;}}
#endif
#endif
)===";
} // namespace glsl
} // namespace gpu
} // namespace rive