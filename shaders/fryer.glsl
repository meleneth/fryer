// Original reusable procedural material and mask primitives.
const float PI=3.14159265359;
const float TAU=6.28318530718;
float hash21(vec2 p) {
    p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y);
}
float noise2(vec2 p) {
    vec2 i=floor(p), f=fract(p), u=f*f*(3.-2.*f);
    return mix(mix(hash21(i),hash21(i+vec2(1,0)),u.x),mix(hash21(i+vec2(0,1)),hash21(i+1.),u.x),u.y);
}
float fbm(vec2 p) {
    float n=0.,weight=.5;
    for(int i=0;i<4;i++){n+=weight*noise2(p);p=mat2(1.6,1.2,-1.2,1.6)*p+3.7;weight*=.5;}
    return n;
}
mat2 rot(float a){float c=cos(a),s=sin(a);return mat2(c,s,-s,c);}
float boxSdf(vec2 p,vec2 b,float r){vec2 q=abs(p)-b+r;return length(max(q,0.))+min(max(q.x,q.y),0.)-r;}
float mask(float d){return 1.-smoothstep(-.003,.003,d);}
float neon(float d,float width){return exp(-abs(d)/max(width,.001));}
float ringSdf(vec2 p,float r){return abs(length(p)-r);}
float arcMask(vec2 p,float r,float fill){
    float a=fract(atan(p.x,-p.y)/TAU+1.);
    return neon(length(p)-r,.013)*step(a,fill);
}
vec3 palette(float t){return .55+.45*cos(TAU*(t+vec3(0,.33,.67)));}
float grid(vec2 p,float scale){
    vec2 g=abs(fract(p*scale+.5)-.5)/max(fwidth(p*scale),vec2(.002));
    return 1.-min(min(g.x,g.y),1.);
}
float segment(vec2 p,vec2 a,vec2 b){vec2 pa=p-a,ba=b-a;return length(pa-ba*clamp(dot(pa,ba)/max(dot(ba,ba),.0001),0.,1.));}
float star(vec2 p,float n,float radius){
    float a=atan(p.y,p.x),r=length(p);
    return r-radius*(.69+.31*cos(a*n));
}
float hex(vec2 p,float r){p=abs(p);return max(dot(p,vec2(.866,.5)),p.y)-r;}
vec3 material(vec2 p,float d,vec3 col,float t,float shine){
    float inside=mask(d),edge=neon(d,.008),bevel=neon(d+.018,.018);
    float spec=pow(max(0.,sin(p.x*5.+p.y*7.-t*3.)),10.);
    return inside*col*(.18+.27*clamp(.5-p.y,0.,1.)+shine*spec*.5)+col*(edge*1.1+bevel*.2);
}
// Continuous radial wave with a localized envelope; usable for UV displacement.
vec2 shockOffset(vec2 p,float radius,float intensity){
    float r=length(p),d=r-radius;
    float pulse=sin(d*45.)*exp(-d*d*90.)*intensity;
    return p/max(r,.001)*pulse*.035;
}
float lightning(vec2 p,float t,float seed){
    float x=(fbm(vec2(p.y*12.+seed,t*3.))-.5)*.48;
    return neon(abs(p.x-x),.009)*(1.-smoothstep(.15,.8,abs(p.y)));
}
float scan(vec2 p,float t){return .7+.3*sin(p.y*150.+t*5.);}

// Seven-segment numeric display mask; counter values come from recipe bindings.
float digit(vec2 p,int n){
    p.y=-p.y; // seven-segment geometry uses top-down glyph rows
    const int bits[10]=int[10](63,6,91,79,102,109,125,7,127,111);
    int b=bits[clamp(n,0,9)];
    float d=5.;
    vec2 a=vec2(-.11,-.18),c=vec2(.11,-.18),e=vec2(.11,0),g=vec2(.11,.18),i=vec2(-.11,.18),k=vec2(-.11,0);
    if((b&1)!=0)d=min(d,segment(p,a,c));
    if((b&2)!=0)d=min(d,segment(p,c,e));
    if((b&4)!=0)d=min(d,segment(p,e,g));
    if((b&8)!=0)d=min(d,segment(p,i,g));
    if((b&16)!=0)d=min(d,segment(p,k,i));
    if((b&32)!=0)d=min(d,segment(p,a,k));
    if((b&64)!=0)d=min(d,segment(p,k,e));
    return neon(d,.012);
}
float numberMask(vec2 p,float value){
    int n=int(clamp(value,0.,9999.)+.5);
    int count=n>=1000?4:n>=100?3:n>=10?2:1;
    float result=0.;
    for(int i=0;i<count;i++){
        float x=(float(count-1)*.5-float(i))*.29;
        result=max(result,digit(p-vec2(x,0),n%10));n/=10;
    }
    return result;
}

