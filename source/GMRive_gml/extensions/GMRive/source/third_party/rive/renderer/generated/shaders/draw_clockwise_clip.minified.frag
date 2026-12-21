#ifdef FRAGMENT
C2
#ifndef FIXED_FUNCTION_COLOR_OUTPUT
U0(J3,H0);
#endif
y1(I5,e1);
#ifndef FIXED_FUNCTION_COLOR_OUTPUT
sc(d8,D4);
#endif
y1(C7,O3);D2 U1(KB){C(G2,H);g D1=-G2.x;
#ifdef DRAW_INTERIOR_TRIANGLES
C(A2,g);g P3=A2;
#else
C(f0,Q3);g P3=f0.x;
#endif
Q2;H V0;g S5,T5;
#if defined(DRAW_INTERIOR_TRIANGLES)&&defined(BORROWED_COVERAGE_PASS)
if(BORROWED_COVERAGE_PASS){T5=P3;}else
#endif
{V0=unpackHalf2x16(n1(e1));S5=V0.y;g n5=S5==D1?V0.x:O0(.0);T5=n5+P3;}
#ifdef ENABLE_NESTED_CLIPPING
g U5=G2.y;if(ENABLE_NESTED_CLIPPING&&U5!=.0){g E4=.0;
#if defined(DRAW_INTERIOR_TRIANGLES)&&defined(BORROWED_COVERAGE_PASS)
if(BORROWED_COVERAGE_PASS){V0=unpackHalf2x16(n1(e1));S5=V0.y;}
#endif
if(S5!=D1){E4=S5==U5?V0.x:.0;p1(O3,packHalf2x16(V2(E4,qj)));}else{E4=unpackHalf2x16(n1(O3)).x;w2(O3);}T5=min(T5,E4);}else
#endif
{w2(O3);}p1(e1,packHalf2x16(V2(T5,D1)));
#ifndef FIXED_FUNCTION_COLOR_OUTPUT
R2(H0);
#endif
S2;g2;}
#endif
