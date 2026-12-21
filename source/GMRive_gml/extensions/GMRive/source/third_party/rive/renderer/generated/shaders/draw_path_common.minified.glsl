#define m8 -2.
#define Lf -1.5
#define Mf .25
#define ba 1e3
#define Nf (ba*ba)
#ifdef VERTEX
#ifndef TESS_SPOKE_SOURCE
#error TESS_SPOKE_SOURCE must be defined.
#endif
z4
#if TESS_SPOKE_SOURCE==M9
v5(o1,uj,YE);
#endif
#ifdef ENABLE_FEATHER
Y5(o1,R6,VC);
#endif
A4 h5 M2(o1,g9,rb,GB);M2(o1,nc,Of,FC);
#if TESS_SPOKE_SOURCE==N9
M2(o1,vj,hn,ZE);
#endif
#if defined(RENDER_MODE_DEPTH_STENCIL)&&defined(DS_STROKE)
n8(tj,jn,WE);
#endif
i5
#endif
#if defined(ENABLE_FEATHER)||defined(FEATHER_ATLAS_BLIT)
m4(R6,Lb)
#endif
#ifdef FRAGMENT
d4 c3(o1,rf,BD);
#if defined(ENABLE_FEATHER)||defined(FEATHER_ATLAS_BLIT)
Y5(o1,R6,VC);
#endif
#ifdef FEATHER_ATLAS_BLIT
Z5(o1,sf,ID);
#endif
c3(N5,B4,DC);
#if defined(RENDER_MODE_DEPTH_STENCIL)&&defined(ENABLE_ADVANCED_BLEND)&&!defined(FIXED_FUNCTION_COLOR_OUTPUT)&&!defined(RENDER_TO_UAV)
F4(LD);
#endif
e4
#ifdef RENDER_TO_UAV
C2 G4(J3,MC);D2
#endif
X6(rf,o9)
#ifdef FEATHER_ATLAS_BLIT
m4(sf,Ab)
#endif
O5 C4(M5) P5
#endif
#ifdef FRAGMENT
e bool E7(d T){return T.y>=.0;}e bool E7(H T){return T.y>=.0;}
#endif
#if defined(FRAGMENT)&&defined(ENABLE_FEATHER)
e bool ke(d T){return T.x<Lf;}e bool le(d T){return T.y<Lf;}
#endif
#ifdef VERTEX
d Pf(float Hc,c ca,float I0){c Y6=(1.-ca*abs(I0))*.5;float L4,a6;if(abs(Hc-P7)<1./ba){L4=.0;a6=.0;}else{float Ic=tan(Hc);L4=sign(P7-Hc)/max(abs(Ic),1./Nf);a6=L4>=.0?Y6.y-(1.-Y6.x)*Ic:Y6.y+Y6.x*Ic;}d T;T.x=max(Y6.x,.0)+Mf;T.y=-Y6.y+m8;T.z=L4;T.w=a6;return T;}
#endif
#ifdef ENABLE_FEATHER
e g r9(d T l4){g L4=T.z;g a6=max(T.w,.0);g Z6=L4>=.0?Q5(a6):.0;if(abs(L4)<ba){g x=abs(T.x)-Mf;g y=-T.y+m8;g y3=(y-a6)*0.5984134206;i t=a6+y3*x1(0.20888568955,0.62665706865,1.04442844776,1.46219982687);i u=t*-L4+(y*L4+x);i qk=x1(Q5(u[0]),Q5(u[1]),Q5(u[2]),Q5(u[3]));i Qf=t*5.09593080173+-2.54796540086;i rk=exp2(-Qf*Qf);Z6+=dot(qk,rk)*y3;}return Z6*sign(T.x);}e g d5(d T l4){float Z6=1.;float sk=(1.-m8)+T.x;Z6-=Q5(sk);float tk=1.-T.y;Z6-=Q5(tk);return Z6;}
#endif
#ifdef VERTEX
#define Rf(f) clamp(int(f),0,int(j.uk)-1)
#if TESS_SPOKE_SOURCE==N9
#define J4(f) i0(ZE,Rf(f))
#else
e d0 vk(int Sf){return d0(Sf&((1<<Xe)-1),Sf>>Xe);}
#define J4(f) E2(YE,vk(Rf(f)))
#endif
e float Jc(uint z){return float(z)*(O7/(65536.*65536.));}e float wk(uint z){return float(z&0xffffu)*(1./65535.);}
#endif
#if defined(VERTEX)&&defined(DRAW_PATH)
e float Tf(L r0,c xk){c N1=l0(r0,xk);return(abs(N1.x)+abs(N1.y))*(1./dot(N1,N1));}e bool ab(d o8,d Kc,int q,S0(uint) R3,S0(c) yk
#ifndef RENDER_MODE_DEPTH_STENCIL
,S0(d) i2
#else
,S0(N) p8
#endif
c6){int da=int(o8.x);float I0=o8.y;float Lc=o8.z;int Uf=floatBitsToInt(o8.w)>>2;int a7=floatBitsToInt(o8.w)&3;int Mc=min(da,Uf-1);int j4=q*Uf+Mc;B H2=J4(j4);uint v=H2.w;uint p5=max(v&kc,1u);B X1=i0(FC,(p5-1u)*2u);c Vf=uintBitsToFloat(X1.xy);R3=X1.z&lc;uint Wf=X1.w;L r0=m1(uintBitsToFloat(i0(GB,R3*K0)));B q8=i0(GB,R3*K0+1u);c L1=uintBitsToFloat(q8.xy);float n4=(X1.z&mf)!=0u?Vf.y:.0;float Xf=.0;float x2=.0;if((X1.z&nf)!=0u){B Yf=i0(FC,(p5-1u)*2u+1u);Xf=uintBitsToFloat(Yf.z);x2=uintBitsToFloat(Yf.w);}uint Zf=v&e3;if(Zf!=0u){da=int(Kc.x);I0=Kc.y;Lc=Kc.z;}if(da!=Mc){int ag=j4+da-Mc;B bg=J4(ag);if((bg.w&(e3|0xffffu))!=(v&(e3|0xffffu))){bool zk=(X1.z&lf)!=0u;if(zk){j4=int(Wf);H2=J4(j4);}}else{j4=ag;H2=bg;}v=(H2.w&~e3)|Zf;}bool Nc=false;float E1;
#ifdef ENABLE_FEATHER
float r8;float O1;if((v&d3)==Z7&&a7==R9){uint cg=H2.z;float M4=float(cg&0xffffu);float Z0=float(cg>>16);d0 ea=d0(-M4-1.,Z0-M4+1.);if((v&e3)!=0u) ea=-ea;B dg=J4(j4+ea.x);B Oc=J4(j4+ea.y);if((Oc.w&(e3|0xffffu))!=(dg.w&(e3|0xffffu))){Oc=J4(int(Wf));}r8=Jc(dg.z);float eg=Jc(Oc.z);O1=eg-r8;if(abs(O1)>y4) O1-=O7*sign(O1);float Pc=Z0+1.-float(af);float fg=clamp(round(abs(O1)/y4*Pc),1.,Pc-1.);float v8=Pc-fg;if(M4<=v8){O1=-(y4*sign(O1)-O1);Z0=v8;if(M4==v8) I0=-I0;}else if(M4==v8+1.){M4=.0;Z0=.0;I0=.0;}else{M4-=v8+2.;Z0=fg;}if(M4==Z0){E1=eg;}else{E1=r8+O1*(M4/Z0);}}else
#endif
{E1=Jc(H2.z);}c F0=c(sin(E1),-cos(E1));c gg=uintBitsToFloat(H2.xy);c w8=c(0,0);if(x2!=.0){x2=max(x2,(bc/3.)/length(l0(r0,F0)));}if(n4!=.0){I0*=sign(determinant(r0));if((v&Q6)!=0u) I0=min(I0,.0);if((v&jc)!=0u) I0=max(I0,.0);float w5=x2!=.0?x2:Tf(r0,F0)*Y4;g hg=1.;if(w5>n4&&x2==.0){hg=H5(n4)/H5(w5);n4=w5;}c d6=F0*(n4+w5);
#ifndef RENDER_MODE_DEPTH_STENCIL
float x=I0*(n4+w5);i2.xy=(1./(w5*2.))*(c(x,-x)+n4)+.5;i2.zw=F7(.0);
#endif
uint e6=v&d3;if(e6>Y7){bool f6=(v&hc)!=0u;bool Ak=(v&Q6)!=0u;float j2=wk(H2.z);float N4=sqrt(max(1.-j2*j2,.0));if(f6==Ak) N4=-N4;L Qc=L(j2,N4,-N4,j2);c Y1=l0(Qc,F0);float Rc=Tf(r0,Y1);float Sc;if((e6==bf)||(e6==lj&&j2>=.25)){float Bk=(v&P6)!=0u?1.:.25;Sc=n4*(1./max(j2,Bk));}else{Sc=n4*j2+Rc*.5;}float Tc=Sc+Rc*Y4;if((v&ic)!=0u){float ig=n4+w5;float Ck=w5*.125;if(ig<=Tc*j2+Ck){float Dk=ig*(1./j2);d6=Y1*Dk;}else{c Uc=Y1*Tc;c Ek=c(dot(d6,d6),dot(Uc,Uc));d6=l0(Ek,inverse(L(d6,Uc)));}}c Fk=abs(I0)*d6;float jg=(Tc-dot(Fk,Y1))/(Rc*(Y4*2.));
#ifndef RENDER_MODE_DEPTH_STENCIL
if((v&Q6)!=0u) i2.y=jg;else i2.x=jg;
#endif
}
#ifndef RENDER_MODE_DEPTH_STENCIL
i2.xy*=hg;i2.y=max(i2.y,1e-4);if(x2!=.0){i2.x=m8-i2.x;}
#endif
w8=l0(r0,I0*d6);if(a7!=R9) Nc=true;}else{
#ifndef RENDER_MODE_DEPTH_STENCIL
i2=d(Lc,-1.,.0,.0);
#ifdef ENABLE_FEATHER
if(x2!=.0){i2.y=m8;i2.z=Nf;i2.w=Lc;if((v&d3)==Z7&&a7==R9){if(O1<.0){r8+=O1;O1=-O1;}float O4=E1-r8;O4=mod(O4+P7,O7)-P7;O4=clamp(O4,.0,O1);if(O4>O1*.5){O4=O1-O4;}c ca=c(sin(O4),cos(O4));
#if 0
float k2=1.+.33*log2(P7/(y4-min(O1,y4-y4/16.)));d Gk=Pf(O1,ca,.5*(k2/3.));float Hk=r9(Gk q1);float Ik=He(Hk);float Jk=(.5-Ik)*(bc*2.);float Kk=k2/max(Jk,k2);I0*=Kk;
#endif
i2=Pf(O1,ca,I0);}w8=l0(r0,(I0*x2)*F0);}else
#endif
{w8=sign(l0(I0*F0,inverse(r0)))*Y4;if(a7!=mc){w8+=F0*Xf;}}if(Pb(v,e3,mj)){i2*=d(-1.,+1.,+1.,+1.);}
#endif
if(a7==mc) gg=Vf;if((v&ec)!=0u&&a7!=pf){Nc=true;}}yk=l0(r0,gg)+w8+L1;
#ifdef RENDER_MODE_DEPTH_STENCIL
p8=d2(q8.z>>16u);
#else
i2.xy=mix(i2.xy,c(1.,-1.),Ii(j.Lk!=0u));
#endif
return!Nc;}
#endif
#if defined(VERTEX)&&defined(DRAW_INTERIOR_TRIANGLES)
e c de(U c7,S0(uint) R3
#ifdef RENDER_MODE_DEPTH_STENCIL
,S0(N) p8
#else
,S0(g) Mk
#endif
c6){R3=floatBitsToUint(c7.z)&0xffffu;B q8=i0(GB,R3*K0+1u);
#ifdef RENDER_MODE_DEPTH_STENCIL
p8=d2(q8.z>>16u);
#else
Mk=Ie(floatBitsToInt(c7.z)>>16);
#endif
c d7=c7.xy;L r0=m1(uintBitsToFloat(i0(GB,R3*K0)));c L1=uintBitsToFloat(q8.xy);d7=l0(r0,d7)+L1;return d7;}
#endif
#if defined(VERTEX)&&defined(FEATHER_ATLAS_BLIT)
e c ce(U c7,S0(uint) R3,
#ifdef RENDER_MODE_DEPTH_STENCIL
S0(N) p8,
#endif
S0(c) Nk c6){R3=floatBitsToUint(c7.z)&0xffffu;
#ifdef RENDER_MODE_DEPTH_STENCIL
p8=d2(i0(GB,R3*K0+1u).z>>16u);
#endif
c d7=c7.xy;U x8=uintBitsToFloat(i0(GB,R3*K0+2u).xyz);Nk=(d7*x8.x+x8.yz)*j.Ok;return d7;}
#endif
e g Zj(g f8,g g8,g fa){return(g8-f8)/max(1.-f8*fa,Ya);}
#ifdef PLS_IMPL_STORAGE_BUFFER
e uint Pk(J0 B3,uint Qk){uint Vc=(B3.y>>S6)*(Qk<<S6)+((B3.x>>S6)<<(S6<<1));Vc+=((B3.x&0x1cu)<<S6)+((B3.y&0x1cu)<<2);Vc+=((B3.y&0x3u)<<2)+(B3.x&0x3u);return Vc;}
#endif