// Reusable procedural motifs. Return emissive material contribution, independent of the gallery.

vec3 shimmerStar(vec2 p,float t,float phase,float value,vec3 col){
    float r=length(p),a=atan(p.y,p.x);
    float envelope=sin(PI*clamp(phase,0.,1.));
    vec3 c=vec3(0);
        vec2 q=rot(t*.7)*p;
        c+=material(q,star(q,6.,.32),col,t,.8);
        c+=palette(a/TAU+t*.12)*(neon(r-.46,.01)+neon(r-.59,.012)*step(.1,cos(a*16.)));
        c+=vec3(.5,1,.7)*exp(-abs(p.x)*12.)*exp(-abs(p.y)*2.)*envelope;

    return c;
}

vec3 comicImpact(vec2 p,float t,float phase,float value,vec3 col){
    float r=length(p),a=atan(p.y,p.x);
    float envelope=sin(PI*clamp(phase,0.,1.));
    vec3 c=vec3(0);
        vec2 q=rot(-.16)*p;
        float spikes=.54+.10*cos(a*14.)+.045*cos(a*7.);
        float d=r-spikes;
        c+=vec3(.14,.045,.012)*mask(d-.045);
        c+=col*mask(d)*(.7+.7*max(0.,cos(a*14.)))+vec3(1,.86,.43)*neon(d,.026)*2.;
        c+=vec3(1,.91,.68)*numberMask(q*1.18,value)*2.8;
        c+=col*neon(r-(.12+phase*1.3),.022)*envelope*2.;
        c+=vec3(1,.9,.6)*pow(max(0.,cos(a*11.)),22.)*smoothstep(.33,.7,r)*exp(-r*1.3)*envelope;

    return c;
}

vec3 prismFracture(vec2 p,float t,float phase,float value,vec3 col){
    float r=length(p),a=atan(p.y,p.x);
    float envelope=sin(PI*clamp(phase,0.,1.));
    vec3 c=vec3(0);
        vec2 q=p*9.;vec2 cell=floor(q);float nearD=100.;vec2 nearest=vec2(0);
        for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){
            vec2 id=cell+vec2(x,y);
            vec2 center=id+vec2(hash21(id),hash21(id+9.));
            float d=length(q-center);
            if(d<nearD){nearD=d;nearest=center/9.;}
        }
        vec2 direction=normalize(nearest+vec2(.0001));
        vec2 piece=p-direction*phase*phase*.32;
        float hull=hex(piece,.52);
        float seam=neon(nearD-.44,.042);
        c+=palette(hash21(floor(nearest*9.))+.18)*mask(hull)*max(0.,1.-phase)*(.25+seam*1.9);
        c+=col*neon(hull,.017)*(1.-phase)*2.;
        c+=vec3(.9,1,1)*neon(r-phase*1.4,.022)*envelope*2.;

    return c;
}

vec3 jackpotCrown(vec2 p,float t,float phase,float value,vec3 col){
    float r=length(p),a=atan(p.y,p.x);
    float envelope=sin(PI*clamp(phase,0.,1.));
    vec3 c=vec3(0);
        float crown=star(rot(.1)*p,5.,.52);
        c+=col*mask(crown)*.55+vec3(1,.89,.39)*neon(crown,.022)*2.;
        c+=vec3(1,.95,.62)*numberMask(p*1.15,value)*2.6;
        for(int i=0;i<8;i++){
            float k=float(i),theta=k*TAU/8.+t*.75;
            vec2 q=rot(theta)*p-vec2(.63+.14*sin(t*4.+k),0.);
            float coin=length(q*vec2(1.,1.5+.7*sin(t*8.+k)))-.085;
            c+=vec3(1,.65,.13)*(mask(coin)*.65+neon(coin,.014)*1.4);
        }

    return c;
}

