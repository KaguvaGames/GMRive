#pragma once

#include "draw_msaa_resolve.frag.exports.h"

namespace rive {
namespace gpu {
namespace glsl {
const char draw_msaa_resolve_frag[] = R"===(#ifdef FB
layout(input_attachment_index=0,binding=J3,set=N3) uniform lowp subpassInputMS Z9;layout(location=0) out i Ec;void main(){Ec=(subpassLoad(Z9,0)+subpassLoad(Z9,1)+subpassLoad(Z9,2)+subpassLoad(Z9,3))*.25;}
#endif
)===";
} // namespace glsl
} // namespace gpu
} // namespace rive