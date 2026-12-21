#include "fryer/shader.hpp"
namespace fryer {
unsigned effect_count(const Frame& frame) {
    return std::min(frame.ring_count,static_cast<unsigned>(frame.rings.size()))+
           std::min(frame.particle_count,static_cast<unsigned>(frame.particles.size()));
}
unsigned pack_effect_batch(const Frame& frame,unsigned first,float aspect,EffectBatch& batch,Point anchor) {
    batch={};
    batch.viewport={std::isfinite(aspect)?std::max(.01f,aspect):1.f,720,0,0};
    const auto rings=std::min(frame.ring_count,static_cast<unsigned>(frame.rings.size()));
    const auto color=[](Color c,float a) {
        return std::array<float,4>{c.r/255.f,c.g/255.f,c.b/255.f,a*c.a/255.f};
    };
    unsigned count=0;
    const float x=anchor.x+frame.shake.x,y=anchor.y+frame.shake.y-frame.rise;
    for(unsigned i=first;i<effect_count(frame) && count<gpu_batch_capacity;++i,++count) {
        auto& out=batch.instances[count];
        if(i<rings) {
            const auto& ring=frame.rings[i];
            const float extent=std::max(1.f,ring.radius+20);
            out.geometry={x,y,extent,0};
            out.color=color(ring.color,ring.alpha);
            out.style={0,1,ring.radius/extent,0};
        } else {
            const auto& particle=frame.particles[i-rings];
            out.geometry={x+particle.offset.x,y+particle.offset.y,particle.size,particle.rotation};
            out.color=color(particle.color,particle.alpha);
            out.style={static_cast<float>(particle.shape),particle.aspect,0,0};
        }
    }
    return count;
}
void shader_label(ShaderUniforms& u,std::string_view name,bool emphasized,bool bottom) {
    u.label={};
    const auto n=std::min(name.size(),std::size_t{32});
    for(std::size_t i=0;i<n;++i) {
        const auto c=static_cast<unsigned char>(name[i]);
        u.label[i/4]|=static_cast<std::uint32_t>(c)<<(8*(i%4));
    }
    u.label_style={static_cast<float>(n),emphasized?1.f:0.f,bottom?1.f:0.f,0};
}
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
