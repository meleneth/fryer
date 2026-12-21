// UI material vocabulary. These functions work in local normalized coordinates.
float pipArray(vec2 p,float fill,float count){
    vec2 q=vec2((p.x+.70)/1.4*count,p.y);
    float illuminated=step(floor(q.x)/count+.01,fill);
    vec2 f=vec2(fract(q.x)-.5,q.y*8.);
    return mask(boxSdf(f,vec2(.40,.72),.15))*step(0.,q.x)*step(q.x,count)*illuminated;
}
vec3 metalMedal(vec2 p,float t,float points,vec3 col){
    float r=length(p),a=atan(p.y,p.x);
    return col*mask(r-.49)*(.20+.3*sin(a*points+t*2.))+col*neon(r-.49,.019)*1.4+vec3(1,.9,.6)*neon(star(p,points,.27),.012)*1.2;
}
vec3 interfaceShowcase(int id,vec2 p,float t,float phase,float f,float glow,float value,vec3 col){
    float r=length(p),a=atan(p.y,p.x);
    vec3 c=vec3(.006,.011,.025)+col*.025*grid(p,8.);
    if(id==0){ // separately lit armor pips
        c+=col*pipArray(p,1.,10.)*.10;
        c+=col*pipArray(p,f,10.)*(.65+glow*.35);
        c+=col*neon(boxSdf(p,vec2(.74,.14),.05),.009);
        c+=vec3(.82,.95,1)*numberMask((p-vec2(0,.36))*2.,floor(f*10.))*.9;
    }else if(id==1){ // base health and separate extra reservoir
        for(int i=0;i<2;i++){
            vec2 q=(p-vec2(0,float(i)*.27-.13))/vec2(1.48,.24)+.5;
            float amount=i==0?.78:f;
            if(all(greaterThanEqual(q,vec2(0)))&&all(lessThanEqual(q,vec2(1)))){
                vec4 meter=fryerMeter(q,amount,min(1.,amount+.16),glow,.25,t,i==0?vec3(.15,.75,.45):col,6.,6.);
                c+=meter.rgb*meter.a;
            }
        }
    }else if(id==2){ // vertical liquid vial with sloshing meniscus
        float d=boxSdf(p,vec2(.19,.64),.16);
        float y=mix(.60,-.60,f)+.04*sin(p.x*25.+t*5.);
        c+=col*mask(d)*(.10+step(y,p.y)*(.55+.20*sin(p.y*50.-t*3.)))+col*neon(d,.016)*1.3;
        c+=vec3(.8,.9,1)*neon(p.x+.12,.022)*mask(d)*.3;
    }else if(id==3){ // capacitor rods
        for(int i=0;i<5;i++){float k=float(i);vec2 q=p-vec2((k-2.)*.22,0);
            float d=boxSdf(q,vec2(.08,.36),.035);
            c+=col*mask(d)*(.12+step(q.y,mix(-.36,.36,f))*(.65+.25*sin(t*6.+k)))+col*neon(d,.009);
        }
        c+=col*lightning(rot(PI*.5)*p,t,12.)*f;
    }else if(id==4){ // milestone checkpoints along an XP route
        c+=col*neon(p.y,.019)*step(abs(p.x),.76)*.18;
        c+=col*neon(p.y,.026)*step(p.x,-.76+1.52*f)*step(-.76,p.x);
        for(int i=0;i<5;i++){vec2 q=p-vec2(-.76+float(i)*.38,0);
            c+=metalMedal(q*4.,t,5.,col)*(.24+.76*step(float(i)/4.,f));
        }
        c+=vec3(.86,1,.91)*numberMask((p-vec2(0,-.40))*1.8,value);
    }else if(id==5){ // countdown dial with second hand and numeric readout
        c+=col*neon(r-.58,.012)*step(.3,cos(a*30.));
        c+=col*arcMask(p,.49,f)*2.;
        vec2 hand=.43*vec2(sin(f*TAU),-cos(f*TAU));
        c+=vec3(1,.75,.66)*neon(segment(p,vec2(0),hand),.009)*.8;
        c+=vec3(1,.91,.79)*numberMask(p*1.7,value);
    }else if(id==6){ // physical ammunition silhouettes
        vec2 q=vec2((p.x+.78)/1.56*12.,p.y);float slot=floor(q.x);vec2 w=vec2(fract(q.x)-.5,q.y);
        float casing=mask(boxSdf(w,vec2(.31,.27),.10));float tip=mask(abs(w.x)+abs(w.y+.27)*1.5-.30);
        c+=col*(casing*.6+tip)*step(0.,q.x)*step(q.x,12.)*(.14+.86*step(slot/12.,f));
        c+=vec3(1,.92,.73)*numberMask((p-vec2(0,.48))*1.8,value);
    }else if(id==7){ // mechanical odometer rolling behind a clipped window
        float d=boxSdf(p,vec2(.73,.25),.065);
        c+=col*mask(d)*.11+col*neon(d,.014)*1.3;
        vec2 q=p+vec2(0,fract(value)*.16);
        c+=vec3(1,.83,.45)*numberMask(q*1.05,value)*mask(d)*1.4;
        c+=col*neon(p.y+.20,.020)*mask(d)*.45;
    }else if(id==8){ // stacked rank chevrons
        for(int i=0;i<4;i++){vec2 q=p-vec2(0,float(i)*.19-.32);
            float d=abs(q.y+abs(q.x)*.48)-.050;
            c+=col*mask(d)*step(abs(q.x),.45)*(.18+.82*step(float(i)/4.,f))+col*neon(d,.012)*step(abs(q.x),.48)*.75;
        }
        c+=metalMedal((p-vec2(0,.52))*3.,t,5.,col);
    }else if(id==9){ // embossed victory wax seal
        c+=metalMedal(p,t,12.,col);
        float wreath=neon(r-.61,.023)*step(.22,abs(sin(a*12.)));
        c+=vec3(1,.86,.45)*wreath*1.1;
        c+=col*mask(boxSdf(p-vec2(0,.52),vec2(.28,.25),.05))*.18;
        c+=vec3(1,.93,.57)*neon(star(p,5.,.32),.019);
    }else if(id==10){ // rotating sheen on a rare item card
        float d=boxSdf(p,vec2(.34,.58),.06);
        c+=col*mask(d)*(.12+.32*pow(.5+.5*sin(p.x*5.+p.y*5.-t*4.),9.));
        c+=col*neon(d,.015)*1.4+vec3(.88,.6,.2)*neon(d+.055,.008);
        c+=palette(a/TAU+t*.16)*mask(star(p-vec2(0,-.08),6.,.22))*.85;
        for(int i=0;i<3;i++)c+=col*mask(boxSdf(p-vec2(0,.27+float(i)*.09),vec2(.22,.013),.005))*.5;
    }else if(id==11){ // three-dimensional-looking drop beam and pedestal
        float beam=exp(-abs(p.x)*7.)*(.2+.8*pow(max(0.,1.-abs(p.y)),2.));
        c+=col*beam*(.5+glow)+vec3(1,.93,.65)*neon(p.x,.020)*beam;
        vec2 q=vec2(p.x,(p.y-.53)*3.3);
        c+=col*neon(length(q)-.30,.023)*1.4;
        c+=metalMedal((p+vec2(0,.20))*2.7,t,5.,col);
    }else if(id==12){ // card rotates through thin edge, front and back actually differ
        float width=max(.025,abs(cos(f*PI)));
        vec2 q=vec2(p.x/width,p.y);float d=boxSdf(q,vec2(.36,.58),.07);
        c+=col*(mask(d)*.26+neon(d,.022));
        if(f<.5)c+=col*grid(q,13.)*mask(d)*.5;
        else c+=palette(q.y+t*.08)*mask(star(q,5.,.27))*1.1;
    }else if(id==13){ // minted coin and counter
        vec2 q=(p+vec2(.42,0))*vec2(1.5/max(.25,abs(cos(t*4.))),1.5);
        c+=metalMedal(q,t,8.,col);
        c+=vec3(1,.84,.44)*numberMask((p-vec2(.20,0))*1.15,value)*1.5;
    }else if(id==14){ // reticle points lock onto destination
        float locking=mix(.78,.38,f);
        c+=col*neon(r-.22,.010)*step(.25,cos(a*4.));
        for(int i=0;i<4;i++){vec2 q=rot(float(i)*PI*.5)*p-vec2(locking,0.);
            float arrow=min(segment(q,vec2(.13,-.10),vec2(0,0)),segment(q,vec2(0),vec2(.13,.10)));
            c+=col*neon(arrow,.013)*1.4;
        }
        c+=col*neon(r-.06,.009);
    }else if(id==15){ // checkpoint ribbon unfolds and light climbs along the ends
        float d=boxSdf(p,vec2(.67,.14),.04);
        c+=col*mask(d)*(.2+.55*exp(-abs(p.x-sin(t*3.)*.5)*10.))+col*neon(d,.015);
        c+=col*mask(abs(abs(p.x)-.59)+abs(p.y+.14)-.14)*.6;
        c+=metalMedal(p*4.,t,5.,col);
    }else if(id==16){ // hanging achievement medal with ribbon
        float ribbon=max(abs(p.x)-.19,abs(p.y+.34)-.28);
        c+=col*mask(ribbon)*.26+col*neon(ribbon,.012)*.7;
        c+=metalMedal((p-vec2(0,.15))*1.15,t,10.,col);
        c+=vec3(1,.94,.58)*neon(star(p-vec2(0,.15),5.,.19),.018);
    }else if(id==17){ // corner brackets converge without obscuring target
        vec2 q=abs(p)-vec2(.67,.36)*(1.-.35*f);
        float d=min(segment(q,vec2(-.13,0),vec2(0)),segment(q,vec2(0),vec2(0,-.13)));
        c+=col*neon(d,.013)*1.5;
        c+=col*neon(hex(p,.24),.009)*.4;
    }else if(id==18){ // lock shackle opens, fracture particles handle debris
        float body=boxSdf(p-vec2(0,.18),vec2(.30,.23),.065);
        vec2 q=rot(-f*.72)*(p+vec2(.12,.17));
        float arc=abs(length(q)-.25);arc=max(arc, q.y-.025);
        c+=col*neon(arc,.048)*1.3+col*mask(body)*.45+col*neon(body,.014);
        c-=min(c,vec3(.30))*mask(length(p-vec2(0,.17))-.06);
    }else if(id==19){ // cursor ripple pushes through menu surfaces
        for(int i=0;i<3;i++){
            float d=boxSdf(p-vec2(0,(float(i)-1.)*.25),vec2(.60,.10),.04);
            c+=col*(mask(d)*.12+neon(d,.012)*.4);
        }
        c+=col*neon(r-f*.8,.028)*(1.-f)*1.7;
    }else if(id==20){ // underline tracks between an actual tab rail
        for(int i=0;i<4;i++){float x=-.63+float(i)*.42;float d=boxSdf(p-vec2(x,0),vec2(.19,.14),.025);
            c+=col*(mask(d)*.12+neon(d,.010)*.5);}
        float pos=mix(-.63,.63,f);
        c+=col*mask(boxSdf(p-vec2(pos,.20),vec2(.16,.025),.02))*1.3+col*neon(p.x-pos,.050)*exp(-abs(p.y-.2)*12.)*.4;
    }else if(id==21){ // slider track and illuminated knob
        c+=col*neon(p.y,.024)*step(abs(p.x),.69)*.28;
        c+=col*neon(p.y,.037)*step(p.x,mix(-.69,.69,f))*step(-.69,p.x);
        vec2 q=p-vec2(mix(-.69,.69,f),0);
        c+=col*(mask(length(q)-.11)*.75+neon(length(q)-.12,.018)*1.4);
    }else if(id==22){ // directional damage wedges at viewport perimeter
        float angle=cos(a-t*1.7);
        c+=col*pow(max(0.,angle),14.)*exp(-abs(r-.74)*8.)*(.4+glow);
        c+=col*neon(r-.68,.022)*step(.80,angle);
        c+=vec3(1,.8,.7)*neon(hex(p,.16),.009)*.45;
    }else if(id==23){ // reward wheel: decelerating segment rotor and pointer
        float angle=a+f*TAU*3.5;float slice=floor(fract(angle/TAU)*8.);
        c+=palette(slice/8.)*mask(r-.57)*(1.-smoothstep(.92,.98,fract(angle/TAU*8.)))*(.55+.25*cos(r*12.));
        c+=col*neon(r-.58,.021);
        c+=vec3(1,.95,.7)*mask(abs(p.x)+abs(p.y+.65)*1.5-.11);
        c+=vec3(1)*numberMask(p*2.1,value);
    }else{ // nested star tier, progressive outer points and iridescent sweep
        vec2 q=rot(t*.55)*p;
        float d=star(q,5.,.46);
        c+=col*mask(d)*(.35+.40*f)+palette(a/TAU+t*.12)*neon(d,.023)*1.6;
        for(int i=0;i<5;i++){vec2 w=rot(float(i)*TAU/5.)*p-vec2(.63,0);
            c+=col*mask(star(w,5.,.08))*step(float(i)/5.,f);}
    }
    return c;
}
