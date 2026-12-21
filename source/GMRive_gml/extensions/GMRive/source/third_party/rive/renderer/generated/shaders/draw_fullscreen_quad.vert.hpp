#pragma once

#include "draw_fullscreen_quad.vert.exports.h"

namespace rive {
namespace gpu {
namespace glsl {
const char draw_fullscreen_quad_vert[] = R"===(#ifdef AB
k1(h0) l1 w1(YB,h0,F,i4,T6){d M;M.x=(i4&1)==0?-1.:1.;M.y=(i4&2)==0?-1.:1.;M.z=0.;M.w=1.;H1(M);}
#endif
)===";
} // namespace glsl
} // namespace gpu
} // namespace rive