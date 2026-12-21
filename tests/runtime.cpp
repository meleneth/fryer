#include "fryer/runtime.hpp"
#include "fryer/player.hpp"
#include <iostream>
#include <cstdlib>
#include <limits>
#include <source_location>
using namespace fryer;
unsigned checks=0;
void check(bool b, std::source_location where=std::source_location::current()) {
    ++checks;
    if(!b) { std::cerr<<"runtime assertion failed: "<<where.file_name()<<':'<<where.line()<<'\n'; std::exit(1); }
}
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
    check(ease(Ease::in_quad,0.5f)==0.25f);
    check(ease(Ease::in_out_cubic,0.5f)==0.5f);

    const std::array parameters{Parameter{"power",1,0.5f,2}};
    const std::array bound_tracks{
        Track{Kind::scale,0,10,Scalar{1,0,1},1,Ease::linear,{},0},
        Track{Kind::stretch_x,0,10,2,1,Ease::linear,{},0},
        Track{Kind::stretch_y,0,10,0.5f,1,Ease::linear,{},0},
        Track{Kind::rotation,0,10,1,0,Ease::linear,{},0},
        Track{Kind::rise,0,10,30,0,Ease::linear,{},0},
        Track{Kind::glow,0,10,2,0,Ease::linear,{},0},
        Track{Kind::cycle,0,10,0,1,Ease::linear,{},0},
        Track{Kind::flash,0,10,1,0,Ease::linear,{},0}
    };
    Recipe bound{"bound",bound_tracks,parameters};
    Bindings bindings;
    check(sample(bound,0,5).scale==2);
    check(bindings.set(bound,"power",2));
    check(!bindings.set(bound,"power",3));
    check(!bindings.set(bound,"missing",1));
    check(!bindings.set(bound,"power",std::numeric_limits<float>::quiet_NaN()));
    auto f=sample(bound,0,5,{},bindings);
    check(f.scale==3 && f.rotation==1 && f.rise==30);
    check(f.stretch_x==2 && f.stretch_y==0.5f && f.glow==2 && f.tinted);
    f=sample(bound,0,5,{1,true},bindings);
    check(f.scale==1 && f.stretch_x==1 && f.stretch_y==1 && f.rotation==0 && f.rise==0 && !f.tinted);
    check(f.flash==0.25f);
    check(sample(bound,0,5,{0,false},bindings).glow==0);

    Player player;
    check(player.emit(r,10,{100,200},42));
    check(player.emit(bound,15,{300,400},43,bindings));
    check(player.now()==15 && player.size()==2);
    check(!player.advance(14));
    check(!player.emit(r,14,{0,0},2));
    check(!player.emit(r,15,{std::numeric_limits<float>::infinity(),0},2));
    unsigned visits=0;
    player.visit({},[&](const Instance& i,const Frame& frame) {
        if(visits==0) check(i.anchor.x==100 && frame.particle_count==256);
        if(visits==1) check(i.anchor.x==300 && frame.scale==3);
        ++visits;
    });
    check(visits==2);
    check(player.advance(25) && player.size()==1);
    check(player.instances().front().seed==42);
    check(player.advance(30) && player.size()==0);
    for(unsigned i=0;i<Player::capacity;++i) check(player.emit(r,30,{float(i),0},i));
    check(!player.emit(r,30,{0,0},1000));
    check(player.size()==Player::capacity && player.instances().front().seed==0);
    check(player.advance(50) && player.size()==0);
    check(player.emit(r,50,{0,0},123));
    player.clear();
    check(player.size()==0 && player.now()==50);
    check(player.advance(std::numeric_limits<Tick>::max()));
    check(player.emit(r,std::numeric_limits<Tick>::max(),{0,0},42));
    check(player.instances().size()==1);
    std::cout<<"Fryer runtime: "<<checks<<" checks passed\n";
}
