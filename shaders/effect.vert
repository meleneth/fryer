#version 450
layout(location=0) out vec2 local;
layout(location=1) out vec4 tint;
layout(location=2) flat out vec4 style;
struct Quad { vec4 geometry; vec4 color; vec4 style; };
layout(set=1,binding=0,std140) uniform EffectBatch {
    vec4 viewport;
    Quad instances[64];
} u;
void main(){
    const vec2 corners[6]=vec2[6](vec2(-1,-1),vec2(1,-1),vec2(1,1),vec2(-1,-1),vec2(1,1),vec2(-1,1));
    Quad q=u.instances[gl_InstanceIndex];
    local=corners[gl_VertexIndex];
    tint=q.color;style=q.style;
    float a=q.geometry.w,c=cos(a),s=sin(a);
    vec2 position=q.geometry.xy+mat2(c,s,-s,c)*(local*vec2(q.style.y,1.)*q.geometry.z);
    gl_Position=vec4(position*2./u.viewport.y/vec2(u.viewport.x,1.),0,1);
}
