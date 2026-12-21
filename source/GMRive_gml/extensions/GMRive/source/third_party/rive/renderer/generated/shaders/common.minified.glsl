#define y4 3.14159265359
#define O7 6.28318530718
#define P7 1.57079632679
#ifndef RENDER_MODE_DEPTH_STENCIL
#define Y4 float(.5)
#else
#define Y4 float(.0)
#endif
#define p4(m) F9(m,j.Ei,j.Fi)
#define Gi(a,m,G9) E2(a,d0(m)+d0(-1,0)) G9,E2(a,d0(m)+d0(0,0)) G9,E2(a,d0(m)+d0(0,-1)) G9,E2(a,d0(m)+d0(-1,-1)) G9
#define Q5(R) Q7(VC,Lb,R,Fe,float(Fe),.0).x
#define He(R) Q7(VC,Lb,R,Ge,float(Ge),.0).x
#ifdef Mb
e g H5(float x){return x;}e g H9(uint x){return float(x);}e g Hi(N x){return float(x);}e g Ie(int x){return float(x);}e i e5(d xyzw){return xyzw;}e H a9(c xy){return xy;}e i Be(B xyzw){return vec4(xyzw);}e N f4(g x){return uint(x);}e N d2(uint x){return x;}
#else
e g H5(float x){return(g) x;}e g H9(uint x){return(g) x;}e g Hi(N x){return(g) x;}e g Ie(int x){return(g) x;}e i e5(d xyzw){return(i) xyzw;}e H a9(c xy){return(H) xy;}e i Be(B xyzw){return(i) xyzw;}e N f4(g x){return(N) x;}e N d2(uint x){return(N) x;}
#endif
e g O0(g x){return x;}e H V2(H xy){return xy;}e H V2(g x,g y){H X;X.x=x,X.y=y;return X;}e H V2(g x){H X;X.x=x,X.y=x;return X;}e c F7(float x){return c(x,x);}e A g1(g x,g y,g z){A X;X.x=x,X.y=y,X.z=z;return X;}e A g1(g x){A X;X.x=x,X.y=x,X.z=x;return X;}e i x1(g x,g y,g z,g w){i X;X.x=x,X.y=y,X.z=z,X.w=w;return X;}e i x1(A xyz,g w){i X;X.xyz=xyz;X.w=w;return X;}e i x1(g x){i X;X.x=x,X.y=x,X.z=x,X.w=x;return X;}e i x1(i x){return x;}e k5 Ii(bool b){return k5(b,b);}e R7 zm(A n,A b,A G1){R7 X;X[0]=n;X[1]=b;X[2]=G1;return X;}e S7 Am(A n,A b){S7 X;X[0]=n;X[1]=b;return X;}e l5 Bm(i n,i b,i G1,i K6){l5 X;X[0]=n;X[1]=b;X[2]=G1;X[3]=K6;return X;}e L m1(d x){return L(x.xy,x.zw);}e uint ne(N x){return x;}e c L6(c n,c b,float t){return(b-n)*t+n;}e g I9(uint Je,uint M6){return Je==0u?.0:unpackHalf2x16((Je+Ji)*M6).x;}e float Nb(c N1){N1=normalize(N1);float E1=acos(clamp(N1.x,-1.,1.));return N1.y>=.0?E1:-E1;}e i Cm(i k){return x1(k.xyz*k.w,k.w);}e A A6(i Ob){return Ob.xyz*(Ob.w!=.0?1./Ob.w:.0);}e g X3(H T7){return min(T7.x,T7.y);}e g X3(A Ke){return min(X3(Ke.xy),Ke.z);}e g X3(i Le){H T7=min(Le.xy,Le.zw);g Ki=min(T7.x,T7.y);return Ki;}e g z6(H U7){return max(U7.x,U7.y);}e g z6(A Me){return max(z6(Me.xy),Me.z);}e g z6(i Ne){H U7=max(Ne.xy,Ne.zw);g Li=max(U7.x,U7.y);return Li;}e float A7(c x){return abs(x.x)+abs(x.y);}e bool Pb(uint Mi,uint Ni,uint Oi){uint Oe=Ni|Oi;return(Mi&Oe)-1u<Oe-1u;}e g Qb(g x,g Rb,g Sb){
#if defined(GL_RENDERER_MALI)||defined(VULKAN_VENDOR_ARM)
#ifdef VULKAN_VENDOR_ARM
if(VULKAN_VENDOR_ARM)
#endif
{if(x<Sb) if(x>Rb) return x;else return Rb;else return Sb;}
#endif
return clamp(x,Rb,Sb);}e g Pe(c p0,g W2,g L3){g Pi=fract(0.06711056*p0.x+0.00583715*p0.y);g Qi=fract(52.9829189*Pi);return(Qi*W2)+L3;}
#if 0
e g Dm(c p0,float W2,float L3){int x=int(p0.x);int y=int(p0.y);int Qe=(x^y);int b=(y>>1)&1;b|=(Qe&2);b|=(y&1)<<2;b|=(Qe&1)<<3;float Ri=float(b);g Si=H5(Ri)/16.0;return(Si*W2)+L3;}e g Em(c p0,float W2,float L3){p0.y*=0.5;p0.x=fract(p0.x*0.5+p0.y);p0.y=fract(p0.y);float q4=(p0.y*0.5+p0.x);return(q4*W2)+L3;}
#endif
#ifdef ENABLE_DITHER
e g Re(c p0,g W2,g L3){return ENABLE_DITHER?Pe(p0,W2,L3):.0;}e A Z2(A k,g V7,c p0,g W2,g L3){return(ENABLE_DITHER&&V7!=.0)?(Pe(p0,W2,L3)+k):k;}e A Z2(A k,g V7,g Se){return(ENABLE_DITHER&&V7!=.0)?(Se+k):k;}
#else
e g Re(c p0,float W2,float L3){return 0.;}e A Z2(A k,g V7,c p0,g W2,g L3){return k;}e A Z2(A k,g V7,g Se){return k;}
#endif
#ifdef VERTEX
e d F9(c Te,float Ti,float Ue){return d(Te.x*Ti-1.,Te.y*Ue-sign(Ue),0.,1.);}
#ifndef RENDER_MODE_DEPTH_STENCIL
e d d9(L M3,c g4,c Tb){c Ub=abs(M3[0])+abs(M3[1]);if(Ub.x!=.0&&Ub.y!=.0){c W=1./Ub;c R5=l0(M3,Tb)+g4;const float Ui=.5;return d(R5,-R5)*W.xyxy+W.xyxy+Ui;}else{return g4.xyxy;}}
#else
e float J9(uint Vi,uint Wi){float Ve=float((Vi<<Xi)|Wi);
#if defined(Mb)&&!defined(TARGET_SPIRV)
return Ve*uintBitsToFloat(0x34000000u)+uintBitsToFloat(0xbf7fffffu);
#else
return Ve*uintBitsToFloat(0x33800000u)+uintBitsToFloat(0x33000000u);
#endif
}
#ifdef ENABLE_CLIP_RECT
e void Vb(L M3,c g4,c Tb N6){
#ifndef DISABLE_CLIP_DISTANCE_FOR_UBERSHADERS
if(any(notEqual(d(M3),d(.0,.0,.0,.0)))){c R5=l0(M3,Tb)+g4.xy;gl_ClipDistance[0]=R5.x+1.;gl_ClipDistance[1]=R5.y+1.;gl_ClipDistance[2]=1.-R5.x;gl_ClipDistance[3]=1.-R5.y;}else{gl_ClipDistance[0]=gl_ClipDistance[1]=gl_ClipDistance[2]=gl_ClipDistance[3]=g4.x-.5;}
#endif
}
#endif
#endif
#endif
#if defined(FRAGMENT)&&defined(RENDER_MODE_DEPTH_STENCIL)&&!defined(FIXED_FUNCTION_COLOR_OUTPUT)
e i Wb(l5 W7,int K9){if(K9==int(0xf)){return(W7[0]+W7[1]+W7[2]+W7[3])*.25;}else{i Yi=e5(d(notEqual(K9&O6(1,2,4,8),O6(0,0,0,0))));i X=l0(W7,Yi);int L9=(K9&5)+((K9>>1)&5);L9=(L9&3)+(L9>>2);X*=O0(1./float(L9));return X;}}
#endif
#ifdef FRAGMENT
e i wb(i We,i C1){return We+C1*(1.-We.w);}
#endif
