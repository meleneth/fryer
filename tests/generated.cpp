#include "fryer/player.hpp"
#include "recipes.hpp"
#include "../gallery/catalog.hpp"
#include <cstdlib>
#include <iostream>
using namespace fryer;
void require(bool value) { if(!value) std::exit(1); }
int main() {
    require(generated::recipes.size()==100);
    for(unsigned i=0;i<gallery::ids.size();++i) require(gallery::ids[i]==generated::recipes[i].name);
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
    const auto last=generated::recipes[24];
    require(last.name=="gravity_burst");
    require(sample(last,10,77).ring_count>0);
    require(sample(last,75,77).particle_count>0);
    Player player;
    for(unsigned p=0;p<gallery::page_count;++p) {
        const Tick time=p*1000;
        for(unsigned i=gallery::first(p);i<gallery::first(p)+gallery::page_size;++i) require(player.emit(generated::recipes[i],time,{100,200},77));
        require(player.size()==gallery::page_size);
        require(player.advance(time+1000) && player.size()==0);
    }
    std::cout<<"Generated recipes: C++ integration checks passed\n";
}
