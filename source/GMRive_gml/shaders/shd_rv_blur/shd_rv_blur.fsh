#ifdef GL_ES
precision highp float;
#endif
varying vec2 v_t;
uniform vec4 u_step;     // direction, what is dark enough to leave out, 1: leave it out
void main()
{
    vec3 s = vec3(0.0);
    float w = 0.0;
    for (int i = -6; i <= 6; i++)
    {
        float f = float(i);
        float g = exp(-f * f / 14.0);
        vec3 c = texture2D(gm_BaseTexture, v_t + u_step.xy * f).rgb;
        if (u_step.w > 0.5) c *= smoothstep(u_step.z, 1.0, max(c.r, max(c.g, c.b)));
        s += c * g;
        w += g;
    }
    gl_FragColor = vec4(s / w, 1.0);
}
