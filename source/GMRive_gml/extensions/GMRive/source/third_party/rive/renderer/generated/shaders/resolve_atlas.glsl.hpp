#pragma once

#include "resolve_atlas.glsl.exports.h"

namespace rive {
namespace gpu {
namespace glsl {
const char resolve_atlas[] = R"===(#ifdef AB
w1(IG,h0,F,G,q){d M;M.x=(G!=2)?-1.:3.;M.y=(G!=1)?-1.:3.;M.zw=c(.0,1.);H1(M);}
#endif
#ifdef FB
e ivec2 Jg(){return ivec2(floor(gl_FragCoord));}
#ifdef EE
layout(location=0) inout B A0;layout(location=1) out i V4;void main(){V4.x=uintBitsToFloat(A0.x);}
#elif defined(FE)
#ifdef ME
__pixel_local_outEXT Z1{layout(r32f) float A0;};
#else
__pixel_local_inEXT Z1{layout(r32f) float A0;};layout(location=0) out i V4;
#endif
void main(){
#ifdef ME
A0=.0;
#else
V4.x=A0;
#endif
}
#elif defined(EXPORTED_ATLAS_RENDER_TARGET_R32UI_PLS_ANGLE)
layout(binding=0,r32ui) uniform highp upixelLocalANGLE A0;layout(location=0) out i V4;void main(){V4.x=uintBitsToFloat(pixelLocalLoadANGLE(A0).x);}
#elif defined(GE)
layout(binding=0,r32i) uniform highp coherent iimage2D Ea;layout(location=0) out i V4;void main(){V4.x=float(imageLoad(Ea,Jg()).x)*(1./vf);}
#elif defined(KF)
c3(o1,0,NF);layout(location=0) out i V4;void main(){i T=E2(NF,Jg());V4.x=(T.x-T.y)*qc+(T.z-T.w)*255.;}
#endif
#endif
)===";
} // namespace glsl
} // namespace gpu
} // namespace rive