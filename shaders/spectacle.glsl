// Combat and transition building blocks; normalized scene coordinates.
float angularWindow(float a,float center,float width){
    return 1.-smoothstep(width*.82,width,abs(atan(sin(a-center),cos(a-center))));
}
vec3 arena(vec2 p,vec3 col){return vec3(.008,.011,.025)+col*.04*grid(p,11.)+col*.025*exp(-dot(p,p));}
vec3 spectacleShowcase(int id,vec2 p,float t,float phase,float fill,float glow,float dissolve,float trail,vec3 col){
    float r=length(p),a=atan(p.y,p.x);float e=sin(PI*clamp(phase,0.,1.));
    vec3 c=arena(p,col);
    if(id==0){ // sweeping blade crescent; finite angular sweep
        vec2 q=rot(-1.3+fill*2.8)*p;float qa=atan(q.y,q.x);
        float blade=neon(length(q+vec2(.12,0))-.50,.038)*angularWindow(qa,.3,1.3);
        c+=col*blade*2.+vec3(.8,1,1)*pow(blade,3.);
    }else if(id==1){ // opposing crossed blade trails
        for(int i=0;i<2;i++){vec2 q=rot((float(i)*2.-1.)*.70)*p;
            float x=abs(q.x);float slash=neon(q.y-.12*sin(q.x*4.),.027)*exp(-x*x*3.)*smoothstep(-.9,-.4,q.x)*(1.-smoothstep(fill*1.2-.15,fill*1.2+.05,q.x));
            c+=col*slash*1.4+vec3(1,.75,.94)*pow(slash,4.);}
    }else if(id==2){ // main bolt and independent forked branches
        c+=vec3(.8,.9,1)*lightning(p,t,2.)*2.;
        for(int i=0;i<4;i++){vec2 q=rot((float(i)-1.5)*.7)*(p-vec2(0,-.08));c+=col*lightning(q,t,float(i)*5.)*.75*e;}
    }else if(id==3){ // charge chamber, sustained rail beam, muzzle halo
        vec2 q=p+vec2(.55,0);
        c+=col*neon(length(q)-(.22-.12*fill),.025)*(1.+glow);
        float beam=exp(-abs(p.y)*mix(12.,52.,fill))*step(-.48,p.x)*step(p.x,.98);
        c+=col*beam*pow(fill,3.)*1.7+vec3(.85,1,1)*pow(beam,4.)*step(.84,fill);
    }else if(id==4){ // curved ion trails with progressive head
        float xx=p.x-mix(-.45,.6,fill);float y=p.y-.12*sin(p.x*7.+t*2.);
        vec4 ribbon=fryerRibbon(clamp(-xx/1.3,0.,1.),.6+trail*1.5,y/.10,col,vec3(.7,1,1.8),false);
        c+=ribbon.rgb*ribbon.a*step(xx,0.)+vec3(.7,1,1)*exp(-(xx*xx+y*y)*120.)*2.;
    }else if(id==5){ // cone flame / blast field
        float sector=angularWindow(a,0.,.58);
        float wave=exp(-abs(r-fill*1.05)*7.);
        float noise=fbm(p*14.-vec2(t*4.,0));
        c+=mix(col,vec3(1,.95,.65),noise)*sector*(wave*1.5+noise*mask(r-fill*1.05)*.65)*e;
    }else if(id==6){ // multiple independently spaced bullet streams
        float spoke=pow(max(0.,cos(a*18.)),26.);
        float band=pow(max(0.,sin(r*42.-t*15.)),12.);
        c+=col*spoke*band*mask(r-1.)*1.5+vec3(1,.85,.45)*neon(r-fill*.95,.020)*e;
    }else if(id==7){ // staggered curving missiles and tapering exhaust
        for(int i=0;i<4;i++){float k=float(i),x=mix(-.80,.82,clamp(fill*1.3-k*.10,0.,1.));
            vec2 q=p-vec2(x,(k-1.5)*.23+.065*sin(p.x*10.+k));
            vec4 exhaust=fryerRibbon(clamp(-q.x/.55,0.,1.),1.6,q.y/.095,col,vec3(2.4,2.0,1.3),true);
            c+=exhaust.rgb*exhaust.a*step(q.x,0.);
            c+=vec3(1,.93,.78)*mask(abs(q.x)*.8+abs(q.y)-.055);}
    }else if(id==8){ // falling meteor, contact crater, secondary ejecta
        vec2 q=p-vec2(mix(-.55,0.,min(fill*2.,1.)),mix(-.65,0.,min(fill*2.,1.)));
        c+=col*exp(-length(q)*9.)*(1.-smoothstep(.45,.62,fill))*2.;
        vec4 blast=fryerCombatEffect(p,clamp((fill-.5)*2.,0.,1.),FRYER_PLASMA,vec3(1.));
        c+=blast.rgb*blast.a*step(.5,fill);
        c+=vec3(.17,.05,.025)*mask(r-.28)*step(.5,fill);
    }else if(id==9){ // expanding diamond cracks along crystalline fracture
        float d=abs(p.x)+abs(p.y)-(.12+fill*.8);
        float crack=neon(sin(p.x*21.+p.y*12.)*sin(p.y*22.),.035)*mask(r-.75);
        c+=col*(neon(d,.022)*2.+crack*(1.-dissolve)*.55);
    }else if(id==10){ // ritual circle with segmented rings and independently rotated glyph anchors
        c+=col*(neon(r-.63,.010)+neon(r-.46,.011)*step(.15,cos(a*32.)));
        for(int i=0;i<8;i++){vec2 q=rot(float(i)*TAU/8.+t*.15)*p-vec2(.55,0);
            c+=col*neon(hex(q,.061),.009)*1.5;}
        c+=palette(a/TAU+t*.09)*neon(star(rot(-t*.25)*p,6.,.34),.014)*fill*1.4;
    }else if(id==11){ // collapsing ring that snaps to a hot pinhole
        float radius=max(.012,.65*(1.-fill));
        c+=palette(a/TAU+t*.15)*neon(r-radius,.035)*2.;
        c+=col*exp(-r*r*mix(4.,180.,fill))*fill*1.7;
        c+=col*pow(max(0.,sin(a*14.+log(max(r,.02))*9.)),10.)*neon(r-radius,.16)*e;
    }else if(id==12){ // gravity lens accretion disk, central occlusion
        vec2 q=rot(.35)*p;float disk=length(q*vec2(1,3.));
        c+=palette(a/TAU+t*.17)*neon(disk-.65,.070)*(1.+fbm(q*13.+t));
        c*=1.-mask(r-.23);
        c+=col*neon(r-.25,.029)*1.3;
    }else if(id==13){ // perspective corridor: repeating rectilinear depth
        float depth=1./max(max(abs(p.x),abs(p.y)),.04);
        float wall=neon(fract(depth*.55-t*2.)-.5,.035);
        c+=col*wall*(.4+e)*step(.12,r)*(.4+.6*pow(abs(cos(a*4.)),12.));
    }else if(id==14){ // flame wall follows a moving vertical turbulent boundary
        float noise=fbm(p*8.+vec2(t*.7,t*2.5));
        float x=p.x-(fill-.5)*1.3+(noise-.5)*.28;
        float fire=exp(-abs(x)*8.)*(.7+.7*noise);
        c+=mix(vec3(1,.15,.005),vec3(1,.9,.42),noise)*fire*1.5;
    }else if(id==15){ // tapered ice projectile with internal facets
        vec2 q=rot(-.3)*p-vec2(mix(-.55,.45,fill),0);
        float body=max(abs(q.y)*1.8+q.x*.28-.13,abs(q.x)-.42);
        c+=col*mask(body)*(.35+.4*abs(sin(q.x*24.+q.y*18.)))+vec3(.8,1,1)*neon(body,.014);
        c+=col*neon(q.y,.025)*step(q.x,-.12)*exp(-abs(q.x)*2.)*.8;
    }else if(id==16){ // restorative petals unfold on a pulse, not a damage blast
        float petals=.18+.36*fill*(.6+.4*cos(a*7.));
        c+=col*mask(r-petals)*(.15+.30*e)+col*neon(r-petals,.027)*1.6;
        c+=vec3(.8,1,.7)*neon(min(abs(p.x),abs(p.y)),.014)*mask(r-.16)*1.4;
    }else if(id==17){ // drifting poison miasma, multiple density lobes
        float fog=fbm(rot(t*.07)*p*4.+vec2(t*.37,-t*.14));
        float density=smoothstep(.25,.69,fog)*exp(-r*r*1.7);
        c+=mix(col,vec3(.45,.24,.04),fog)*density*1.4+col*neon(fog-.55,.035)*density*.4;
    }else if(id==18){ // directional parry shield and reflected pulse
        float sector=angularWindow(a,-.30,1.);
        c+=col*neon(r-.45,.027)*sector*1.8;
        c+=vec3(.8,1,1)*neon(r-(.45+fill*.55),.017)*angularWindow(a,-.30,.7)*e*1.8;
        c+=col*neon(segment(p,vec2(-.4,.42),vec2(.25,-.4)),.025)*(1.-fill);
    }else if(id==19){ // blink: two distinct silhouettes connected by light
        vec2 old=p+vec2(.48,0),next=p-vec2(.48,0);
        c+=col*neon(hex(old,.20),.020)*(1.-fill)+vec3(1,.85,1)*neon(hex(next,.20),.020)*fill;
        c+=col*neon(p.y,.028)*step(abs(p.x),.48)*e*2.;
    }else if(id==20){ // coherent ash erosion through moving noise threshold
        float hull=mask(hex(p,.53));float smoke=fbm(p*12.+vec2(0,t*.6));
        float keep=step(dissolve,smoke);float edge=neon(smoke-dissolve,.028);
        c+=col*hull*keep*(.2+.5*smoke)+vec3(1,.55,.23)*hull*edge*1.7;
        c+=vec3(.30,.20,.15)*smoke*exp(-r*r*2.)*dissolve*.6;
    }else if(id==21||id==22||id==23){ // three distinct transition masks
        vec3 before=vec3(.02,.09,.18)+vec3(.12,.45,.7)*grid(rot(.45)*p,9.)*.5;
        vec3 after=vec3(.14,.035,.10)+vec3(.60,.23,.66)*grid(rot(-.4)*p,13.)*.5;
        float d=0.;
        if(id==21)d=r-mix(-.08,2.,fill);
        if(id==22){vec2 q=p*6.;float order=mod(floor(q.x)+floor(q.y),2.);d=max(abs(fract(q).x-.5),abs(fract(q).y-.5))-mix(-.12,.73,fill)-order*.11;}
        if(id==23)d=fract(a/TAU+1.)-fill;
        c=mix(after,before,smoothstep(-.010,.010,d))+col*neon(d,.013)*1.4;
    }else{ // multi-layer stellar detonation
        float front=neon(r-fill*1.25,.025),echo=neon(r-fill*.79,.045);
        float rays=pow(max(0.,cos(a*19.+t*.4)),16.)*exp(-r*2.);
        c+=palette(a/TAU+t*.13)*(front*2.+echo*1.2+rays*e)+vec3(1,.92,.64)*exp(-r*r*30.)*e*2.;
    }
    return c;
}
