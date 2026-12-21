#include "fryer/player.hpp"
#include "recipes.hpp"
#include <cstdlib>
#include <iostream>
using namespace fryer;
void require(bool value) { if(!value) std::exit(1); }
int main() {
    require(generated::recipes.size()==20);
    for(auto r:generated::recipes) {
        require(duration(r)>0);
        require(r.tracks.size()<=64 && r.parameters.size()<=max_parameters);
        require(sample(r,duration(r),1).particle_count==0);
    }
    auto recipe=generated::recipes.front();
    require(recipe.name=="critical_hit");
    Bindings high;
    require(high.set(recipe,"power",2));
    auto weak=sample(recipe,1,77);
    auto strong=sample(recipe,1,77,{},high);
    require(weak.shake.x!=strong.shake.x);
    require(weak.ring_count==strong.ring_count && strong.rings[0].radius>weak.rings[0].radius);
    Player player;
    for(auto r:generated::recipes) require(player.emit(r,0,{100,200},77));
    require(player.size()==20);
    require(player.advance(1000) && player.size()==0);
    std::cout<<"Generated recipes: C++ integration checks passed\n";
}
