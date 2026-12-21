#include "fryer/meter.hpp"

namespace fryer {
namespace {
float normalized(float value) {
    return std::isfinite(value)?std::clamp(value,0.f,1.f):0.f;
}
}
void Meter::reset(float value,Tick now) {
    initialized_=true;
    value_=from_=normalized(value);
    began_=last_=now;
    recipe_={};
    bindings_={};
    seed_=0;
}
void Meter::update(float value,Tick now,Recipe damage,Recipe gain) {
    value=normalized(value);
    if(!initialized_ || now<last_) {reset(value,now);return;}
    last_=now;
    if(value==value_) return;
    const auto previous=frame(now);
    const bool falling=value<value_;
    from_=falling?std::max(previous.trail,value_):value_;
    value_=value;
    recipe_=falling?damage:gain;
    began_=now;
    bindings_={};
    bindings_.set(recipe_,"previous",from_);
    bindings_.set(recipe_,"current",value_);
    ++seed_;
}
MeterFrame Meter::frame(Tick now,Settings settings) const {
    const Tick age=now>=began_?now-began_:0;
    const auto sampled=sample(recipe_,age,seed_,settings,bindings_);
    return {value_,sampled.fill_set?sampled.fill:value_,sampled};
}
}
