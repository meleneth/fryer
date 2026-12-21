// Reusable procedural materials, in local coordinates. No scene uniforms required.
vec2 cells(vec2 p){
    vec2 tile=floor(p); float nearD=100.,farD=100.;
    for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){
        vec2 id=tile+vec2(x,y),q=id+vec2(hash21(id),hash21(id+23.));
        float d=length(p-q);
        if(d<nearD){farD=nearD;nearD=d;}else if(d<farD)farD=d;
    }
    return vec2(nearD,farD-nearD);
}
float sphereMask(vec2 p,float rad){return mask(length(p)-rad);}
vec3 sphereNormal(vec2 p,float rad){
    vec2 q=p/rad;return normalize(vec3(q,sqrt(max(.001,1.-dot(q,q)))));
}
float gloss(vec3 n,vec3 light,float hardness){
    return pow(max(0.,dot(n,normalize(light))),hardness);
}
vec3 lavaMaterial(vec2 p,float t,vec3 tint){
    vec2 q=p*4.+vec2(t*.24,-t*.12);float v=fbm(q+fbm(q*1.4)*3.);
    float fissure=neon(v-.47,.032);
    return vec3(.035,.024,.027)+vec3(.20,.075,.02)*v+fissure*tint*(.9+1.5*fbm(q*3.));
}
vec3 waterMaterial(vec2 p,float t,vec3 tint){
    vec2 q=p*5.;float c=0.;
    for(int i=0;i<3;i++){
        q=rot(1.3)*q+vec2(t*.5,-t*.34);
        c+=pow(max(0.,sin(q.x+sin(q.y*1.7))*sin(q.y+cos(q.x*1.4))),15.);
    }
    return tint*(.11+.37*fbm(p*4.+t*.1))+vec3(.6,1,1)*c*.65;
}
vec3 materialShowcase(int id,vec2 p,float t,float phase,float fill,vec3 col){
    float r=length(p),a=atan(p.y,p.x),n=fbm(p*5.+vec2(t*.25,-t*.2));
    vec3 outc=vec3(.006,.010,.020);
    float boundary=boxSdf(p,vec2(.72,.70),.095), inside=mask(boundary);
    if(id==0){ // lava fissures under cooling rock
        return outc+lavaMaterial(p,t,vec3(1,.23,.02))*inside+col*neon(boundary,.025)*.45;
    }else if(id==1){ // growing dendritic ice branches
        float frost=abs(sin(a*6.+n*.45))*r;
        float branch=abs(fract(r*12.)-.5);
        float snow=neon(frost,.012)*(1.+neon(branch,.06));
        return outc+(col*.16+vec3(.72,.94,1)*snow*1.1)*mask(r-.72)*step(r,fill*.8)+col*neon(r-fill*.8,.015);
    }else if(id==2){ // layered aurora curtains
        for(int i=0;i<5;i++){
            float k=float(i),y=.15*sin(p.x*3.+k*.9+t*.7)+.12*k-.35;
            float d=abs(p.y-y);outc+=palette(.35+k*.10+p.x*.16+t*.05)*exp(-d*14.)*(.35+.5*n)*exp(-p.x*p.x*1.7);
        }
        return outc;
    }else if(id==3){ // thin-film spherical interference
        vec3 norm=sphereNormal(p,.64);float thickness=.8+2.4*n+norm.z*.7;
        float fresnel=pow(1.-norm.z,2.);return outc+sphereMask(p,.64)*(palette(thickness+t*.14)*(.16+fresnel*1.2)+vec3(1)*gloss(norm,vec3(-.35,-.5,.8),48.))+col*neon(r-.64,.017);
    }else if(id==4){ // anisotropic brushed metal
        float grain=hash21(vec2(floor(p.x*8.),floor(p.y*420.)));
        float sweep=(p.x+p.y*.42-sin(t*1.5)*.6)*3.;float band=exp(-sweep*sweep);
        return outc+inside*(col*(.18+grain*.16+band*.8)+vec3(1,.92,.55)*band*.55)+col*neon(boundary,.012)*.7;
    }else if(id==5){ // liquid metal metaballs
        float d=10.;
        for(int i=0;i<5;i++){float k=float(i);vec2 q=p-.30*vec2(cos(t+k*1.7),sin(t*.79+k*2.1));float b=length(q)-.28;float h=clamp(.5+.5*(b-d)/.19,0.,1.);d=mix(b,d,h)-.19*h*(1.-h);}
        float surface=mask(d);return outc+surface*(col*(.24+.60*n)+vec3(1)*pow(.5+.5*sin(p.x*18.+n*14.),10.))+col*neon(d,.017);
    }else if(id==6){ // moving printed circuit signals
        vec2 q=p*8.;vec2 cell=floor(q);float h=hash21(cell);
        vec2 f=fract(q)-.5;float line=abs(h>.5?f.x:f.y);
        float trace=neon(line,.045),node=mask(length(f)-.095);
        return outc+(col*(trace*.22+node*.6)+vec3(.75,1,1)*trace*pow(max(0.,sin(h*18.+t*7.)),13.))*inside;
    }else if(id==7){ // stained glass Voronoi cells
        vec2 q=p*6.;vec2 v=cells(q);float seam=smoothstep(.035,.1,v.y);
        return outc+inside*palette(floor(q.x)*.12+floor(q.y)*.18+n*.28)*seam*(.38+.7*n)+col*neon(boundary,.016);
    }else if(id==8){ // weave reflectance changes with yarn orientation
        vec2 q=rot(.43)*p*30.;vec2 f=fract(q)-.5;float alternate=mod(floor(q.x)+floor(q.y),2.);
        float yarn=exp(-abs(mix(f.x,f.y,alternate))*8.);
        return outc+inside*(vec3(.027,.04,.068)+col*yarn*(.10+.15*sin(p.x*7.+p.y*4.-t*4.)))+col*neon(boundary,.012)*.3;
    }else if(id==9){ // diffraction grating in crossed fibers
        vec2 q=rot(.45)*p;float lattice=sin(q.x*120.+t*4.)*sin(q.y*135.);
        return outc+inside*palette(q.x*.6+q.y*.35+t*.25)*(.18+.65*pow(abs(lattice),5.))+col*neon(p.y-(fill*1.4-.7),.023)*inside;
    }else if(id==10){ // electric arcs in nested Faraday hoops
        for(int i=0;i<6;i++){float k=float(i);vec2 q=rot(k*PI/3.+t*.3)*p;outc+=col*lightning(q,t,k*4.)*.7;}
        return outc+col*(neon(r-.62,.014)+neon(r-.73,.009)*step(0.,cos(a*18.)))*1.2;
    }else if(id==11){ // buoyant turbulent flame plume
        vec2 q=vec2(p.x*2.4,p.y*1.6);float flame=fbm(q*5.+vec2(0,t*2.5));
        float body=1.-smoothstep(.12,.6,abs(p.x)*(1.2+p.y*.5)+max(0.,p.y+.38)*.3+flame*.22);
        float fade=smoothstep(-.72,-.45,p.y)*(1.-smoothstep(.35,.7,p.y));
        return outc+mix(vec3(.93,.045,.004),vec3(1,.87,.29),pow(flame,2.))*body*fade*2.;
    }else if(id==12){ // expanding toxic pool ripples and bubbles
        vec2 v=cells(p*8.+t*.13);float puddle=mask(r-.62-.09*sin(a*7.));
        return outc+puddle*(col*(.2+.4*n)+vec3(.8,1,.4)*neon(v.x-.22-.09*sin(t*3.),.035)*.8)+col*neon(r-.62,.017)*.5;
    }else if(id==13){ // spores with independently breathing cellular light
        vec2 q=p*10.;vec2 idc=floor(q);float seed=hash21(idc);vec2 f=fract(q)-vec2(.2+.6*seed,.2+.6*hash21(idc+1.));
        float spore=exp(-dot(f,f)*70.);return outc+col*(.08*n+spore*(.45+.55*sin(t*3.+seed*25.))*2.)*mask(r-.77);
    }else if(id==14){ // nebula: layered fractal dust and pinhole stars
        float dust=fbm(p*3.+fbm(rot(t*.17)*p*6.)*3.);
        float stars=step(.996,hash21(floor(p*120.)));
        return outc+palette(dust*.6+t*.05)*pow(dust,3.)*1.4*exp(-r*.7)+vec3(stars*.9);
    }else if(id==15){return outc+waterMaterial(p,t,col)*inside;
    }else if(id==16){ // oil rainbow flowing over a dark substrate
        float thick=fbm(p*3.+vec2(n*4.,t*.3));float layer=sin(thick*28.+t);
        return outc+inside*palette(thick*2.+t*.09)*(.14+.6*pow(abs(layer),3.))+col*neon(boundary,.013)*.3;
    }else if(id==17){ // horizontally displaced scan fragments
        float row=floor(p.y*29.);float err=step(.61,hash21(vec2(row,floor(t*17.))));
        vec2 q=p+vec2(err*(hash21(vec2(row,7.))-.5)*.35,0.);
        float cellsV=step(.42,hash21(floor(q*vec2(22,39))));
        return outc+inside*(palette(q.x*.9+row*.13)*cellsV*.65+col*err*.14)*scan(q,t);
    }else if(id==18){ // octagonal crystal geode with radial facets
        float rays=pow(abs(cos(a*9.+n*.8)),7.);float rim=neon(r-(.46+.12*cos(a*7.)),.055);
        return outc+mask(r-.68)*(palette(a/TAU+.8*n)*rays*.6+col*rim*1.8)+col*neon(r-.68,.012);
    }else if(id==19){ // basalt plates split around an opening volcanic seam
        float fault=abs(p.x-.17*sin(p.y*6.+n*2.));float plates=cells(p*4.).y;
        return outc+inside*(vec3(.07,.035,.027)*smoothstep(.03,.1,plates)+vec3(1,.19,.02)*neon(fault-.06*fill,.036)*(1.+n));
    }else if(id==20){ // photosphere with turbulent flares and granular convection
        float surface=sphereMask(p,.52);float corona=neon(r-.54,.075)*(.4+1.6*n);
        return outc+surface*mix(vec3(.65,.09,.001),vec3(1,.84,.27),n)*1.8+vec3(1,.32,.03)*corona+vec3(1,.64,.12)*neon(r-.63-.06*sin(a*7.+t),.023)*n;
    }else if(id==21){ // wet ink capillary marbling
        float vein=sin((p.x+n*.65+fbm(p*2.-t*.15)*.5)*31.);
        return outc+inside*(mix(vec3(.025,.035,.075),col,pow(abs(vein),7.))*.85+vec3(.6,.74,.9)*neon(vein,.055)*.32);
    }else if(id==22){ // scanning holographic phantom silhouette
        vec2 q=p+vec2(sin(p.y*38.+t*6.)*.018,0);float shape=hex(q,.48);
        return outc+col*mask(shape)*scan(p,t)*(.18+.35*n)+col*neon(shape,.015)*1.2+vec3(.75,1,.9)*neon(p.y-(fill*1.3-.65),.022)*mask(shape);
    }else if(id==23){ // moving laser beams in a rotating lattice
        for(int i=0;i<5;i++){float k=float(i);vec2 q=rot(k*PI/5.+t*.32)*p;outc+=palette(k*.2+t*.1)*neon(abs(fract(q.x*3.+t*.35)-.5),.025)*exp(-r*r*1.6);}
        return outc;
    }else{ // faceted diamond with grazing highlights
        vec2 q=rot(t*.3)*p;float d=abs(q.x)+abs(q.y)-.66;float facet=abs(cos(atan(q.y,q.x)*4.));
        return outc+mask(d)*palette(facet*.36+n*.15+t*.14)*(.28+.62*facet)+vec3(.8,1,1)*neon(d,.016)+col*neon(abs(q.x)-abs(q.y),.018)*mask(d);
    }
}
