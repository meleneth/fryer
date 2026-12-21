#include "fryer/runtime.hpp"
#include <numbers>
namespace fryer {
namespace {
std::uint32_t mix(std::uint32_t x) {
    x ^= x >> 16; x *= 0x7feb352du; x ^= x >> 15;
    x *= 0x846ca68bu; return x ^ (x >> 16);
}
float unit(std::uint32_t x) { return static_cast<float>(mix(x) >> 8) / 16777216.0f; }
Color hue(float phase) {
    auto channel = [phase](float offset) {
        return static_cast<unsigned char>(255 * std::clamp(std::abs(std::fmod(phase*6+offset,6.f)-3.f)-1.f,0.f,1.f));
    };
    return {channel(0),channel(4),channel(2),255};
}
}
float ease(Ease curve, float p) {
    p = std::clamp(p, 0.f, 1.f);
    switch(curve) {
    case Ease::linear: return p;
    case Ease::out_quad: return 1-(1-p)*(1-p);
    case Ease::out_back: { float q=p-1; return 1+2.70158f*q*q*q+1.70158f*q*q; }
    }
    return p;
}
Tick duration(Recipe recipe) {
    Tick end=0;
    for (const auto& t: recipe.tracks) end=std::max(end,Tick(t.start)+t.duration);
    return end;
}
Frame sample(Recipe recipe, Tick age, std::uint32_t seed, Settings settings) {
    Frame f;
    const float heat=std::isfinite(settings.heat)?std::clamp(settings.heat,0.f,2.f):0.f;
    if (heat==0) return f;
    const float motion=settings.reduced_motion?0.f:heat;
    unsigned index=0;
    for (const auto& t: recipe.tracks) {
        const auto key=mix(seed ^ mix(index++));
        if (!t.duration || age<t.start || age-t.start>=t.duration) continue;
        const float p=static_cast<float>(age-t.start)/static_cast<float>(t.duration);
        const float v=std::lerp(t.from,t.to,ease(t.ease,p));
        switch(t.kind) {
        case Kind::scale: f.scale *= std::max(0.f,1+(v-1)*motion); break;
        case Kind::shake:
            f.shake.x += v*motion*(unit(key^static_cast<std::uint32_t>(age))*2-1);
            f.shake.y += v*motion*(unit(key^static_cast<std::uint32_t>(age)^0xad43u)*2-1);
            break;
        case Kind::flash: f.flash=std::max(f.flash,std::clamp(v*heat*(settings.reduced_motion?0.25f:1.f),0.f,1.f)); break;
        case Kind::cycle: if (!settings.reduced_motion) f.tint=hue(v-std::floor(v)); break;
        case Kind::ring:
            if (motion>0 && f.ring_count<f.rings.size()) f.rings[f.ring_count++]={std::max(0.f,v*motion),1-p,t.color};
            break;
        case Kind::burst:
            if (motion==0) break;
            for(unsigned i=0;i<t.count && f.particle_count<f.particles.size();++i) {
                auto k=mix(key^i);
                float a=unit(k)*2*std::numbers::pi_v<float>;
                float distance=v*motion*(0.35f+0.65f*unit(k^0x932u));
                f.particles[f.particle_count++]={{std::cos(a)*distance,std::sin(a)*distance},2+5*unit(k^0x52u),1-p,t.color};
            }
            break;
        }
    }
    return f;
}
}
