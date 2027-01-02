#ifdef GL_ES
precision highp float;
#endif
// The whole sky in one picture, drawn once: clouds of gas, a planet with rings and its moon
varying vec2 v_t;
uniform vec3 u_sun;
uniform float u_octaves; // always 6: a loop with an end that is not known stays a loop, and Direct3D compiles it in seconds, not in a minute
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
float fbm(vec3 p)
{
    float a = 0.5;
    float s = 0.0;
    for (int i = 0; i < 6; i++) { if (float(i) >= u_octaves) break; s += a * noise(p); p = p * 2.03 + 7.1; a *= 0.5; }
    return s;
}
// the near place where a ray from the middle meets a ball, or -1
float ball(vec3 d, vec3 c, float r)
{
    float b = dot(d, c);
    float h = b * b - dot(c, c) + r * r;
    if (h < 0.0 || b < 0.0) return -1.0;
    return b - sqrt(h);
}
void main()
{
    float a = (v_t.x - 0.5) * 6.2831853;
    float l = (0.5 - v_t.y) * 3.1415927;
    vec3 d = vec3(sin(a) * cos(l), cos(a) * cos(l), sin(l));
    // gas
    vec3 q = d * 2.1;
    vec3 w = vec3(fbm(q + 3.1), fbm(q + 17.7), fbm(q + 31.3));
    float n = fbm(q + w * 2.2);
    float m = fbm(q * 1.7 - w * 1.6 + 9.0);
    float band = exp(-pow((d.z + 0.25 * d.x - 0.12 + 0.25 * (w.x - 0.5)) * 2.6, 2.0));
    vec3 c = vec3(0.004, 0.006, 0.016);
    c += band * pow(n, 2.2) * vec3(0.55, 0.10, 0.62) * 1.25;
    c += band * pow(m, 3.0) * vec3(0.05, 0.42, 0.85) * 1.5;
    c += pow(max(n * m * 2.3 - 0.35, 0.0), 2.0) * band * vec3(1.6, 0.75, 0.42);
    c *= 1.0 - 0.85 * smoothstep(0.42, 0.66, fbm(q * 2.6 + w * 3.0 + 40.0));
    c = pow(c, vec3(1.35)) * 0.62;
    // moon
    vec3 mc = normalize(vec3(0.17, 1.0, 0.245));
    float t = ball(d, mc, 0.022);
    if (t > 0.0)
    {
        vec3 u = (d * t - mc) / 0.022;
        float li = max(dot(u, u_sun), 0.0);
        c = vec3(0.62, 0.60, 0.66) * li * (0.55 + 0.6 * noise(u * 4.0 + 5.0) * noise(u * 9.0));
    }
    // planet
    vec3 pc = normalize(vec3(-0.27, 1.0, 0.13));
    float r = 0.15;
    vec3 ax = normalize(vec3(0.30, -0.30, 0.90));
    t = ball(d, pc, r);
    float edge = length(cross(d, pc)) / r;
    c += vec3(0.25, 0.5, 1.0) * 0.5 * exp(-max(edge - 1.0, 0.0) * 14.0) * step(1.0, edge) * clamp(0.5 + 3.0 * dot(d - pc, u_sun), 0.0, 1.0);
    if (t > 0.0)
    {
        vec3 u = (d * t - pc) / r;
        float h = dot(u, ax);
        float wob = fbm(vec3(u.xy * 2.5, h * 9.0)) - 0.5;
        float s = fbm(vec3(h * 13.0 + wob * 2.2, 1.7, 4.2));
        vec3 g = mix(vec3(0.75, 0.36, 0.20), vec3(0.98, 0.80, 0.56), smoothstep(0.3, 0.7, s));
        g = mix(g, vec3(0.42, 0.20, 0.30), smoothstep(0.56, 0.8, fbm(vec3(h * 22.0 + wob * 3.0, 8.0, 2.0))));
        float li = dot(u, u_sun);
        // the shadow of the rings
        float k = -dot(u, ax) / dot(u_sun, ax);
        float sr = length(u + u_sun * k);
        float sh = (k > 0.0 && sr > 1.35 && sr < 2.25) ? 0.45 : 1.0;
        c = g * (smoothstep(-0.12, 0.9, li) * 1.05 * sh + 0.012);
        float f = pow(1.0 - max(dot(u, -d), 0.0), 3.0);
        c += vec3(0.35, 0.6, 1.0) * f * 0.8 * smoothstep(-0.2, 0.6, li);
    }
    // rings
    float k2 = dot(pc, ax) / dot(d, ax);
    if (k2 > 0.0)
    {
        vec3 u = (d * k2 - pc) / r;
        float rr = length(u);
        if (rr > 1.3 && rr < 2.3 && (t < 0.0 || k2 < t))
        {
            float den = smoothstep(1.3, 1.38, rr) * (1.0 - smoothstep(2.2, 2.3, rr)) * (0.35 + 0.65 * noise(vec3(rr * 26.0, 2.0, 3.0)));
            den *= 1.0 - 0.9 * smoothstep(0.03, 0.0, abs(rr - 1.86));
            float b = dot(u, u_sun);
            float dark = (b < 0.0 && length(u - u_sun * b) < 1.0) ? 0.08 : 1.0;
            c = mix(c, vec3(0.92, 0.78, 0.62) * dark * (0.55 + 0.45 * noise(vec3(rr * 60.0, 9.0, 1.0))), den * 0.88);
        }
    }
    c = pow(clamp(c, 0.0, 1.0), vec3(1.0 / 2.2));
    c += (hash(d * 713.0) - 0.5) / 255.0;
    gl_FragColor = vec4(c, 1.0);
}
