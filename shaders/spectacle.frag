#version 450
#extension GL_GOOGLE_include_directive : require
#include "fryer.glsl"
#include "combat.glsl"
#include "spectacle.glsl"
#include "gallery_common.glsl"
void main(){SceneInput s=inputState();outColor=outputState(spectacleShowcase(int(u.control.x+.5)-75,s.p,s.time,s.phase,s.fill,s.glow,s.dissolve,s.trail,s.tint),s);}
