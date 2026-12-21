#version 450
#extension GL_GOOGLE_include_directive : require
#include "fryer.glsl"
#include "materials.glsl"
#include "gallery_common.glsl"
void main(){SceneInput s=inputState();outColor=outputState(materialShowcase(int(u.control.x+.5)-25,s.p,s.time,s.phase,s.fill,s.tint),s);}
