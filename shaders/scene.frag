#version 450
#extension GL_GOOGLE_include_directive : require
#include "fryer.glsl"
layout(location=0) in vec2 uv;
layout(location=0) out vec4 outColor;
layout(set=3,binding=0,std140) uniform FryerUniforms {
    vec4 viewport,pose,appearance,post,tint,control,motion,region;
} u;
vec3 scheme(int m){
    if(m==0||m==5||m==7||m==11||m==13)return vec3(1,.18,.29);
    if(m==1||m==2||m==8||m==14||m==16)return vec3(.13,1,.68);
    if(m==4||m==6||m==12)return vec3(.12,.63,1);
    if(m==3||m==10||m==18)return vec3(1,.65,.17);
    return vec3(.69,.28,1);
}
vec3 scene(vec2 p,int m,float t,float phase,float fill,float glow,float dissolve,float trail,float value,vec3 col) {
    float r=length(p),a=atan(p.y,p.x);
    float envelope=sin(PI*clamp(phase,0.,1.));
    vec3 c=vec3(.006,.011,.024)+col*.025*grid(p,9.)+col*.025*exp(-r*2.);
    if(m==0){ // critical: fracturing crosshair, radial shock, lens flash
        float crack=neon(sin(a*7.+floor(r*16.)*.6)*r,.018)*(1.-smoothstep(.25,.95,r));
        float impact=neon(r-(.08+phase*.85),.018);
        c+=col*(crack*(.3+envelope)+impact*2.)+vec3(1,.85,.5)*exp(-r*r*45.)*envelope*2.;
        c+=material(rot(t*.6)*p,hex(p,.17),col,t,1.);
    }else if(m==1){ // level up: layered luminous sigil and vertical energy
        c+=shimmerStar(p,t,phase,value,col);
    }else if(m==2){ // pickup: faceted gem, animated iridescent caustics
        vec2 q=rot(t*2.)*p;float d=abs(q.x)*1.3+abs(q.y)-.32;
        c+=material(q,d,palette(q.y+t*.4),t,1.5);
        c+=col*mask(d)*(.8*abs(sin(atan(q.y,q.x)*3.+t*2.)));
        c+=palette(a/TAU+t)*neon(r-.48,.014)*envelope;
    }else if(m==3){ // combo: electric layered score plate
        float d=boxSdf(p,vec2(.55,.19),.06);
        c+=material(p,d,col,t,1.4);
        c+=vec3(1,.87,.53)*numberMask(p*1.5,value)*2.;
        c+=vec3(1,.86,.4)*lightning(rot(PI*.5)*p,t,4.)*envelope;
    }else if(m==4){ // turbo: perspective hyperdrive tunnel and exhaust
        float depth=1./max(r,.045);
        float streak=pow(max(0.,sin(a*22.+floor(depth)*.8)),14.)*fract(depth*.8-t*4.);
        c+=col*streak*(.25+envelope*2.)/(1.+r);
        c+=vec3(.7,.94,1.)*neon(r-(.18+phase*.5),.025)*envelope;
        c+=material(p,abs(p.y)*1.2+abs(p.x+.1)*.55-.20,col,t,1.);
    }else if(m==5){ // red button: physically inspired cap and illuminated rim
        float d=boxSdf(p,vec2(.46,.22),.12);
        c+=material(p+vec2(0,.04),boxSdf(p+vec2(0,.04),vec2(.5,.23),.12),col*.3,t,.3);
        c+=material(p,d,col,t,1.6)+col*neon(d-.035,.018)*(.5+glow);
        c+=vec3(1,.4,.2)*exp(-abs(p.y+.13)*110.)*mask(d);
    }else if(m==6){ // shield: curved hex cell lattice and ripple
        float sphere=mask(r-.58);
        vec2 q=p/max(.25,sqrt(max(0.,1.-r*r*1.9)));
        vec2 cell=fract(q*9.)-.5;
        c+=col*sphere*(.08+neon(hex(cell,.42),.025)*.30)*fill;
        c+=col*neon(r-.56,.015)*(1.+glow)+vec3(.7,.9,1.)*neon(r-phase*.85,.02)*envelope;
    }else if(m==7||m==8){ // health / XP: actual masked animated fill, segmented chassis
        float d=boxSdf(p,vec2(.73,.105),.04);
        c+=material(p,d,col,t,.4);
        float f=step((p.x+.70)/1.4,fill)*mask(boxSdf(p,vec2(.70,.075),.025));
        float fluid=.65+.35*sin(p.x*20.+sin(p.y*35.)*2.-t*8.);
        c+=col*f*(fluid+glow*.28)+col*neon(p.x-(-.7+1.4*fill),.012)*mask(d);
        c*=1.-.25*step(.84,fract((p.x+.7)*9.))*mask(d);
        c+=col*neon(d-.03,.012)*.35;
    }else if(m==9){ // cooldown: arc sweep, mechanical radial segments
        c+=material(p,hex(p,.25),col,t,.6);
        c+=col*(arcMask(p,.39,fill)*1.5+neon(r-.46,.007)*step(.3,cos(a*24.)));
        c+=vec3(1)*neon(r-.39,.018)*step(abs(fract(a/TAU+1.)-fill),.012);
    }else if(m==10){ // rare loot: holographic material, pillar, animated gilded highlight
        float d=boxSdf(p,vec2(.28,.38),.045);
        c+=col*exp(-p.x*p.x*24.)*exp(-abs(p.y)*1.2)*(.3+glow*.25);
        c+=material(p,d,col,t,1.5);
        c+=palette(p.x+p.y+t*.2)*mask(d)*scan(p,t)*.5;
        c+=col*neon(star(p,5.,.18),.01)*1.6;
    }else if(m==11){ // floating combat number, vector strokes
        float n=numberMask(p,value);
        c+=col*n*1.8+vec3(1,.9,.7)*pow(n,3.);
    }else if(m==12){ // velocity trail / ghost silhouettes and plasma
        for(int i=0;i<9;i++){float k=float(i);vec2 q=p+vec2(k*.14*trail,0);float d=abs(q.y)*1.4+abs(q.x)*.7-.14;c+=col*neon(d,.025)*exp(-k*.28)*max(.1,trail);}
        c+=vec3(.8,1,1)*exp(-abs(p.y+sin(p.x*18.-t*12.)*.045)*50.)*smoothstep(-.9,.2,p.x)*envelope;
    }else if(m==13){ // ground telegraph: hazard chevrons, sector fill, expanding blast
        float sector=step(fract(a/TAU+1.),fill);
        c+=col*mask(r-.55)*(.03+.24*sector)*(1.+.45*sin(r*75.-t*8.));
        c+=col*(neon(r-.55,.01)+arcMask(p,.6,fill));
        c+=vec3(1,.74,.3)*neon(r-phase,.016)*envelope;
    }else if(m==14){ // notification: glass toast, status light and animated scan
        float d=boxSdf(p,vec2(.60,.17),.05);
        c+=material(p,d,col,t,1.)*fill;
        c+=col*mask(length(p+vec2(.44,0))-.065)*1.3;
        c+=vec3(.65,.88,1)*mask(boxSdf(p-vec2(.1,-.045),vec2(.29,.015),.008));
        c+=col*mask(boxSdf(p-vec2(.01,.045),vec2(.20,.014),.008))*.7;
    }else if(m==15){ // screen wipe: a diagonal animated material mask
        vec3 before=vec3(.02,.1,.19)+vec3(.10,.45,.9)*grid(rot(.4)*p,8.)*.4;
        vec3 after=vec3(.13,.035,.18)+vec3(.8,.25,.9)*grid(rot(-.5)*p,12.)*.5;
        float d=p.x+p.y*.6-mix(-1.7,1.7,fill);
        c=mix(after,before,smoothstep(-.045,.045,d))+col*neon(d,.024)*2.;
    }else if(m==16){ // plasma aura: domain-warped FBM and electrical filaments
        float n=fbm(p*5.+vec2(t*.8,-t*.3));
        float w=fbm(p*7.+vec2(n*4.,-t));
        float d=r-.34-.09*sin(a*5.+t*3.+w*5.);
        c+=col*neon(d,.065)*(.25+w*2.)+palette(w+t*.2)*exp(-r*3.)*w*1.2;
        c+=vec3(.8,1,1)*lightning(rot(t*.5)*p,t,7.)*envelope;
    }else if(m==17){ // chromatic shockwave: reference grid + radial wavefront
        c+=vec3(.15,.35,.7)*grid(p,14.)*.9;
        c+=material(p,boxSdf(p,vec2(.27),.055),col,t,.9);
        c+=palette(r*3.-phase*4.)*neon(r-fill*.95,.028)*2.;
    }else if(m==18){ // tiled dissolve: threshold + emissive edge
        float d=boxSdf(p,vec2(.47,.43),.07);
        float n=hash21(floor(p*42.));
        float keep=step(dissolve,n)*mask(d);
        c+=material(p,d,col,t,1.)*keep;
        c+=vec3(1,.5,.12)*exp(-abs(n-dissolve)*42.)*mask(d)*2.;
        c+=col*neon(d,.008)*(1.-dissolve);
    }else if(m==19){ // portal: logarithmic spirals, turbulent membrane, rotating runic ring
        float n=fbm(rot(t*.32)*p*6.);
        float spiral=pow(.5+.5*sin(7.*a+log(max(r,.015))*9.-t*5.+n*4.),3.);
        c+=palette(n+a/TAU+t*.12)*spiral*mask(r-.57)*(.3+glow*.35);
        c+=col*(neon(r-.57,.017)*2.+neon(r-.67,.008)*step(.15,cos(a*20.+t)));
        c+=vec3(.7,.5,1.)*exp(-r*6.)*envelope;
    }
    else if(m==20){ // comic slam: compress, rebound, explosive graphic silhouette
        c+=comicImpact(p,t,phase,value,col);
    }else if(m==21){ // prism fracture: animated Voronoi pieces fly away from contact
        c+=prismFracture(p,t,phase,value,col);
    }else if(m==22){ // jackpot: expanding crown, gold coins and bouncing number
        c+=jackpotCrown(p,t,phase,value,col);
    }else if(m==23){ // elastic badge: thick layered body, tether and actual rebound
        c+=elasticBadge(p,t,phase,value,col);
    }else if(m==24){ // gravity burst: collapse inward then detonate into orbit fragments
        c+=gravityBurst(p,t,phase,value,col);
    }
    return c;
}
void main(){
    vec2 p=(uv-.5)*2.;p.x*=u.viewport.x/u.viewport.y;
    int mode=int(u.control.x+.5);
    float t=u.viewport.z,phase=u.viewport.w,fill=u.appearance.y,glow=u.appearance.z,dissolve=u.post.z,trail=u.post.w,value=u.motion.w;
    if(u.control.z>.5||u.control.y==0.)phase=0.;
    vec3 col=u.tint.rgb;
    p-=vec2(u.motion.x,u.motion.y-u.motion.z)*2./720.;
    p=rot(-u.pose.w)*p/max(vec2(.12),u.pose.x*u.pose.yz);
    vec3 c=scene(p,mode,t,phase,fill,glow,dissolve,trail,value,col);
    c=mix(vec3(.006,.011,.024),c,u.appearance.x)+u.appearance.w*col*.20;
    outColor=vec4(c,1);
}
