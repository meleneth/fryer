#include "fryer/runtime.hpp"
#include <iostream>
#include <cstdlib>
using namespace fryer;
void check(bool b) { if(!b) { std::cerr<<"runtime assertion failed\n"; std::exit(1); } }
int main() {
    const std::array tracks{
        Track{Kind::scale, 3, 10, 2, 1, Ease::linear, {}, 0},
        Track{Kind::burst, 0, 20, 0, 100, Ease::out_quad, {255,0,0,255}, 200},
        Track{Kind::burst, 0, 20, 0, 100, Ease::out_quad, {0,255,0,255}, 200},
        Track{Kind::shake, 0, 20, 5, 0, Ease::linear, {}, 0}
    };
    Recipe r{"test",tracks};
    check(duration(r)==20);
    check(sample(r,2,42).scale==1);
    check(sample(r,3,42).scale==2);
    check(sample(r,13,42).scale==1);
    auto a=sample(r,7,42), b=sample(r,7,42), c=sample(r,7,43);
    check(a.particle_count==256 && a.particles[0].offset.x==b.particles[0].offset.x);
    check(a.particles[0].offset.x!=c.particles[0].offset.x);
    check(a.shake.x==b.shake.x);
    check(sample(r,7,42,{0,false}).particle_count==0);
    check(sample(r,7,42,{1,true}).particle_count==0);
    check(sample(r,7,42,{1,true}).scale==1);
    check(sample(r,20,42).particle_count==0);
    check(ease(Ease::out_back,0)==0 && ease(Ease::out_back,1)==1);
    std::cout<<"Fryer runtime: all checks passed\n";
}
