e bool o5(){
#ifdef DS_STROKE
if(DS_STROKE) return true;
#endif
return false;}e bool ak(uint V9){
#ifdef DS_STROKE
if(DS_STROKE) return(V9&lf)!=0u;
#endif
return true;}
#ifdef VERTEX
k1(h0) l1
#endif
n2 E0 V(0,d,T0);
#ifdef ENABLE_ADVANCED_BLEND
OPTIONALLY_FLAT V(1,g,Y0);
#endif
#ifdef ENABLE_MODULATED_IMAGE
E0 V(2,U,v1);
#endif
S1
#ifdef VERTEX
w1(YB,h0,F,i4,T6){c0(T0,d);
#ifdef ENABLE_ADVANCED_BLEND
c0(Y0,g);
#endif
#ifdef ENABLE_MODULATED_IMAGE
c0(v1,U);
#endif
int f3=i4;int vc;int U6;int W9;float I0=.0;float l=1.;bool Cf=false;if(o5()){uint wc=uint(f3)>>Ye;wc=min(wc,j.bk-1u);int ck=int(bitfieldExtract(uint(f3),0,Ye));int dk=
#ifndef DS_STROKE
0;
#else
int(i8(WE,wc));
#endif
f3=dk|ck;vc=int(bitfieldExtract(uint(f3),ac,X7-ac));U6=int(bitfieldExtract(uint(f3),Zb,P9-Zb));W9=int(Yb);uint ek=bitfieldExtract(uint(f3),P9,ac-P9);uint fk=bitfieldExtract(uint(f3),0,Zb);uint xc=ek+fk;I0=xc<2u?1.:-1.;if(xc==0u||xc==3u) l=.0;}else{bool yc=(f3&gj)!=0;int zc=ej(yc);vc=int(bitfieldExtract(uint(f3),zc,X7-zc));U6=int(bitfieldExtract(uint(f3),0,zc));W9=yc?int(aj):int(Yb);if(!yc&&U6==fj){U6=0;Cf=true;}}int j4=vc*W9+U6;B H2=J4(j4);uint v=H2.w;uint p5=v&kc;bool Df=false;if(U6==W9&&(v&Q9)!=0u){--p5;Df=true;}uint j8=(max(p5,1u)-1u)*2u;B X1=i0(FC,j8);c Ef=uintBitsToFloat(X1.xy);uint V9=X1.z;uint j0=V9&lc;uint gk=X1.w;B Ff=i0(FC,j8+1u);uint X9=Ff.x;uint Gf=Ff.y;N V6=d2(X9>>16u);if(Df){H2=J4(ak(V9)?int(gk):j4-1);v=H2.w;}c q5=uintBitsToFloat(H2.xy);uint Y9;if(o5()){Y9=uint(l*254.);bool hk=(f3&hj)!=0;if(!hk)++Y9;}else{Y9=0xffu;}if(o5()){float r5=(l==.0)?I0:.0;bool ik=(f3&ij)!=0;if(!ik){if(Pb(v,nj,e3)){I0=-I0;r5=-r5;}if((v&Q6)!=0u) I0=min(I0,.0);if((v&jc)!=0u) I0=max(I0,.0);if((v&kf)!=0u){l*=uintBitsToFloat(H2.z);}else{c X5=unpackUnorm2x16(H2.z)*(2.*S9)+-S9;float jk=Ef.y;q5+=X5*(I0*jk);}if((v&jf)!=0u) r5=.5*I0;}if(r5!=.0){if((v&ef)!=0u) q5.x-=r5;if((v&gf)!=0u) q5.x+=r5;if((v&ff)!=0u) q5.y-=r5;if((v&hf)!=0u) q5.y+=r5;}}else if(Cf){q5=Ef;}c p0=q5;
#ifdef ENABLE_RENDER_TARGET_BOTTOM_UP
if(j.lb!=0u){p0.y=float(j.mb)-p0.y;}
#endif
#ifdef ENABLE_CLIP_RECT
if(ENABLE_CLIP_RECT){L M3=m1(uintBitsToFloat(i0(GB,j0*K0+5u)));d g4=uintBitsToFloat(i0(GB,j0*K0+6u));Vb(M3,g4.xy,p0 K4);}
#endif
bool kk=(f3&Ze)!=0;if(kk){T0=d(.0,.0,.0,.0);
#ifdef ENABLE_ADVANCED_BLEND
Y0=float(E3);
#endif
#ifdef ENABLE_MODULATED_IMAGE
v1=U(0.0,0.0,0.0);
#endif
}else{uint B2=bitfieldExtract(X9,0,4);bool N2=false;
#ifdef ENABLE_ADVANCED_BLEND
if(ENABLE_ADVANCED_BLEND){uint f2=bitfieldExtract(X9,4,4);Y0=float(f2);N2=f2!=E3;}
#endif
if(B2==vb){T0=d(unpackUnorm4x8(Gf));if(N2){T0.w*=l;}else{T0*=l;}}else{L Ac=m1(uintBitsToFloat(i0(GB,j0*K0+3u)));d k8=uintBitsToFloat(i0(GB,j0*K0+4u));float w4=uintBitsToFloat(Gf);T0=nb(p0,Ac,k8.xy,k8.zw,B2,w4,l);}
#ifdef ENABLE_MODULATED_IMAGE
if(ENABLE_MODULATED_IMAGE&&(X9&qf)!=0u){L Bc=m1(uintBitsToFloat(i0(GB,j0*K0+7u)));d l8=uintBitsToFloat(i0(GB,j0*K0+8u));c B3=l0(Bc,p0)+l8.xy;float Cc=1.+l8.z;v1=U(B3.x,B3.y,Cc);}else{v1=U(0.0,0.0,0.0);}
#endif
}d M=p4(q5);
#ifdef POST_INVERT_Y
M.y=-M.y;
#endif
M.z=J9(V6,Y9);g0(T0);
#ifdef ENABLE_ADVANCED_BLEND
g0(Y0);
#endif
#ifdef ENABLE_MODULATED_IMAGE
g0(v1);
#endif
H1(M);}
#endif
#ifdef FRAGMENT
#ifdef RENDER_TO_UAV
U1(KB)
#else
r2(i,KB)
#endif
{C(T0,d);
#ifdef ENABLE_MODULATED_IMAGE
C(v1,U);
#endif
#ifdef ENABLE_ADVANCED_BLEND
C(Y0,g);
#endif
#ifdef ENABLE_ADVANCED_BLEND
N f2=f4(Y0);bool N2=ENABLE_ADVANCED_BLEND&&f2!=E3;
#else
const bool N2=false;
#endif
i k;if(T0.w>=.0){k=e5(T0);}else{c lk=Db(T0,j.m9,j.n9);k=p2(BD,o9,lk,.0);if(o5()){k.w*=mk(T0);}if(!N2){k.xyz*=k.w;k.w*=Hf(T0);}}
#ifdef ENABLE_MODULATED_IMAGE
if(ENABLE_MODULATED_IMAGE&&v1.z>0.0){g Dc=v1.z-1.;i W1=J6(DC,M5,v1.xy,Dc);if(N2) W1=x1(A6(W1),W1.w);k*=W1;}
#endif
#if defined(ENABLE_ADVANCED_BLEND)&&!defined(FIXED_FUNCTION_COLOR_OUTPUT)
#ifdef RENDER_TO_UAV
i W0=H4(MC);
#else
i W0=I4(LD);
#endif
k.xyz=D5(k.xyz,W0,f2);k.xyz*=k.w;
#elif defined(RENDER_TO_UAV)
i W0=H4(MC);
#endif
k.xyz=Z2(k.xyz,k.w,Z.xy,j.a4,j.c4);
#ifdef RENDER_TO_UAV
if(any(notEqual(k,x1(.0)))){W5(MC,wb(k,W0));}
#endif
#ifdef RENDER_TO_UAV
g2
#else
v2(k);
#endif
}
#endif
