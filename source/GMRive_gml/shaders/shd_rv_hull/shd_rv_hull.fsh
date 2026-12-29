#ifdef GL_ES
precision highp float;
#endif
varying vec3 v_p;
varying vec3 v_n;
varying vec4 v_c;
varying vec2 v_t;
// The cabin. v_t: how much it shines by itself, how smooth it is
uniform vec3 u_eye;
uniform vec3 u_sun;
uniform vec4 u_glow[6];      // the screens: place, strength
uniform vec3 u_shine[6];     // and their colours
uniform vec3 u_alarm;
float hash(vec3 p)
{
    p = fract(p * 0.3183099 + vec3(0.1, 0.17, 0.13));
    p *= 17.0;
    return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}
float noise(vec3 x)
{
    vec3 i = floor(x);
    vec3 f = fract(x);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(mix(hash(i), hash(i + vec3(1.0, 0.0, 0.0)), f.x), mix(hash(i + vec3(0.0, 1.0, 0.0)), hash(i + vec3(1.0, 1.0, 0.0)), f.x), f.y),
               mix(mix(hash(i + vec3(0.0, 0.0, 1.0)), hash(i + vec3(1.0, 0.0, 1.0)), f.x), mix(hash(i + vec3(0.0, 1.0, 1.0)), hash(i + vec3(1.0, 1.0, 1.0)), f.x), f.y), f.z);
}
void main()
{
    vec3 v = u_eye - v_p;
    float far = length(v);
    v /= far;
    vec3 n = normalize(v_n);
    if (dot(n, v) < 0.0) n = -n;
    vec3 base = pow(v_c.rgb, vec3(2.2));
    float grain = noise(v_p * 260.0) * 0.5 + noise(v_p * 90.0) * 0.5;
    base *= 0.86 + 0.28 * grain;
    float gloss = v_t.y;
    vec3 c = base * (vec3(0.26, 0.29, 0.42) * (0.55 + 0.45 * n.z) + vec3(0.30, 0.16, 0.42) * max(dot(n, normalize(vec3(-0.2, 1.0, 0.35))), 0.0) * 0.5);
    // sunlight through the window, only on what is high enough
    float open = smoothstep(-0.62, -0.30, v_p.z) * smoothstep(0.3, 1.0, v_p.y);
    float sun = max(dot(n, u_sun), 0.0) * open;
    c += base * vec3(1.0, 0.88, 0.72) * sun * 1.6;
    c += vec3(1.0, 0.9, 0.78) * pow(max(dot(reflect(-u_sun, n), v), 0.0), 40.0) * gloss * open * 0.6;
    for (int i = 0; i < 6; i++)
    {
        vec3 l = u_glow[i].xyz - v_p;
        float d2 = dot(l, l);
        l /= sqrt(d2);
        float at = u_glow[i].w / (1.0 + 26.0 * d2);
        c += u_shine[i] * at * (base * (max(dot(n, l), 0.0) * 1.4 + 0.12) + gloss * 0.35 * pow(max(dot(reflect(-l, n), v), 0.0), 22.0));
    }
    c += base * u_alarm * (0.35 + 0.65 * max(n.z, 0.0));
    // the edges catch the light of the gas outside
    c += vec3(0.42, 0.28, 0.72) * pow(1.0 - max(dot(n, v), 0.0), 4.0) * 0.10 * (0.3 + gloss);
    c = mix(c, pow(v_c.rgb, vec3(2.2)) * 1.5, clamp(v_t.x, 0.0, 1.0));
    c = c * v_c.a;
    gl_FragColor = vec4(pow(clamp(c, 0.0, 1.0), vec3(1.0 / 2.2)), 1.0);
}
