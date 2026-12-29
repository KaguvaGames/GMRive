// The wall of dragons: a shader of the game on Rive's picture. Every field of the wall gets a hue of its own
varying vec2 v_uv;
uniform vec4 u_wall;    // where the middle field begins on the screen (0 to 1), and how far it is to the next one
uniform float u_much;   // 0: as drawn
void main()
{
    vec4 c = texture2D(gm_BaseTexture, v_uv);
    vec2 field = floor((v_uv - u_wall.xy) / u_wall.zw);
    float turn = (field.x * 0.37 + field.y * 0.83) * 6.2831853 * u_much;
    // turns the colour around the grey line; works with colours that are multiplied with alpha
    vec3 k = vec3(0.57735);
    c.rgb = c.rgb * cos(turn) + cross(k, c.rgb) * sin(turn) + k * dot(k, c.rgb) * (1.0 - cos(turn));
    gl_FragColor = clamp(c, 0.0, 1.0);
}
