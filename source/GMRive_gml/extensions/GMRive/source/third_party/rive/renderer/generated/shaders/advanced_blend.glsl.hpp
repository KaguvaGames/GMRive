#pragma once

#include "advanced_blend.glsl.exports.h"

namespace rive {
namespace gpu {
namespace glsl {
const char advanced_blend[] = R"===(#ifdef FB
#ifdef RE
layout(
#ifdef HC
blend_support_all_equations
#else
blend_support_multiply,blend_support_screen,blend_support_overlay,blend_support_darken,blend_support_lighten,blend_support_colordodge,blend_support_colorburn,blend_support_hardlight,blend_support_softlight,blend_support_difference,blend_support_exclusion
#endif
) out;
#endif
#ifdef K
#ifdef HC
g Vd(A G1){return dot(G1,g1(.30,.59,.11));}A Ua(A Wd,A Va){g Wa=Vd(Va);A Xa=Wd-Vd(Wd);H Xd=V2(Wa,1.0-Wa)/max(V2(Ya),V2(-X3(Xa),z6(Xa)));g Gh=min(O0(1.0),min(Xd.x,Xd.y));return Xa*Gh+Wa;}A Yd(A Z8,A Zd,A Va){float Hh=z6(Zd)-X3(Zd);Z8-=X3(Z8);float Ih=z6(Z8);float W2=Hh/max(Ya,Ih);return Ua(Z8*W2,Va);}
#endif
A Jh(A x0,i C1,N Za){A C0=A6(C1);A h1;switch(Za){case E3:h1=x0;break;case Kh:h1=x0.xyz*C0.xyz;break;case Lh:h1=x0.xyz+C0.xyz-x0.xyz*C0.xyz;break;case Mh:{A y7=x0*C0;h1=2.0*mix(y7,x0+C0-y7-0.5,greaterThan(C0,g1(0.5)));break;}case Nh:h1=min(x0.xyz,C0.xyz);break;case Oh:h1=max(x0.xyz,C0.xyz);break;case Ph:{C1.xyz=clamp(C1.xyz,g1(.0),C1.www);A ae=clamp(1.-x0,g1(.0),g1(1.))*C1.w;h1=mix(min(g1(1.),C1.xyz/ae),sign(C1.xyz),equal(ae,g1(.0)));break;}case Rh:{x0=clamp(x0,g1(.0),g1(1.));C1.xyz=clamp(C1.xyz,g1(.0),C1.www);if(C1.w==.0) C1.w=1.;A be=C1.w-C1.xyz;h1=1.-mix(min(g1(1.),be/(x0*C1.w)),sign(be),equal(x0,g1(.0)));break;}case Sh:{A y7=x0*C0;h1=2.0*mix(y7,x0+C0-y7-0.5,greaterThan(x0,g1(0.5)));break;}case Th:{for(int o0=0;o0<3;++o0){if(x0[o0]<=0.5) h1[o0]=(1.0-C0[o0]);else if(C0[o0]<=0.25) h1[o0]=((16.0*C0[o0]-12.0)*C0[o0]+3.0);else h1[o0]=(inversesqrt(C0[o0])-1.0);}h1=C0+C0*(2.0*x0-1.0)*h1;break;}case Uh:h1=abs(C0.xyz-x0.xyz);break;case Vh:h1=x0.xyz+C0.xyz-2.*x0.xyz*C0.xyz;break;
#ifdef HC
case Wh:if(HC){x0.xyz=clamp(x0.xyz,g1(.0),g1(1.));h1=Yd(x0.xyz,C0.xyz,C0.xyz);}break;case Xh:if(HC){x0.xyz=clamp(x0.xyz,g1(.0),g1(1.));h1=Yd(C0.xyz,x0.xyz,C0.xyz);}break;case Yh:if(HC){x0.xyz=clamp(x0.xyz,g1(.0),g1(1.));h1=Ua(x0.xyz,C0.xyz);}break;case Zh:if(HC){x0.xyz=clamp(x0.xyz,g1(.0),g1(1.));h1=Ua(C0.xyz,x0.xyz);}break;
#endif
}return h1;}e A D5(A x0,i C1,N Za){A h1=Jh(x0,C1,Za);return mix(x0,h1,g1(C1.w));}
#endif
#endif
)===";
} // namespace glsl
} // namespace gpu
} // namespace rive