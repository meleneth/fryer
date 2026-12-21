#version 450
#extension GL_GOOGLE_include_directive : require
#include "fryer.glsl"
#include "interface.glsl"
#include "gallery_common.glsl"
void main(){SceneInput s=inputState();outColor=outputState(interfaceShowcase(int(u.control.x+.5)-50,s.p,s.time,s.phase,s.fill,s.glow,s.value,s.tint),s);}
