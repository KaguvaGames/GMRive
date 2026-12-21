#pragma once

#include "atomic_draw.glsl.exports.h"

namespace rive {
namespace gpu {
namespace glsl {
const char atomic_draw[] = R"===(#ifdef RD
#ifdef AB
k1(h0) O(0,d,WB);O(1,d,XB);l1
#endif
n2
#ifdef JB
E0 V(0,d,f0);
#else
E0 V(0,H,f0);
#endif
F3 V(1,N,G0);S1
#ifdef AB
w1(YB,h0,F,G,q){P(G,F,WB,d);P(G,F,XB,d);
#ifdef JB
c0(f0,d);
#else
c0(f0,H);
#endif
c0(G0,N);d M;uint j0;c y0;d T;if(ab(WB,XB,q,j0,y0,T G3)){
#ifdef JB
f0=T;
#else
f0.xy=a9(T.xy);
#endif
G0=d2(j0);M=p4(y0);}else{M=d(j.o3,j.o3,j.o3,j.o3);}g0(f0);g0(G0);H1(M);}
#endif
#endif
#if defined(HB)||defined(EB)
#ifdef AB
k1(h0) O(0,E5,RB);l1
#endif
n2
#ifdef EB
E0 V(0,c,X2);
#else
MB V(0,g,A2);
#endif
F3 V(1,N,G0);S1
#ifdef AB
w1(YB,h0,F,G,q){P(G,F,RB,U);
#ifdef EB
c0(X2,c);
#else
c0(A2,g);
#endif
c0(G0,N);uint j0;c y0;
#ifdef EB
y0=ce(RB,j0,X2 G3);
#else
y0=de(RB,j0,A2 G3);
#endif
G0=d2(j0);d M=p4(y0);
#ifdef EB
g0(X2);
#else
g0(A2);
#endif
g0(G0);H1(M);}
#endif
#endif
#ifdef ED
#ifdef AB
k1(h0) O(0,d,IC);l1 k1(I1) O(bb,d,ZB);O(cb,d,SB);O(db,d,PB);O(eb,uint,AC);O(fb,uint,BC);O(gb,uint,CC);O(hb,uint,OC);O(ai,d,SD);O(bi,d,TD);O(ci,d,FD);O(ee,d,GD);l1
#endif
n2 E0 V(0,c,o2);E0 V(1,g,F5);E0 V(2,d,G5);
#ifdef CB
E0 V(3,d,i1);
#endif
MB V(4,i,e2);
#ifdef S
F3 V(5,N,Y3);
#endif
#ifdef K
F3 V(6,N,T1);
#endif
S1
#ifdef AB
c9(YB,h0,F,I1,k0,G,q){P(G,F,IC,d);P(q,k0,ZB,d);P(q,k0,SB,d);P(q,k0,PB,d);P(q,k0,AC,uint);P(q,k0,BC,uint);P(q,k0,CC,uint);P(q,k0,OC,uint);P(q,k0,SD,d);P(q,k0,TD,d);P(q,k0,FD,d);P(q,k0,GD,d);c0(o2,c);c0(F5,g);c0(G5,d);
#ifdef CB
c0(i1,d);
#endif
c0(e2,i);
#ifdef S
c0(Y3,N);
#endif
#ifdef K
c0(T1,N);
#endif
bool ib=IC.z==.0||IC.w==.0;F5=ib?.0:1.;c y0=IC.xy;L r0=m1(ZB);L z7=transpose(inverse(r0));if(!ib){float jb=Y4*A7(z7[1])/dot(r0[1],z7[1]);if(jb>=.5){y0.x=.5;F5*=H5(.5/jb);}else{y0.x+=jb*IC.z;}float kb=Y4*A7(z7[0])/dot(r0[0],z7[0]);if(kb>=.5){y0.y=.5;F5*=H5(.5/kb);}else{y0.y+=kb*IC.w;}}L di=m1(SD);o2=l0(di,y0)+FD.xy;y0=l0(r0,y0)+PB.xy;if(ib){c q4=l0(z7,IC.zw);q4*=A7(q4)/dot(q4,q4);y0+=Y4*q4;}
#ifdef CB
if(CB){i1=d9(m1(SB),PB.zw,y0);}
#endif
e2=unpackUnorm4x8(AC);
#ifdef S
Y3=d2(BC);
#endif
#ifdef K
T1=d2(CC);
#endif
d M=p4(y0);c p0=y0;
#ifdef UD
if(j.lb!=0u){p0.y=float(j.mb)-p0.y;}
#endif
uint B2=floatBitsToUint(GD.z);if(B2!=0){L ei=m1(TD);c fi=FD.zw;G5=nb(p0,ei,fi,GD.xy,B2,1.0,1.0);}else{G5=d(.0,.0,.0,.0);}g0(o2);g0(F5);g0(G5);
#ifdef CB
g0(i1);
#endif
g0(e2);
#ifdef S
g0(Y3);
#endif
#ifdef K
g0(T1);
#endif
H1(M);}
#endif
#elif defined(NB)
#ifdef AB
k1(H3) O(0,c,TC);l1 k1(Z3) O(1,c,UC);l1 k1(I1) O(bb,d,ZB);O(cb,d,SB);O(db,d,PB);O(eb,uint,AC);O(fb,uint,BC);O(gb,uint,CC);O(hb,uint,OC);O(ob,d,JC);l1
#endif
n2 E0 V(0,c,o2);
#ifdef CB
E0 V(1,d,i1);
#endif
MB V(3,i,e2);
#ifdef S
F3 V(4,N,Y3);
#endif
#ifdef K
F3 V(5,N,T1);
#endif
S1
#ifdef AB
B7(YB,H3,I3,Z3,p3,I1,k0,G){P(G,I3,TC,c);P(G,p3,UC,c);P(q,k0,ZB,d);P(q,k0,SB,d);P(q,k0,PB,d);P(q,k0,AC,uint);P(q,k0,BC,uint);P(q,k0,CC,uint);P(q,k0,OC,uint);P(q,k0,JC,d);c0(o2,c);
#ifdef CB
c0(i1,d);
#endif
c0(e2,i);
#ifdef S
c0(Y3,N);
#endif
#ifdef K
c0(T1,N);
#endif
L r0=m1(ZB);c y0=l0(r0,TC)+PB.xy;o2=UC*JC.zw+JC.xy;
#ifdef CB
if(CB){i1=d9(m1(SB),PB.zw,y0);}
#endif
e2=unpackUnorm4x8(AC);
#ifdef S
Y3=d2(BC);
#endif
#ifdef K
T1=d2(CC);
#endif
d M=p4(y0);g0(o2);
#ifdef CB
g0(i1);
#endif
g0(e2);
#ifdef S
g0(Y3);
#endif
#ifdef K
g0(T1);
#endif
H1(M);}
#endif
#endif
#ifdef RF
#ifdef AB
k1(h0) l1
#endif
n2 S1
#ifdef AB
w1(YB,h0,F,G,q){d0 L2;L2.x=(G&1)==0?j.e9.x:j.e9.z;L2.y=(G&2)==0?j.e9.y:j.e9.w;d M=p4(c(L2));H1(M);}
#endif
#endif
#ifdef SE
#endif
#if defined(TE)&&!defined(DB)
#endif
#ifdef FB
C2
#ifndef DB
#ifdef UE
#define pb UE
#else
#define pb J3
#endif
#ifdef HD
Z4(pb,H0);
#else
U0(pb,H0);
#endif
#endif
#ifdef YC
#define a5 i
#define qb d1
#define f9 x1(.0)
#define fe(R) ((R).w!=.0)
#ifdef S
#ifndef ZC
U0(I5,e1);
#else
Z4(I5,e1);
#endif
#endif
#else
#define a5 uint
#define f9 0u
#define qb n1
#define fe(R) ((R)!=0u)
#ifdef S
y1(I5,e1);
#endif
#endif
Y2(C7,c5);D2 B6 M2(o1,g9,rb,GB);C6 e uint hi(float x){return uint(round(x*sb+tb));}e g h9(uint x){return H5(float(x)*ge+(-tb*ge));}N i9(N j0){
#ifdef SF
j0=min(j0,j.ii);
#endif
return j0;}
#ifdef S
e void he(uint D1,a5 V0,q3(g) l){
#ifdef YC
if(all(lessThan(abs(V0.xy-unpackUnorm4x8(D1).xy),V2(.25/255.)))) l=min(l,V0.z);else l=.0;
#else
if(D1==V0>>16) l=min(l,unpackHalf2x16(V0).x);else l=.0;
#endif
}
#endif
e void j9(uint j0,g A0,S0(i) Q
#if defined(S)&&!defined(ZC)
,q3(a5) J1
#endif
D7 r4){J0 K1=i0(GB,j0*K0+1u).zw;g l=A0;if((K1.x&(ji|ub))!=0u){l=abs(l);
#ifdef AD
if(AD&&(K1.x&ub)!=0u){l=1.-abs(fract(l*.5)*2.+-1.);}
#endif
}l=clamp(l,O0(.0),O0(1.));
#ifdef S
if(S){uint D1=K1.x>>16u;if(D1!=0u){he(D1,qb(e1),l);}}
#endif
#ifdef CB
if(CB&&(K1.x&ki)!=0u){L r0=m1(uintBitsToFloat(i0(GB,j0*K0+5u)));d L1=uintBitsToFloat(i0(GB,j0*K0+6u));c li=l0(r0,Z)+L1.xy;H ie=a9(abs(li)*L1.zw-L1.zw);g J5=clamp(min(ie.x,ie.y)+.5,.0,1.);l=min(l,J5);}
#endif
uint B2=K1.x&0xfu;N f2=d2((K1.x>>4)&0xfu);
#ifdef K
bool N2=K&&f2!=E3;
#else
const bool N2=false;
#endif
if(B2<=vb){Q=unpackUnorm4x8(K1.y);
#ifdef S
if(S&&B2==k9){
#ifndef ZC
#ifdef YC
J1.xy=Q.zw;J1.z=l;J1.w=1.;
#else
J1=K1.y|packHalf2x16(V2(l,.0));
#endif
#endif
Q=x1(.0);}
#endif
}else{L r0=m1(uintBitsToFloat(i0(GB,j0*K0+3u)));d L1=uintBitsToFloat(i0(GB,j0*K0+4u));c mi=l0(r0,Z)+L1.xy;c l9=L1.zw;bool v4=l9.x<0.0;l9.x=max(0.0,l9.x);c p3=ni(float(B2),mi,l9,v4,j.m9,j.n9);Q=p2(BD,o9,p3,0.0);if(!N2){Q.xyz*=Q.w;float w4=uintBitsToFloat(K1.y);Q.w*=abs(w4);}}
#if!defined(DB)&&defined(K)
if(N2){if(Q.w*l!=.0){i W0=d1(H0);Q.xyz=D5(Q.xyz,W0,f2);}Q.xyz*=Q.w;}
#endif
Q*=l;}
#if!defined(DB)&&!defined(HD)
e void p9(i Q r4){
#ifndef YC
if(Q.x+Q.y+Q.z+Q.w==.0) return;if(Q.w!=1.) Q=wb(Q,d1(H0));
#endif
X0(H0,Q);}
#endif
#if defined(S)&&!defined(ZC)
e void xb(a5 J1 r4){
#ifdef YC
X0(e1,J1);
#else
if(J1!=0u) p1(e1,J1);
#endif
}
#endif
#ifdef DB
#define E6 v3
#define F6 x4
#else
#define E6 U1
#define F6 g2
#endif
#ifdef RD
E6(KB){
#ifdef JB
C(f0,d);
#else
C(f0,H);
#endif
C(G0,N);g q9;
#ifdef JB
if(JB&&ke(f0)){q9=d5(f0 q1);}else if(JB&&le(f0)){q9=r9(f0 q1);}else
#endif
{q9=min(min(O0(f0.x),abs(O0(f0.y))),O0(1.));}i Q=x1(.0);
#ifdef S
a5 J1=f9;
#endif
uint v9=hi(q9);uint me=(ne(G0)<<G6)|v9;uint O2=K5(c5,me);N V1=d2(O2>>G6);V1=i9(V1);if(V1==G0){if(!E7(f0)){v9+=O2-max(me,O2);v9-=yb;L5(c5,v9);}}else{g A0=h9(O2&w9);j9(V1,A0,Q
#ifdef S
,J1
#endif
K3 h2);}Q.xyz=Z2(Q.xyz,Q.w,Z.xy,j.a4,j.c4);
#ifdef DB
q2=Q;
#else
p9(Q h2);
#endif
#ifdef S
xb(J1 h2);
#endif
F6}
#endif
#if defined(HB)||defined(EB)
E6(KB){
#ifdef EB
C(X2,c);
#else
C(A2,g);
#endif
C(G0,N);uint O2=w3(c5);N V1=d2(O2>>G6);V1=i9(V1);uint zb;
#ifndef EB
if(V1==G0){zb=O2;}else
#endif
{zb=(ne(G0)<<G6)+yb;}g l;
#ifdef EB
l=clamp(p2(ID,Ab,X2,.0).x,O0(.0),O0(1.));
#else
l=A2;
#endif
int oi=int(round(l*sb));x3(c5,zb+uint(oi));i Q=x1(.0);
#ifdef S
a5 J1=f9;
#endif
#ifndef EB
if(V1!=G0)
#endif
{g Bb=h9(O2&w9);j9(V1,Bb,Q
#ifdef S
,J1
#endif
K3 h2);}Q.xyz=Z2(Q.xyz,Q.w,Z.xy,j.a4,j.c4);
#ifdef DB
q2=Q;
#else
p9(Q h2);
#endif
#ifdef S
xb(J1 h2);
#endif
F6}
#endif
#ifdef SE
E6(KB){C(o2,c);
#ifdef ED
C(F5,g);C(G5,d);
#endif
#ifdef CB
C(i1,d);
#endif
C(e2,i);
#ifdef S
C(Y3,N);
#endif
#ifdef K
C(T1,N);
#endif
i W1=x9(DC,M5,o2);g H6=1.;
#ifdef ED
H6=min(F5,H6);
#endif
#ifdef CB
if(CB){g J5=X3(e5(i1));H6=clamp(J5,O0(.0),H6);}
#endif
uint O2=w3(c5);N V1=d2(O2>>G6);V1=i9(V1);g Bb=h9(O2&w9);i Q;
#ifdef S
a5 J1=f9;
#endif
j9(V1,Bb,Q
#ifdef S
,J1
#endif
K3 h2);
#ifdef S
if(S&&Y3!=0u){a5 V0=fe(J1)?J1:qb(e1);he(Y3,V0,H6);}
#endif
#ifdef ED
if(G5.w!=0.0){c Cb=Db(G5,j.m9,j.n9);i Eb=p2(BD,o9,Cb,0.0);Eb.xyz*=Eb.w;W1*=Eb;}
#endif
W1*=e2;
#if!defined(DB)&&defined(K)
if(K&&T1!=E3){i W0=d1(H0)*(1.-Q.w)+Q;W1.xyz=D5(A6(W1),W0,T1)*W1.w;}
#endif
W1*=H6;Q=Q*(1.-W1.w)+W1;Q.xyz=Z2(Q.xyz,Q.w,Z.xy,j.a4,j.c4);
#ifdef DB
q2=Q;
#else
p9(Q h2);
#endif
#ifdef S
xb(J1 h2);
#endif
x3(c5,yb);F6}
#endif
#ifdef TE
E6(KB){
#ifndef DB
#ifdef VD
if(VD){X0(H0,unpackUnorm4x8(j.pi));}
#endif
#ifdef WD
if(WD){X0(H0,E2(DC,D));}
#endif
#ifdef TF
i k=d1(H0);X0(H0,k.zyxw);
#endif
#endif
x3(c5,j.ri);
#ifdef S
if(S){p1(e1,0u);}
#endif
#ifdef DB
discard;
#endif
F6}
#endif
#ifdef ZC
#ifdef HD
v3(KB)
#else
E6(KB)
#endif
{uint O2=w3(c5);g A0=h9(O2&w9);N V1=d2(O2>>G6);V1=i9(V1);i Q;j9(V1,A0,Q K3 h2);
#ifdef HD
float oe=1.-Q.w;if(oe!=.0) Q+=d1(H0)*oe;q2=Q;x4
#else
Q.xyz=Z2(Q.xyz,Q.w,Z.xy,j.a4,j.c4);
#ifdef DB
q2=Q;
#else
p9(Q h2);
#endif
F6
#endif
}
#endif
#endif
)===";
} // namespace glsl
} // namespace gpu
} // namespace rive