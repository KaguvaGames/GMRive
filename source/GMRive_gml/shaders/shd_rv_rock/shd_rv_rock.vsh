attribute vec3 in_Position;
attribute vec3 in_Normal;
attribute vec4 in_Colour;
attribute vec2 in_TextureCoord;
varying vec3 v_p;
varying vec3 v_n;
varying vec4 v_c;
varying vec2 v_t;
varying vec3 v_o;
void main()
{
    vec4 p = vec4(in_Position, 1.0);
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * p;
    v_p = (gm_Matrices[MATRIX_WORLD] * p).xyz;
    v_n = (gm_Matrices[MATRIX_WORLD] * vec4(in_Normal, 0.0)).xyz;
    v_o = in_Position;
    v_c = in_Colour;
    v_t = in_TextureCoord;
}
