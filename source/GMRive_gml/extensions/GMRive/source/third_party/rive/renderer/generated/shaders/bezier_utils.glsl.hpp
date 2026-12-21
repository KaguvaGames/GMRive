#pragma once

#include "bezier_utils.glsl.exports.h"

namespace rive {
namespace gpu {
namespace glsl {
const char bezier_utils[] = R"===(#ifndef pe
#define pe d
#endif
#ifndef F7
#define F7 c
#endif
e float G7(c n,c b){float si=dot(n,b);float qe=dot(n,n)*dot(b,b);return(qe==.0)?1.:clamp(si*inversesqrt(qe),-1.,1.);}e void ti(c m0,c q0,c v0,c z0,S0(c) E,S0(c) I,S0(c) F2){F2=q0-m0;c H7=v0-q0;c y9=z0-m0;I=H7-F2;E=-3.*H7+y9;}e L Fb(c m0,c q0,c v0,c z0){L t;t[0]=(any(notEqual(m0,q0))?q0:any(notEqual(q0,v0))?v0:z0)-m0;t[1]=z0-(any(notEqual(z0,v0))?v0:any(notEqual(v0,q0))?q0:m0);return t;}e float ui(c m0,c q0,c v0,c z0,float M1,float vi){c E,I,F2;ti(m0,q0,v0,z0,E,I,F2);c a3=3.*(((E*M1)+2.*I)*M1+F2);float re=length(a3);if(re==.0){return.0;}a3*=1./re;float z9=2.*dot(E,a3);float I7=3.*(z9*M1+4.*dot(I,a3))*M1+6.*dot(F2,a3);float Gb=min(M1,1.-M1);float wi=(z9*Gb*Gb+I7)*Gb;float se=min(vi,wi*.9999);float y3;if(z9==.0){y3=se/I7;}else{float W=1./z9;float b=I7*W,G1=-se*W;float J7=(-1./3.)*b,K7=.5*G1;float te=K7*K7-J7*J7*J7;if(te<.0){float A9=sqrt(J7);float E1=acos(K7/(A9*A9*A9));y3=-2.*A9*cos(E1*(1./3.)+(-y4*2./3.));}else{float E=pow(abs(K7)+sqrt(te),1./3.);if(K7<.0) E=-E;y3=E!=.0?E+J7/E:.0;}}y3=abs(y3);d t0011=M1+pe(-y3,-y3,y3,y3);d ue=(E.xyxy*t0011+2.*I.xyxy)*t0011+F2.xyxy;L r1=Fb(m0,q0,v0,z0);c xi=t0011.x<1e-3?r1[0]:ue.xy;c yi=t0011.z>1.-1e-3?r1[1]:ue.zw;return acos(G7(xi,yi));}e float B9(float n,float b){n=b<.0?-n:n;b=abs(b);return n>.0?(n<b?n/b:1.):.0;}float zi(c m0,c q0,c v0,c z0,S0(float) Hb){c ve=z0-m0;float we=length(z0-m0);if(we==.0){Hb=.5;return.0;}c F0=F7(-ve.y,ve.x)/we;float xe=dot(F0,v0-m0);float f5=dot(F0,q0-m0);float g5=f5-xe;
#if 0
float n=3.*g5;float ye=g5+f5;float G1=f5;float P2=sqrt(max(g5*g5+xe*f5,.0));if(ye<.0) P2=-P2;P2+=ye;c L7=F7(B9(P2,n),B9(G1,P2));c I6=3.*(L7*(L7*(L7*g5-(f5+g5))+f5));I6=abs(I6);Hb=I6.x>I6.y?L7.x:L7.y;return max(I6.x,I6.y);
#else
float ze=3.*g5;float I=-f5-g5;float F2=f5;float t=.5;for(int o0=0;o0<3;++o0){float Ae=ze*t;t=B9(Ae*t-F2,2.*(Ae+I));}Hb=t;return abs(t*(t*(t*ze+3.*I)+3.*F2));
#endif
}
)===";
} // namespace glsl
} // namespace gpu
} // namespace rive