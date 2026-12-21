#include "fryer/player.hpp"
namespace fryer {
bool Player::advance(Tick now) {
    if(now<now_) return false;
    now_=now;
    unsigned kept=0;
    for(unsigned i=0;i<count_;++i) {
        const auto& instance=instances_[i];
        if(now-instance.start<duration(instance.recipe)) instances_[kept++]=instance;
    }
    count_=kept;
    return true;
}
bool Player::emit(Recipe recipe, Tick now, Point anchor, std::uint32_t seed, const Bindings& bindings) {
    if(now<now_ || duration(recipe)==0 || !std::isfinite(anchor.x) || !std::isfinite(anchor.y)) return false;
    advance(now);
    if(count_==capacity) return false;
    instances_[count_++]={recipe,now,anchor,seed,bindings};
    return true;
}
}
