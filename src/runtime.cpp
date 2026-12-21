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
    case Ease::in_quad: return p*p;
    case Ease::in_out_cubic: return p<0.5f?4*p*p*p:1-std::pow(-2*p+2,3.f)/2;
    case Ease::out_elastic:
        if (p==0 || p==1) return p;
        return std::pow(2.f,-10*p)*std::sin((p*10-.75f)*2*std::numbers::pi_v<float>/3)+1;
    case Ease::out_bounce: {
        constexpr float n=7.5625f,d=2.75f;
        if(p<1/d) return n*p*p;
        if(p<2/d) { p-=1.5f/d;return n*p*p+.75f; }
        if(p<2.5f/d) { p-=2.25f/d;return n*p*p+.9375f; }
        p-=2.625f/d;return n*p*p+.984375f;
    }
    case Ease::out_back: { float q=p-1; return 1+2.70158f*q*q*q+1.70158f*q*q; }
    }
    return p;
}
Tick duration(Recipe recipe) {
    Tick end=0;
    for (const auto& t: recipe.tracks) end=std::max(end,Tick(t.start)+t.duration);
    return end;
}
bool Bindings::set(Recipe recipe, std::string_view name, float value) {
    for (unsigned i=0; i<recipe.parameters.size() && i<max_parameters; ++i) {
        const auto& p=recipe.parameters[i];
        if(p.name!=name) continue;
        if(!std::isfinite(value) || value<p.minimum || value>p.maximum) return false;
        values_[i]=value; names_[i]=p.name; present_[i]=true;
        return true;
    }
    return false;
}
float Bindings::resolve(Recipe recipe, Scalar scalar) const {
    if(scalar.parameter<0) return scalar.offset;
    const auto i=static_cast<unsigned>(scalar.parameter);
    if(i>=recipe.parameters.size() || i>=max_parameters) return scalar.offset;
    const auto& p=recipe.parameters[i];
    const auto value=present_[i] && names_[i]==p.name && values_[i]>=p.minimum && values_[i]<=p.maximum
        ?values_[i]:p.initial;
    return scalar.offset+scalar.multiplier*value;
}
Frame sample(Recipe recipe, Tick age, std::uint32_t seed, Settings settings, const Bindings& bindings) {
    Frame f;
    const float heat=std::isfinite(settings.heat)?std::clamp(settings.heat,0.f,2.f):0.f;
    if (heat==0) return f;
    const float motion=settings.reduced_motion?0.f:heat;
    unsigned index=0;
    for (const auto& t: recipe.tracks) {
        const auto key=mix(seed ^ mix(index++));
        if (!t.duration || age<t.start || age-t.start>=t.duration) continue;
        const float p=static_cast<float>(age-t.start)/static_cast<float>(t.duration);
        const float v=std::lerp(bindings.resolve(recipe,t.from),bindings.resolve(recipe,t.to),ease(t.ease,p));
        switch(t.kind) {
        case Kind::scale: f.scale = std::clamp(f.scale * std::max(0.f,1+(v-1)*motion),0.f,16.f); break;
        case Kind::shake:
            f.shake.x += v*motion*(unit(key^static_cast<std::uint32_t>(age))*2-1);
            f.shake.y += v*motion*(unit(key^static_cast<std::uint32_t>(age)^0xad43u)*2-1);
            break;
        case Kind::flash: f.flash=std::max(f.flash,std::clamp(v*heat*(settings.reduced_motion?0.25f:1.f),0.f,1.f)); break;
        case Kind::cycle:
            if (!settings.reduced_motion) { f.tint=hue(v-std::floor(v)); f.tinted=true; }
            break;
        case Kind::stretch_x: f.stretch_x = std::clamp(f.stretch_x * std::max(0.f, 1+(v-1)*motion),0.f,16.f); break;
        case Kind::stretch_y: f.stretch_y = std::clamp(f.stretch_y * std::max(0.f, 1+(v-1)*motion),0.f,16.f); break;
        case Kind::rotation: f.rotation += v*motion; break;
        case Kind::rise: f.rise += v*motion; break;
        case Kind::glow: f.glow=std::max(f.glow,std::clamp(v*heat,0.f,2.f)); break;
        case Kind::counter: f.value=std::clamp(v,0.f,9999.f); f.value_set=true; break;
        case Kind::fill: f.fill=std::clamp(v,0.f,1.f); f.fill_set=true; break;
        case Kind::opacity: f.opacity *= std::clamp(v,0.f,1.f); break;
        case Kind::trail: f.trail=std::max(f.trail,std::clamp(v*motion,0.f,320.f)); break;
        case Kind::distortion: f.distortion=std::max(f.distortion,std::clamp(v*motion,0.f,1.f)); break;
        case Kind::chromatic: f.chromatic=std::max(f.chromatic,std::clamp(v*motion,0.f,1.f)); break;
        case Kind::dissolve: f.dissolve=std::max(f.dissolve,std::clamp(v*motion,0.f,1.f)); break;
        case Kind::ring:
            if (motion>0 && f.ring_count<f.rings.size()) f.rings[f.ring_count++]={std::max(0.f,v*motion),1-p,t.color};
            break;
        case Kind::burst:
        case Kind::shards:
        case Kind::confetti:
        case Kind::streaks:
            if (motion==0) break;
            for(unsigned i=0;i<t.count && f.particle_count<f.particles.size();++i) {
                const auto k=mix(key^i);
                const float a=unit(k)*2*std::numbers::pi_v<float>;
                const float distance=v*motion*(0.35f+0.65f*unit(k^0x932u));
                const float spin=(unit(k^0x453u)*2-1)*p*10;
                Point offset{std::cos(a)*distance,std::sin(a)*distance};
                float size=(3+7*unit(k^0x52u))*std::lerp(1.f,.4f,p);
                float alpha=1-p*p;
                float angle=a,aspect=2.5f;
                auto shape=ParticleShape::spark;
                if(t.kind==Kind::shards) {
                    shape=ParticleShape::shard;size*=2.2f;aspect=1.5f;angle+=spin;
                    offset.y+=p*p*80*motion;
                } else if(t.kind==Kind::confetti) {
                    shape=ParticleShape::confetti;
                    offset.y=offset.y*.65f-p*120*motion+p*p*220*motion;
                    angle+=spin;aspect=std::lerp(.2f,1.8f,std::abs(std::sin(spin+a)));
                    size*=1.9f;
                } else if(t.kind==Kind::streaks) {
                    shape=ParticleShape::streak;size*=2;aspect=5+5*unit(k^0x823u);
                    alpha*=1-p;
                }
                f.particles[f.particle_count++]={offset,size,alpha,t.color,angle,aspect,shape};
            }
            break;
        }
    }
    return f;
}
}
