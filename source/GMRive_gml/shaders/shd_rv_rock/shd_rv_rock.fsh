#ifdef GL_ES
precision highp float;
#endif
varying vec3 v_p;
varying vec3 v_n;
varying vec4 v_c;
varying vec2 v_t;
varying vec3 v_o;
uniform vec3 u_sun;
uniform vec4 u_look;     // seed, heat 0 to 1, haze begins, haze ends
uniform vec3 u_tint;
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
float rough(vec3 p) { return noise(p * 3.0) * 0.5 + noise(p * 7.3) * 0.28 + noise(p * 17.0) * 0.16 + noise(p * 39.0) * 0.08; }
void main()
{
    vec3 o = v_o + u_look.x;
    float far = length(v_p);
    float b = rough(o);
    vec3 n = normalize(v_n);
    float e = 0.012;
    vec3 g = vec3(rough(o + vec3(e, 0.0, 0.0)), rough(o + vec3(0.0, e, 0.0)), rough(o + vec3(0.0, 0.0, e))) - b;
    n = normalize(n - g / e * 0.055);
    vec3 v = -v_p / far;
    vec3 base = mix(vec3(0.10, 0.085, 0.085), vec3(0.42, 0.36, 0.32), smoothstep(0.25, 0.75, b)) * u_tint;
    base = mix(base, vec3(0.30, 0.42, 0.52), smoothstep(0.66, 0.74, noise(o * 5.0)) * 0.6);
    float sun = max(dot(n, u_sun), 0.0);
    vec3 c = base * (vec3(1.0, 0.90, 0.76) * sun * 2.7 + vec3(0.10, 0.07, 0.16) + vec3(0.16, 0.05, 0.22) * max(n.y, 0.0));
    c += vec3(0.38, 0.22, 0.75) * pow(1.0 - max(dot(n, v), 0.0), 3.0) * 0.32;
    c += vec3(1.0, 0.95, 0.85) * pow(max(dot(reflect(-u_sun, n), v), 0.0), 18.0) * 0.12;
    float crack = smoothstep(0.06, 0.0, abs(noise(o * 4.0) - 0.5));
    c += u_look.y * (vec3(2.6, 0.75, 0.15) * crack + vec3(0.5, 0.12, 0.02));
    float haze = smoothstep(u_look.z, u_look.w, far);
    c = mix(pow(clamp(c, 0.0, 1.0), vec3(1.0 / 2.2)), vec3(0.055, 0.035, 0.09), haze * 0.75);
    gl_FragColor = vec4(c, 1.0 - smoothstep(0.75, 1.0, haze));
}
