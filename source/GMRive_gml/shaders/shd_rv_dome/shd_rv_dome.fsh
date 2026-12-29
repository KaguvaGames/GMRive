#ifdef GL_ES
precision highp float;
#endif
varying vec2 v_t;
void main() { gl_FragColor = vec4(texture2D(gm_BaseTexture, v_t).rgb, 1.0); }
