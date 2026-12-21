#pragma once

#include "gradient_packing_common.glsl.exports.h"

namespace rive {
namespace gpu {
namespace glsl {
const char gradient_packing_common[] = R"===(#define cd 8.0
#ifdef AB
e d nb(c p0,L Aa,c L1,c H8,uint y5,float w4,float l){d a2;a2.xy=l0(Aa,p0)+L1;bool v4=(H8.x<0.0);H8.x=max(H8.x,0.0);a2.z=H8.y+(float(y5)/cd)+(H8.x*(j5/cd));a2.z=(v4)?-a2.z:a2.z;a2.w=(l*-0.5-0.25)-round(w4*255.0);return a2;}
#endif
#ifdef FB
e c xg(float y5,c I8,c h3,bool v4){
#ifdef KE
if(KE&&y5==float(sj)){float t=Nb(I8)*(1.0/O7);return c(t,h3.y);}else
#endif
{float t=(y5==float(rj))?I8.x:length(I8.xy);t=clamp(t,0.0,1.0);float Zk=v4?(1.0-j5):j5;float x=t*Zk+h3.x;return c(x,h3.y);}}e c ni(float y5,c I8,c yg,bool v4,float dd,float ed){const float fd=0.5*j5;c h3=c(yg.x*j5+fd,yg.y*dd+ed);return xg(y5,I8,h3,v4);}e c Db(d a2,float dd,float ed){const float fd=0.5*j5;bool v4=a2.z<0.0;a2.z=abs(a2.z);c h3;h3.y=floor(a2.z);h3.x=(a2.z-h3.y)*cd+fd;h3.y=h3.y*dd+ed;float y5=floor(h3.x);return xg(y5,a2.xy,h3,v4);}e g mk(d a2){return fract(a2.w)*-2.0+1.5;}e g Hf(d a2){const float al=-1.0/255.0;return ceil(a2.w)*al;}
#endif
)===";
} // namespace glsl
} // namespace gpu
} // namespace rive