vec3 elasticBadge(vec2 p,float t,float phase,float value,vec3 col){
    float r=length(p),a=atan(p.y,p.x);
    float envelope=sin(PI*clamp(phase,0.,1.));
    vec3 c=vec3(0);
        vec2 q=p;
        float d=boxSdf(q,vec2(.53,.30),.13);
        c+=col*.25*mask(boxSdf(q+vec2(0,-.08),vec2(.54,.32),.13));
        c+=col*mask(d)*(.28+.48*clamp(.4-q.y,0.,1.));
        c+=col*neon(d,.016)*1.7+vec3(.9,1,.86)*neon(d+.035,.018)*.55;
        float checkmark=min(segment(q,vec2(-.21,-.01),vec2(-.065,.14)),segment(q,vec2(-.065,.14),vec2(.23,-.15)));
        c+=vec3(.88,1,.76)*(1.-smoothstep(.035,.055,checkmark))*2.;
        c+=col*neon(length(q+vec2(0,.39))-.20,.016)*step(q.y,-.30);

    return c;
}

vec3 gravityBurst(vec2 p,float t,float phase,float value,vec3 col){
    float r=length(p),a=atan(p.y,p.x);
    float envelope=sin(PI*clamp(phase,0.,1.));
    vec3 c=vec3(0);
        float implode=phase<.4?mix(.7,.07,phase/.4):mix(.07,1.15,(phase-.4)/.6);
        float curl=sin(a*9.+log(max(r,.02))*7.-t*12.);
        c+=palette(a/TAU+t*.18)*neon(r-implode,.036)*(1.8+curl*.7)*envelope;
        c+=vec3(1,.7,1)*exp(-r*r*(24.+phase*100.))*envelope*3.;
        c+=col*pow(max(0.,curl),10.)*exp(-abs(r-implode)*4.)*envelope;

    return c;
}

// Parameterized health/progress meter in local [0,1] coordinates.
// The real amount is always visible immediately; trail shows only presentation.
vec4 fryerMeter(vec2 uv,float fill,float trail,float glow,float flash,float t,vec3 col,float divisions,float aspect){
    vec2 q=uv-.5;
    // Aspect-aware signed distance, including a transparent halo outside the frame.
    float a=max(aspect,1.);
    vec2 p=vec2(q.x*a,q.y);
    float d=boxSdf(p,vec2(a*.48,.35),.22);
    float inside=mask(d);
    float f=clamp(fill,0.,1.),lag=clamp(trail,0.,1.);
    float x=clamp((uv.x-.02)/.96,0.,1.);
    float live=step(x,f)*step(.001,f)*inside;
    float loss=step(f,x)*step(x,lag)*step(.001,lag-f)*inside;
    float gain=step(lag,x)*step(x,f)*step(.001,f-lag)*inside;
    float fluid=.72+.20*sin(x*20.-t*10.+sin(uv.y*8.));
    float seams=divisions>1.?1.-.68*smoothstep(.86,.97,fract(x*divisions)):1.;
    vec3 rgb=vec3(.025,.043,.065)*inside;
    rgb+=col*live*seams*(fluid+.65*glow+.34*exp(-abs(q.y+.20)*15.));
    rgb+=loss*vec3(1.,.24,.045)*(.60+flash*.8);
    rgb+=gain*vec3(.65,1.,.72)*(.35+glow*.42);
    rgb+=col*neon(d,.045)*(.38+glow*.42);
    float front=exp(-abs(x-f)*a*18.)*inside*step(.001,f);
    rgb+=vec3(1.,.88,.7)*front*(.22+flash*2.);
    rgb+=col*neon(d,.19)*glow*.18;
    // Short diagonal sparks and white-hot travel at the changing edge.
    float sparks=pow(max(0.,sin(x*96.+q.y*12.-t*22.)),14.);
    rgb+=vec3(1.,.52,.13)*sparks*exp(-abs(x-f)*a*5.)*exp(-abs(q.y)*4.)*flash;
    return vec4(rgb,clamp(inside+neon(d,.15)*(.24+glow*.18),0.,1.));
}

