#pragma once

#include "pls_load_store_ext.glsl.exports.h"

namespace rive {
namespace gpu {
namespace glsl {
const char pls_load_store_ext[] = R"===(#ifdef AB
void main(){gl_Position=vec4(mix(vec2(-1,1),vec2(1,-1),equal(gl_VertexID&ivec2(1,2),ivec2(0))),0,1);
#ifdef PC
gl_Position.y=-gl_Position.y;
#endif
}
#endif
#ifdef FB
#extension GL_EXT_shader_pixel_local_storage:require
#ifdef GL_ARM_shader_framebuffer_fetch
#extension GL_ARM_shader_framebuffer_fetch:require
#else
#extension GL_EXT_shader_framebuffer_fetch:require
#endif
#ifdef HF
#if __VERSION__>=310
layout(binding=0,std140) uniform sn{uniform highp vec4 T4;}ol;
#else
uniform mediump vec4 IF;
#endif
#endif
#ifdef GL_EXT_shader_pixel_local_storage
#ifdef LE
__pixel_local_inEXT Z1
#else
__pixel_local_outEXT Z1
#endif
{layout(rgba8) mediump vec4 H0;layout(r32ui) highp uint e1;layout(rgba8) mediump vec4 D4;layout(r32ui) highp uint y8;};
#ifndef GL_ARM_shader_framebuffer_fetch
#ifdef JF
layout(location=0) inout mediump vec4 nd;
#endif
#endif
#ifdef LE
layout(location=0) out mediump vec4 nd;
#endif
void main(){
#ifdef HF
#if __VERSION__>=310
H0=ol.T4;
#else
H0=IF;
#endif
#endif
#ifdef JF
#ifdef GL_ARM_shader_framebuffer_fetch
H0=gl_LastFragColorARM;
#else
H0=nd;
#endif
#endif
#ifdef ME
y8=0u;
#endif
#ifdef GG
e1=0u;
#endif
#ifdef LE
nd=H0;
#endif
}
#else
layout(location=0) out mediump vec4 pl;void main(){pl=vec4(0,1,0,1);}
#endif
#endif
)===";
} // namespace glsl
} // namespace gpu
} // namespace rive