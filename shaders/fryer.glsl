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
