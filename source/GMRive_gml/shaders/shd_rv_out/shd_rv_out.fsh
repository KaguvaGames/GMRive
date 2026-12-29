#ifdef GL_ES
precision highp float;
#endif
varying vec2 v_t;
uniform sampler2D u_soft;
uniform sampler2D u_wide;
uniform vec4 u_end;      // glow, red at the edges, dark 0 to 1, width by height
void main()
{
    vec2 q = v_t - 0.5;
    vec3 c = texture2D(gm_BaseTexture, v_t).rgb;
    vec3 g = texture2D(u_soft, v_t).rgb * 0.55 + texture2D(u_wide, v_t).rgb * 0.75;
    c = 1.0 - (1.0 - c) * (1.0 - clamp(g * u_end.x, 0.0, 1.0));
    float e = smoothstep(0.30, 0.85, length(q * vec2(1.15, 1.0)));
    c *= 1.0 - 0.45 * e;
    c = mix(c, vec3(0.75, 0.05, 0.06), e * u_end.y);
    gl_FragColor = vec4(c * (1.0 - u_end.z), 1.0);
}
