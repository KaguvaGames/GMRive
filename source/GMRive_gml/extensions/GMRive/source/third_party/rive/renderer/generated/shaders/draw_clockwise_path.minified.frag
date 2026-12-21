#ifdef FRAGMENT
C2
#ifndef FIXED_FUNCTION_COLOR_OUTPUT
U0(J3,H0);
#endif
y1(I5,e1);
#ifndef FIXED_FUNCTION_COLOR_OUTPUT
sc(d8,tc);
#endif
y1(C7,O3);D2
#ifdef FIXED_FUNCTION_COLOR_OUTPUT
v3(KB)
#else
U1(KB)
#endif
{C(T0,d);
#ifdef ENABLE_MODULATED_IMAGE
C(v1,U);
#endif
#ifdef DRAW_INTERIOR_TRIANGLES
C(A2,g);
#else
C(f0,Q3);
#endif
C(G0,g);
#ifdef ENABLE_CLIPPING
C(G2,H);
#endif
#ifdef ENABLE_CLIP_RECT
C(i1,d);
#endif
#ifdef ENABLE_ADVANCED_BLEND
C(Y0,g);
#endif
g P3=
#ifdef DRAW_INTERIOR_TRIANGLES
A2;
#else
Vj(f0);
#endif
i z1;g h4;
#if defined(DRAW_INTERIOR_TRIANGLES)&&defined(BORROWED_COVERAGE_PASS)
if(!BORROWED_COVERAGE_PASS)
#endif
{z1=T9(
#ifdef ENABLE_MODULATED_IMAGE
v1,
#endif
#ifdef ENABLE_ADVANCED_BLEND
f4(Y0),
#endif
T0 K3);h4=1.;
#ifdef ENABLE_CLIP_RECT
if(ENABLE_CLIP_RECT){g Wj=X3(e5(i1));h4=min(Wj,h4);}
#endif
}Q2;
#if defined(DRAW_INTERIOR_TRIANGLES)&&defined(BORROWED_COVERAGE_PASS)
if(BORROWED_COVERAGE_PASS){p1(O3,packHalf2x16(V2(P3,G0)));
#ifndef FIXED_FUNCTION_COLOR_OUTPUT
R2(H0);
#endif
}else
#endif
{H e8=unpackHalf2x16(n1(O3));g U9=e8.y;g n5=U9==G0?e8.x:O0(.0);g wf=
#ifndef DRAW_INTERIOR_TRIANGLES
E7(f0)?max(n5,P3):
#endif
n5+P3;
#ifdef ENABLE_CLIPPING
if(ENABLE_CLIPPING&&G2.x!=.0){H V0=unpackHalf2x16(n1(e1));g S5=V0.y;g Xj=S5==G2.x?V0.x:O0(.0);h4=min(Xj,h4);}
#endif
h4=max(h4,.0);g f8=Qb(n5,.0,h4);g g8=Qb(wf,.0,h4);
#ifdef ENABLE_DITHER
g uc;if(ENABLE_DITHER){uc=Re(Z.xy,j.a4,j.c4);}
#endif
#ifndef FIXED_FUNCTION_COLOR_OUTPUT
i W0=d1(H0);
#ifdef ENABLE_ADVANCED_BLEND
if(ENABLE_ADVANCED_BLEND&&Y0!=H9(E3)){if(g8!=.0){if(f8==.0){z1.xyz=D5(z1.xyz,W0,f4(Y0));
#ifndef DRAW_INTERIOR_TRIANGLES
if(g8<h4){A xf=z1.xyz;
#ifdef ENABLE_DITHER
if(ENABLE_DITHER){xf+=uc*j.Yj;}
#endif
X0(tc,x1(xf,0.0));}
#endif
}else{z1.xyz=d1(tc).xyz;R2(tc);}}z1.xyz*=z1.w;}
#endif
#endif
z1*=Zj(f8,g8,z1.w);
#ifdef ENABLE_DITHER
z1.xyz=Z2(z1.xyz,z1.w,uc);
#endif
#ifndef DRAW_INTERIOR_TRIANGLES
#ifdef ENABLE_ADVANCED_BLEND
#define yf (!ENABLE_ADVANCED_BLEND||Y0==H9(E3))&&z1.w>=1.
#else
#define yf z1.w>=1.
#endif
zf(yf,O3,packHalf2x16(V2(wf,G0)));
#else
w2(O3);
#endif
#ifndef FIXED_FUNCTION_COLOR_OUTPUT
Af(z1.x+z1.y+z1.z+z1.w==.0,H0,W0*(1.-z1.w)+z1);
#endif
}w2(e1);S2;
#ifdef FIXED_FUNCTION_COLOR_OUTPUT
q2=z1;x4
#else
g2;
#endif
}
#endif
