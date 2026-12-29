#ifdef GL_ES
precision highp float;
#endif
varying vec3 v_p;
varying vec3 v_n;
varying vec4 v_c;
varying vec2 v_t;
// Light that is added: stars, beams, sparks. Soft towards all sides
void main()
{
    vec2 q = v_t * 2.0 - 1.0;
    float a = max(1.0 - dot(q, q), 0.0);
    gl_FragColor = vec4(v_c.rgb * v_c.a * a * a, 0.0);
}
