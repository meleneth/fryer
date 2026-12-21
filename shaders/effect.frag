#version 450
layout(location=0) in vec2 local;
layout(location=1) in vec4 tint;
layout(location=2) flat in vec4 style;
layout(location=0) out vec4 outColor;
void main(){
    vec2 p=local;
    float shape=style.x,light=0.,core=0.;
    if(shape<.5){
        float d=abs(length(p)-style.z);
        light=exp(-d*38.)*.6+exp(-d*130.)*2.;
        // Fragmented echo just inside the main wavefront.
        light+=exp(-abs(length(p)-style.z+.035)*110.)*.7*step(0.,cos(atan(p.y,p.x)*32.));
        core=exp(-d*200.)*.7;
    }else if(shape<1.5){
        float d=abs(p.x)*.6+abs(p.y);
        light=exp(-d*5.)+2.*(1.-smoothstep(.20,.46,d));
        core=1.-smoothstep(.04,.23,d);
    }else if(shape<2.5){
        float d=max(abs(p.y)-(.70-.55*(p.x+.5)),abs(p.x)-.8);
        light=(1.-smoothstep(-.05,.07,d))*(.5+.65*max(0.,p.x));
        core=exp(-abs(d)*30.)*1.1;
    }else if(shape<3.5){
        float d=max(abs(p.x)-.78,abs(p.y)-.48);
        light=(1.-smoothstep(-.05,.06,d))*(.9+.55*sin(p.x*3.));
        core=exp(-abs(d)*22.)*.45;
    }else{
        float d=abs(p.y)*4.+max(0.,abs(p.x)-.75)*10.;
        light=exp(-d*2.)*max(0.,1.-abs(p.x))*2.;
        core=exp(-abs(p.y)*18.)*max(0.,1.-abs(p.x))*1.6;
    }
    outColor=vec4((tint.rgb*light+vec3(core*.7))*tint.a,0.);
}
