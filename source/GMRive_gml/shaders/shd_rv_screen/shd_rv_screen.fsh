#ifdef GL_ES
precision highp float;
#endif
varying vec3 v_p;
varying vec3 v_n;
varying vec4 v_c;
varying vec2 v_t;
// A picture of Rive as a screen behind glass, or in the air (u_kind.x 1). u_kind.y: how bright
uniform vec4 u_kind;
void main()
{
    vec4 t = texture2D(gm_BaseTexture, v_t);
    if (u_kind.x > 0.5) { gl_FragColor = t * u_kind.y; return; }
    vec2 q = abs(v_t - 0.5) * 2.0;
    float corner = length(max(q - vec2(1.0 - u_kind.z, 1.0 - u_kind.w), 0.0) / vec2(u_kind.z, u_kind.w));
    if (corner > 1.0) discard;
    vec3 c = t.rgb * u_kind.y;
    c *= 1.0 - 0.35 * pow(max(q.x, q.y), 8.0);
    // glass: a soft streak of light from the window
    float s = v_t.x * 0.8 + v_t.y;
    c += vec3(0.55, 0.65, 0.95) * 0.055 * smoothstep(0.62, 0.35, s) * smoothstep(1.0, 0.0, v_t.y);
    gl_FragColor = vec4(c, 1.0);
}
