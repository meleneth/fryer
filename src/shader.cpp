#include "fryer/shader.hpp"
namespace fryer {
ShaderUniforms shader_uniforms(const Frame& f, Tick age, Tick length, unsigned width, unsigned height,
                               unsigned scene, Color base, Settings settings, bool overview) {
    auto tint=f.tinted?f.tint:base;
    const auto heat=std::isfinite(settings.heat)?std::clamp(settings.heat,0.f,2.f):0.f;
    const float elapsed=settings.reduced_motion || heat==0?0.f:static_cast<float>(std::min(age,length))/tick_hz;
    return {
        {static_cast<float>(std::max(1u,width)),static_cast<float>(std::max(1u,height)),elapsed,
         length?static_cast<float>(std::min(age,length))/static_cast<float>(length):0.f},
        {f.scale,f.stretch_x,f.stretch_y,f.rotation},
        {f.opacity,f.fill,f.glow,f.flash},
        {f.distortion,f.chromatic,f.dissolve,f.trail/320.f},
        {tint.r/255.f,tint.g/255.f,tint.b/255.f,tint.a/255.f},
        {static_cast<float>(scene),heat,settings.reduced_motion?1.f:0.f,overview?1.f:0.f},
        {f.shake.x,f.shake.y,f.rise,f.value}
    };
}
}
