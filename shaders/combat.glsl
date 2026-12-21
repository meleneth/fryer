#ifndef FRYER_COMBAT_GLSL
#define FRYER_COMBAT_GLSL
// Renderer-independent HDR combat masks. RGB is linear light, alpha is
// continuous coverage for source-alpha additive blending. No global time.
// UV is centered in [-1,1] for a normal effect; callers may pad the quad.
const int FRYER_COATING=0;
const int FRYER_ELECTRIC=1;
const int FRYER_PLASMA=2;
const int FRYER_PRESSURE=3;
const int FRYER_MIST=4;
const int FRYER_CORONA=5;
const int FRYER_RAIL_MUZZLE=6;
const int FRYER_CAPTURE=7;
const int FRYER_VORTEX=8;
const float FRYER_COMBAT_TAU=6.28318530718;
float fryerCombatHash(vec2 p) { return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float fryerCombatNoise(vec2 p) {
  vec2 cell=floor(p),f=fract(p);
  f=f*f*(3.0-2.0*f);
  return mix(mix(fryerCombatHash(cell),fryerCombatHash(cell+vec2(1,0)),f.x),
             mix(fryerCombatHash(cell+vec2(0,1)),fryerCombatHash(cell+vec2(1,1)),f.x),f.y);
}
float fryerCombatFbm(vec2 p) {
  float result=0.0,amplitude=0.5;
  for(int i=0;i<4;++i) {
    result+=amplitude*fryerCombatNoise(p);
    p=mat2(1.6,-1.2,1.2,1.6)*p+vec2(4.1,9.3);
    amplitude*=0.5;
  }
  return result;
}
float fryerCombatRing(float r,float at,float width) {
  return 1.0-smoothstep(width*0.35,width,abs(r-at));
}

vec4 fryerCombatEffect(vec2 uv,float progress,int kind,vec3 tint) {
  float age=clamp(progress,0.0,1.0);
  float radius=length(uv);
  float angle=atan(uv.y,uv.x);
  // Stable procedural flow, driven by effect age rather than wall-clock time.
  float turbulence=fryerCombatFbm(uv*5.2+vec2(age*3.7,-age*2.1));
  float fine=fryerCombatNoise(uv*23.0+vec2(-age*7.0,age*4.0));
  float irregular=(turbulence-0.48)*0.24+(fine-0.5)*0.055;
  float alpha=0.0;
  vec3 color=vec3(0.0);
  if(kind==FRYER_COATING) { // Saturator: viscous, branching primer coating.
    float edge=0.78+irregular;
    float body=1.0-smoothstep(edge-0.16,edge+0.04,radius);
    float filaments=pow(max(0.0,sin(angle*11.0+turbulence*8.0)),12.0);
    float outer=filaments*(1.0-smoothstep(0.55,1.0,radius));
    alpha=(body*0.78+outer*0.32)*pow(1.0-age,1.15);
    float rim=fryerCombatRing(radius,edge-0.1,0.16);
    color=mix(vec3(0.015,0.28,0.65),vec3(0.24,1.0,1.65),rim+fine*0.24);
  } else if(kind==FRYER_ELECTRIC || kind==FRYER_CORONA) { // Electric strike and muzzle corona.
    float arcs=pow(abs(cos(angle*7.0+turbulence*6.0+age*3.0)),23.0);
    float secondary=pow(abs(sin(angle*13.0-fine*5.0)),48.0);
    float core=1.0-smoothstep(0.0,0.42,radius);
    float corona=exp(-radius*5.5);
    alpha=(core*0.85+arcs*(1.0-radius)*0.95+
          secondary*(1.0-radius)*0.32+corona*0.65)*pow(1.0-age,2.2);
    color=mix(vec3(0.12,0.38,1.4),vec3(1.6,1.8,2.2),core+arcs*0.6);
  } else if(kind==FRYER_PLASMA) { // Ignited plasma, with turbulent shell and cooling fire.
    float front=0.16+age*0.88+irregular*(0.65+age*0.35);
    float flash=exp(-radius*radius*8.0)*pow(1.0-age,5.0);
    float cloud=(1.0-smoothstep(front*0.55,front+0.18,radius))*
                smoothstep(0.20,0.75,turbulence);
    float shell=fryerCombatRing(radius,front,0.19+age*0.1);
    float hot=(1.0-smoothstep(0.0,max(0.18,0.65-age*0.38),radius));
    float pockets=smoothstep(0.25,0.7,turbulence);
    float embers=pow(max(0.0,fine-0.63),3.0)*8.0;
    alpha=(shell*(0.60+pockets*0.4)+hot*(0.65+pockets*0.35)+
           embers*max(0.0,1.0-radius)*0.35+cloud*0.48+flash)*pow(1.0-age,0.85);
    vec3 fire=mix(vec3(1.1,0.08,0.008),vec3(2.2,0.78,0.11),pockets);
    color=mix(fire,vec3(3.2,2.7,1.7),clamp(hot*pow(1.0-age,2.0)+flash,0.0,1.0));
  } else if(kind==FRYER_PRESSURE) { // Pressure wave: bright leading edge and ionized wake.
    float front=age*1.15;
    float leading=fryerCombatRing(radius,front,0.045+0.025*age);
    float wake=fryerCombatRing(radius,front-0.09,0.18);
    float facets=0.78+0.22*sin(angle*24.0+fine*3.0);
    alpha=(leading+wake*0.38)*facets*pow(1.0-age,0.85);
    color=mix(vec3(0.08,0.42,1.1),vec3(0.65,1.3,2.0),leading);
  } else if(kind==FRYER_RAIL_MUZZLE) { // White-hot rail muzzle flash.
    float glow=exp(-radius*radius*10.0);
    float arc=pow(abs(cos(angle*4.0+turbulence)),24.0)
              *(1.0-smoothstep(0.2,1.0,radius));
    alpha=(glow*0.8+arc*0.4)*pow(1.0-age,2.0);
    color=mix(vec3(0.1,0.5,1.8),vec3(2.4,2.7,3.0),glow);
  } else if(kind==FRYER_CAPTURE) { // Energy captured at the field boundary.
    float core=exp(-radius*radius*12.0);
    float ripple=fryerCombatRing(radius,age*0.85,0.13);
    alpha=(core+ripple*0.6)*pow(1.0-age,1.5);
    color=mix(vec3(0.45,0.10,1.8),vec3(1.8,1.4,3.0),core);
  } else if(kind==FRYER_VORTEX) { // Inward moving spiral capture field, bounded at actual radius.
    float spiral=pow(0.5+0.5*cos(angle*5.0+radius*18.0+age*FRYER_COMBAT_TAU*3.0),5.0);
    float rim=fryerCombatRing(radius,1.0,0.065);
    float inward=0.5+0.5*cos(radius*26.0+age*FRYER_COMBAT_TAU*4.0);
    float falloff=(1.0-smoothstep(0.88,1.02,radius))*smoothstep(0.10,0.28,radius);
    alpha=(spiral*0.45+inward*0.15+0.10)*falloff+rim*0.85;
    color=mix(vec3(0.16,0.06,0.9),vec3(0.85,0.48,2.4),clamp(spiral+rim,0.0,1.0));
  } else if(kind==FRYER_MIST) { // Saturator muzzle pulse.
    float mist=1.0-smoothstep(0.18,0.8+irregular,radius);
    float droplets=pow(max(0.0,fine-0.63),2.0)*4.0;
    alpha=(mist+droplets*mist*0.35)*pow(1.0-age,1.6);
    color=mix(vec3(0.05,0.6,1.2),vec3(0.6,1.7,2.0),mist);
  }
  // Every effect must be transparent before its quad boundary, including
  // late shock rings and turbulent fire. Never let the quad clip the light.
  alpha*=1.0-smoothstep(1.08,1.42,radius);
  if(alpha<=0.003 || radius>=1.42) return vec4(0);
  return vec4(color*tint,clamp(alpha,0.0,1.0));

}
// Ribbon age: 0 at the head, 1 at the tail. Lateral is signed normalized
// edge distance; taper selects the thrust/rocket profile vs projectile beam.
vec4 fryerRibbon(float progress,float intensity,float lateral,vec3 outer,vec3 hot,bool taper) {
    float age=clamp(progress,0.0,1.0);
    intensity=clamp(intensity,0.0,3.0);
    lateral=abs(lateral);
    float envelope=pow(max(0.0,1.0-lateral),2.6);
    float core=pow(max(0.0,1.0-lateral),14.0);
    float fade=pow(1.0-age,1.45);
    if(taper) {
        float width=1.0-0.55*age;
        float q=lateral/max(width,0.001);
        envelope=exp(-q*q*3.2)*(1.0-smoothstep(0.68,1.0,lateral));
        core=exp(-q*q*30.0);
        fade=pow(1.0-age,1.1);
    }
    float alpha=clamp((envelope*(taper?0.30:0.34)+core*(taper?0.85:0.70))*fade*intensity,0.0,1.0);
    if(alpha<0.002 || lateral>=1.0) return vec4(0);
    return vec4(mix(outer,hot,core),alpha);
}
float fryerGlowTap(vec2 offset) {return exp(-dot(offset,offset)*0.48);}
float fryerGlowBoundary(vec2 local) {return 1.0-smoothstep(1.04,1.32,max(abs(local.x),abs(local.y)));}
#endif
