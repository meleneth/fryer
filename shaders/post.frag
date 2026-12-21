#version 450
#extension GL_GOOGLE_include_directive : require
#include "fryer.glsl"
layout(location=0) in vec2 uv;
layout(location=0) out vec4 outColor;
layout(set=2,binding=0) uniform sampler2D sceneTexture;
layout(set=3,binding=0,std140) uniform FryerUniforms {
    vec4 viewport,pose,appearance,post,tint,control,motion,region;
    uvec4 label[2];
    vec4 labelStyle;
} u;
vec3 sampleRegion(vec2 q) {
    vec2 edge=.5/u.viewport.xy;
    return texture(sceneTexture,u.region.xy+clamp(q,edge,1.-edge)*u.region.zw).rgb;
}
vec3 bright(vec2 q){return max(sampleRegion(q)-vec3(.48),0.);}
uint glyphBits(uint ch){
    const uint letters[26]=uint[26](23535u,27566u,31015u,27502u,31143u,18855u,31591u,23533u,29847u,31305u,23469u,31012u,23549u,24573u,31599u,18927u,16239u,23471u,29607u,9367u,31597u,11117u,24429u,23213u,9389u,30863u);
    if(ch>=97u && ch<=122u)ch-=32u;
    if(ch>=65u && ch<=90u)return letters[ch-65u];
    if(ch==95u)return 7u<<12u;
    return 0u;
}
vec3 named(vec3 c){
    float count=u.labelStyle.x;
    if(count<1.)return c;
    // SDL GPU clip-space Y points up; glyph rows are top-to-bottom.
    vec2 p=vec2(uv.x,1.-uv.y)*u.viewport.xy;
    float cell=max(1.,floor(min(u.viewport.y*.035,(u.viewport.x-12.)/(count*4.))));
    cell=min(cell,5.);
    vec2 origin=vec2(6.,u.labelStyle.z>.5?u.viewport.y-5.*cell-8.:8.);
    vec2 q=(p-origin)/cell;
    if(q.x>=-1. && q.x<count*4.+1. && q.y>=-1. && q.y<6.)
        c=mix(c,vec3(.013,.023,.037),.88);
    if(q.x>=0. && q.x<count*4. && q.y>=0. && q.y<5.){
        uint index=uint(q.x/4.);
        uint word=u.label[index/16u][(index%16u)/4u];
        uint ch=(word>>(8u*(index%4u)))&255u;
        uint col=uint(mod(q.x,4.)),row=uint(q.y);
        if(col<3u && (glyphBits(ch)&(1u<<(row*3u+2u-col)))!=0u)
            c=mix(vec3(.56,.73,.84),vec3(.96,1.,1.),u.labelStyle.y);
    }
    return c;
}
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
    // Page-two glitch and page-four lens are genuinely sampled scene warps.
    if(mode==42){
        float row=floor(uv.y*52.);
        float tear=step(.67,hash21(vec2(row,floor(u.viewport.z*18.))));
        offset.x+=tear*(hash21(vec2(row,13.))-.5)*u.post.x*.16;
    }
    if(mode==87){
        float radius=max(length(p),.075);
        vec2 lens=p*min(.42,.055/(radius*radius))*u.post.x;
        offset+=lens*vec2(u.viewport.y/u.viewport.x,1.)*.5;
    }
    if(mode==86){
        vec2 swirl=rot(u.post.x*2.*exp(-dot(p,p)*5.))*p-p;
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
    outColor=vec4(named(1.-exp(-max(c,vec3(0))*1.4)),1);
}
