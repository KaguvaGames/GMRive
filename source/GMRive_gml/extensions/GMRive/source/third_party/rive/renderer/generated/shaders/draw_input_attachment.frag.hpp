#pragma once

#include "draw_input_attachment.frag.exports.h"

namespace rive {
namespace gpu {
namespace glsl {
const char draw_input_attachment_frag[] = R"===(#ifdef FB
layout(input_attachment_index=0,
#ifdef XE
binding=XE,
#else
binding=0,
#endif
set=N3) uniform lowp subpassInput nk;layout(location=0) out i Ec;void main(){Ec=subpassLoad(nk);}
#endif
)===";
} // namespace glsl
} // namespace gpu
} // namespace rive