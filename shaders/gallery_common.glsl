// Gallery adapter. The page material libraries require only fryer.glsl.
layout(location=0) in vec2 uv;
layout(location=0) out vec4 outColor;
layout(set=3,binding=0,std140) uniform FryerUniforms {
    vec4 viewport,pose,appearance,post,tint,control,motion,region;
} u;
struct SceneInput {
    vec2 p;
    float time,phase,fill,glow,dissolve,trail,value;
    vec3 tint;
};
SceneInput inputState(){
    vec2 p=(uv-.5)*2.;p.x*=u.viewport.x/u.viewport.y;
    p-=vec2(u.motion.x,u.motion.y-u.motion.z)*2./720.;
    p=rot(-u.pose.w)*p/max(vec2(.12),u.pose.x*u.pose.yz);
    float phase=(u.control.z>.5||u.control.y==0.)?0.:u.viewport.w;
    return SceneInput(p,u.viewport.z,phase,u.appearance.y,u.appearance.z,u.post.z,u.post.w,u.motion.w,u.tint.rgb);
}
vec3 stage(vec2 p,vec3 c){
    return vec3(.006,.009,.019)+c*.023*grid(p,8.)+c*.025*exp(-dot(p,p)*1.1);
}
vec4 outputState(vec3 c,SceneInput s){
    return vec4(mix(vec3(.006,.009,.019),max(c,vec3(0)),u.appearance.x)+u.appearance.w*s.tint*.09,1);
}
