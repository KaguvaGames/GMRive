#ifdef FRAGMENT
layout(input_attachment_index=0,
#ifdef INPUT_ATTACHMENT_BINDING
binding=INPUT_ATTACHMENT_BINDING,
#else
binding=0,
#endif
set=N3) uniform lowp subpassInput nk;layout(location=0) out i Ec;void main(){Ec=subpassLoad(nk);}
#endif