// Gameplay cues. Local coordinates are isotropic [-1,1]; positive Y is down.
// These are independent of the gallery and can be layered over existing meshes.
float fryerPickupGlyph(vec2 p,float type){
    if(type<.5) return min(boxSdf(p,vec2(.055,.19),.025),boxSdf(p,vec2(.19,.055),.025));
    if(type<1.5) {
        float d=min(segment(p,vec2(.08,-.19),vec2(-.09,.025)),segment(p,vec2(-.09,.025),vec2(.075,.025)));
        return min(d,segment(p,vec2(.075,.025),vec2(-.08,.19)))-.035;
    }
    return abs(hex(p,.16))-.024;
}
vec3 fryerPickupBeacon(vec2 p,float t,float scale,float glow,float type,vec3 col){
    p/=max(scale,.4);
    float r=length(p),a=atan(p.y,p.x);
    float sweep=.32+.68*pow(.5+.5*cos(a-t*3.),5.);
    float ring=neon(r-.47,.018)*(.55+sweep*1.8);
    float segmented=neon(r-.66,.014)*smoothstep(.0,.3,cos(a*8.-t*2.));
    vec3 c=col*(ring+segmented*(.4+glow*.5));
    for(int i=0;i<4;i++){
        float theta=t*1.8+float(i)*TAU/4.;
        vec2 q=rot(-theta)*(p-.72*vec2(cos(theta),sin(theta)));
        float diamond=abs(q.x)+abs(q.y)-.055;
        c+=mix(col,vec3(1),.6)*neon(diamond,.014)*(1.+glow*.4);
    }
    c+=col*neon(r-.53,.095)*.22;
    // Identifier floats above the hull rather than covering its art.
    float glyph=fryerPickupGlyph((p-vec2(0,-.78))*2.,type);
    c+=mix(col,vec3(1),.45)*mask(glyph)*1.7;
    return c;
}
vec3 fryerPickupCollect(vec2 p,float age,float scale,float glow,float flash,float type,vec3 col){
    float t=clamp(age,0.,1.),fade=1.-t,r=length(p);
    float wave=.12+.77*(1.-pow(fade,3.));
    vec3 c=col*neon(r-wave,.018)*fade*2.4;
    c+=mix(col,vec3(1),.6)*neon(r-max(.05,wave-.13),.035)*fade*fade;
    for(int i=0;i<12;i++){
        float k=float(i),angle=TAU*k/12.+.24*sin(k*31.);
        vec2 q=rot(-angle)*p;
        float distance=.13+(.43+.27*hash21(vec2(k,type)))*(1.-fade*fade);
        float streak=segment(q,vec2(distance,0),vec2(distance-.12*fade,0));
        c+=mix(col,vec3(1),.45)*neon(streak,.012)*fade*1.9;
    }
    vec2 q=(p-vec2(0,-.42*t))/max(scale,.35);
    c+=mix(col,vec3(1),.65)*mask(fryerPickupGlyph(q*1.3,type))*fade*(1.4+glow*.5);
    c+=col*exp(-r*r*35.)*flash*1.8;
    return c;
}
vec3 fryerIncomingWarning(vec2 p,float time,float urgency,float scale,float glow,vec3 col){
    float u=clamp(urgency,0.,1.);
    p/=max(scale,.5);
    float r=length(p),a=fract(atan(p.y,p.x)/TAU+1.);
    float pulse=.65+.35*cos(time*(6.+u*5.));
    float ring=neon(r-.79,.025)*smoothstep(.05,.25,cos(a*TAU*12.));
    float remaining=step(a,1.-u);
    vec3 c=col*ring*(.24+remaining*1.5);
    // Two inward-pointing chevrons, moving inward with escalating cadence.
    for(int i=0;i<2;i++){
        float x=-.35+float(i)*.43+.065*sin(time*(5.+u*4.)-float(i));
        float d=min(segment(p,vec2(x-.14,-.30),vec2(x+.14,0)),
                    segment(p,vec2(x-.14,.30),vec2(x+.14,0)));
        c+=mix(col,vec3(1),.25)*neon(d,.05)*(1.+glow*.35)*pulse;
    }
    c+=col*neon(r-.68,.075)*(.10+.35*u);
    return c;
}
