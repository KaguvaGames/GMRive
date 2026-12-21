#ifdef VERTEX
k1(H3) O(0,c,TC);l1 k1(Z3) O(1,c,UC);l1 k1(I1) O(bb,d,ZB);O(cb,d,SB);O(db,d,PB);O(eb,uint,AC);O(fb,uint,BC);O(gb,uint,CC);O(hb,uint,OC);O(ob,d,JC);l1
#endif
n2 E0 V(0,c,V5);
#ifdef ENABLE_CLIPPING
OPTIONALLY_FLAT V(1,g,k4);
#endif
#if defined(ENABLE_CLIP_RECT)&&!defined(RENDER_MODE_DEPTH_STENCIL)
E0 V(2,d,i1);
#endif
OPTIONALLY_FLAT V(3,i,e2);
#ifdef ENABLE_ADVANCED_BLEND
F3 V(4,N,T1);
#endif
S1
#ifdef VERTEX
z4 A4 B7(YB,H3,I3,Z3,p3,I1,k0,G){P(G,I3,TC,c);P(G,p3,UC,c);P(q,k0,ZB,d);P(q,k0,SB,d);P(q,k0,PB,d);P(q,k0,AC,uint);P(q,k0,BC,uint);P(q,k0,CC,uint);P(q,k0,OC,uint);P(q,k0,JC,d);c0(V5,c);
#ifdef ENABLE_CLIPPING
c0(k4,g);
#endif
#if defined(ENABLE_CLIP_RECT)&&!defined(RENDER_MODE_DEPTH_STENCIL)
c0(i1,d);
#endif
c0(e2,i);
#ifdef ENABLE_ADVANCED_BLEND
c0(T1,N);
#endif
c y0=l0(m1(ZB),TC)+PB.xy;V5=UC*JC.zw+JC.xy;
#ifdef ENABLE_CLIPPING
if(ENABLE_CLIPPING){k4=I9(BC,j.M6);}
#endif
#ifdef ENABLE_CLIP_RECT
if(ENABLE_CLIP_RECT){
#ifndef RENDER_MODE_DEPTH_STENCIL
i1=d9(m1(SB),PB.zw,y0 K4);
#else
Vb(m1(SB),PB.zw,y0 K4);
#endif
}
#endif
d M=p4(y0);
#ifdef POST_INVERT_Y
M.y=-M.y;
#endif
#ifdef RENDER_MODE_DEPTH_STENCIL
M.z=J9(OC,0xffu);
#endif
e2=unpackUnorm4x8(AC);
#ifdef ENABLE_ADVANCED_BLEND
T1=d2(CC);
#endif
g0(V5);
#ifdef ENABLE_CLIPPING
g0(k4);
#endif
#if defined(ENABLE_CLIP_RECT)&&!defined(RENDER_MODE_DEPTH_STENCIL)
g0(i1);
#endif
g0(e2);
#ifdef ENABLE_ADVANCED_BLEND
g0(T1);
#endif
H1(M);}
#endif
