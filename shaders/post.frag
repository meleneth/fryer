#version 450
#extension GL_GOOGLE_include_directive : require
#include "fryer.glsl"
layout(location=0) in vec2 uv;
layout(location=0) out vec4 outColor;
layout(set=2,binding=0) uniform sampler2D sceneTexture;
layout(set=3,binding=0,std140) uniform FryerUniforms {
    vec4 viewport,pose,appearance,post,tint,control,motion,region;
} u;
vec3 sampleRegion(vec2 q) {
    vec2 edge=.5/u.viewport.xy;
    return texture(sceneTexture,u.region.xy+clamp(q,edge,1.-edge)*u.region.zw).rgb;
}
vec3 bright(vec2 q){return max(sampleRegion(q)-vec3(.48),0.);}
void main(){
    if(u.control.w>.5){vec3 c=sampleRegion(uv);outColor=vec4(1.-exp(-c*1.25),1);return;}
    vec2 pixel=vec2(u.viewport.y/u.viewport.x,1.)/720.;
    vec2 p=(uv-.5)*2.;p.x*=u.viewport.x/u.viewport.y;
    int mode=int(u.control.x+.5);
    float wave=mode==17?u.appearance.y*.95:u.viewport.w*1.25;
    vec2 offset=shockOffset(p,wave,u.post.x)*vec2(u.viewport.y/u.viewport.x,1.);
    if(mode==16)offset+=vec2(fbm(p*8.+u.viewport.z),fbm(p.yx*8.-u.viewport.z)-.5)*u.post.x*.022;
    if(mode==19) {
        vec2 swirl=rot(u.post.x*1.3*exp(-dot(p,p)*4.))*p-p;
        offset+=swirl*vec2(u.viewport.y/u.viewport.x,1.)*.5;
    }
    vec2 q=uv+offset;
    if(u.post.z>0.001)q=mix(q,(floor(q*vec2(160,90))+.5)/vec2(160,90),u.post.z*.5);
    vec2 chroma=p/max(length(p),.001)*u.post.y*pixel*12.;
    vec3 c=vec3(sampleRegion(q+chroma).r,sampleRegion(q).g,sampleRegion(q-chroma).b);
    vec3 bloom=vec3(0);
    for(int i=0;i<8;i++){
        float a=float(i)*TAU/8.;vec2 dir=vec2(cos(a),sin(a))*pixel;
        bloom+=bright(q+dir*7.)*.6+bright(q+dir*19.)*.4;
    }
    c+=bloom*.125*(.65+u.appearance.z*.55)*u.control.y;
    c*=1.-.33*smoothstep(.30,1.4,length(p));
    outColor=vec4(1.-exp(-max(c,vec3(0))*1.4),1);
}
