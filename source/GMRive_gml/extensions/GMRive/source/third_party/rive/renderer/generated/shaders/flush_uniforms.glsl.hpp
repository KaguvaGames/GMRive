#pragma once

#include "flush_uniforms.glsl.exports.h"

namespace rive {
namespace gpu {
namespace glsl {
const char flush_uniforms[] = R"===(#ifndef g3
#define g3(P4) float P4;
#endif
#ifndef I2
#define I2(P4) uint P4;
#endif
#ifndef kg
#define kg(P4) O6 P4;
#endif
#ifndef Wc
#define Wc(P4) c P4;
#endif
#ifndef Rk
#define Rk(P4) d P4;
#endif
#ifndef lg
#define lg OB
#endif
z8(A3,lg) g3(Ce) g3(mg) g3(Ei) g3(Fi) I2(g6) I2(mb) I2(pi) I2(ri) kg(e9) Wc(Ok) Wc(ng) I2(kn) g3(ln) I2(M6) g3(o3) g3(Bf) I2(ii) g3(a4) g3(c4) g3(Yj) I2(Lk) I2(lb) g3(m9) g3(n9) I2(x5) I2(Sk) I2(Tk) I2(uk) I2(bk) ga(j)
)===";
} // namespace glsl
} // namespace gpu
} // namespace rive