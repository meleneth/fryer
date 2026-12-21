#include "fryer/runtime.hpp"
#include "fryer/player.hpp"
#include "fryer/shader.hpp"
#include "../gallery/catalog.hpp"
#include "fryer/meter.hpp"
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
    check(gallery::ids.size()==100);
    for(unsigned page=0;page<gallery::page_count;++page){
        check(gallery::first(page)==page*25);
        for(unsigned y=0;y<gallery::rows;++y) for(unsigned x=0;x<gallery::columns;++x){
            const auto index=gallery::tile(page,x,y);
            check(gallery::page(index)==page);
            check(index==page*25+y*5+x);
        }
    }
    check(gallery::tile(3,99,99)==99);
    check(gallery::first(4)==0);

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

    const std::array shader_tracks{
        Track{Kind::fill,0,20,0,1,Ease::linear,{},0},
        Track{Kind::opacity,0,20,1,0,Ease::linear,{},0},
        Track{Kind::trail,0,20,400,0,Ease::linear,{},0},
        Track{Kind::distortion,0,20,1,0,Ease::linear,{},0},
        Track{Kind::chromatic,0,20,2,0,Ease::linear,{},0},
        Track{Kind::dissolve,0,20,0,1,Ease::linear,{},0},
        Track{Kind::counter,0,20,0,840,Ease::linear,{},0}
    };
    Recipe shader_recipe{"shader",shader_tracks};
    auto material=sample(shader_recipe,10,1);
    check(material.fill_set && material.fill==.5f && material.opacity==.5f);
    check(material.value_set && material.value==420);
    check(material.trail==200 && material.distortion==.5f && material.chromatic==1 && material.dissolve==.5f);
    auto still=sample(shader_recipe,10,1,{1,true});
    check(still.trail==0 && still.distortion==0 && still.chromatic==0 && still.dissolve==0);
    check(still.fill==.5f && still.opacity==.5f);
    auto initial=sample(shader_recipe,0,1);
    check(initial.trail==320 && initial.chromatic==1);
    auto uniforms=shader_uniforms(material,10,20,1280,720,17,{255,128,0,255},{1,false});
    check(uniforms.viewport[0]==1280 && uniforms.viewport[1]==720 && uniforms.viewport[3]==.5f);
    check(uniforms.appearance[0]==.5f && uniforms.appearance[1]==.5f);
    check(uniforms.post[0]==.5f && uniforms.post[3]==200.f/320.f);
    check(uniforms.motion[3]==420);
    check(uniforms.control[0]==17 && uniforms.color[0]==1 && uniforms.color[2]==0);
    auto invalid_view=shader_uniforms(still,100,20,0,0,18,{0,0,0,255},{2,true},true);
    check(invalid_view.viewport[0]==1 && invalid_view.viewport[1]==1 &&
          invalid_view.viewport[2]==0 && invalid_view.viewport[3]==1);
    check(invalid_view.control[2]==1 && invalid_view.control[3]==1);
    check(shader_uniforms(still,0,0,1,1,0,{0,0,0,255},{}).viewport[3]==0);

    const std::array juicy_tracks{
        Track{Kind::ring,0,100,16,240,Ease::out_quad,{255,100,20,255},0},
        Track{Kind::shards,0,100,10,200,Ease::out_quad,{0,180,255,255},80},
        Track{Kind::confetti,0,100,10,200,Ease::out_quad,{255,180,0,255},80},
        Track{Kind::streaks,0,100,10,200,Ease::out_quad,{255,0,200,255},80}
    };
    const Recipe juicy{"juicy",juicy_tracks};
    const auto juice=sample(juicy,40,123);
    check(juice.ring_count==1 && juice.particle_count==240);
    check(juice.particles[0].shape==ParticleShape::shard);
    check(juice.particles[80].shape==ParticleShape::confetti);
    check(juice.particles[160].shape==ParticleShape::streak);
    check(juice.particles[160].aspect>=5);
    check(juice.particles[80].offset.y!=sample(juicy,80,123).particles[80].offset.y);
    check(sample(juicy,40,123).particles[0].rotation==juice.particles[0].rotation);
    check(effect_count(juice)==241);
    EffectBatch batch;
    unsigned packed=0;
    for(unsigned i=0;i<effect_count(juice);i+=gpu_batch_capacity) {
        packed+=pack_effect_batch(juice,i,16.f/9.f,batch);
        if(i==0) {
            check(batch.instances[0].style[0]==0);
            check(batch.instances[1].style[0]==static_cast<float>(ParticleShape::shard));
            check(batch.instances[1].color[2]==1);
        }
    }
    check(packed==effect_count(juice));
    check(pack_effect_batch(juice,241,1,batch)==0);
    check(pack_effect_batch(juice,0,1,batch,{42,-18})==64);
    check(batch.instances[0].geometry[0]==42 && batch.instances[0].geometry[1]==-18);
    check(effect_count(sample(juicy,40,123,{1,true}))==0);
    check(effect_count(sample(juicy,100,123))==0);
    check(ease(Ease::out_elastic,0)==0 && ease(Ease::out_elastic,1)==1);
    check(ease(Ease::out_elastic,.15f)>1);
    check(ease(Ease::out_bounce,0)==0 && ease(Ease::out_bounce,1)==1);

    const std::array meter_params{Parameter{"previous",1,0,1},Parameter{"current",1,0,1}};
    const std::array meter_tracks{Track{Kind::fill,0,40,Scalar{0,0,1},Scalar{0,1,1},Ease::linear,{},0}};
    const Recipe meter_recipe{"meter",meter_tracks,meter_params};
    Meter meter;
    meter.update(1,0,meter_recipe,meter_recipe);
    meter.update(.5f,10,meter_recipe,meter_recipe);
    check(meter.frame(10).fill==.5f && meter.frame(10).trail==1.f);
    check(meter.frame(30).trail==.75f);
    meter.update(.25f,30,meter_recipe,meter_recipe);
    check(meter.frame(30).trail==.75f);
    check(meter.frame(70).trail==.25f);
    meter.update(.8f,80,meter_recipe,meter_recipe);
    check(meter.frame(80).fill==.8f && meter.frame(80).trail==.25f);
    meter.update(.2f,0,meter_recipe,meter_recipe);
    check(meter.frame(0).fill==.2f && meter.frame(0).trail==.2f);
    auto label_uniforms=shader_uniforms({},0,1,100,100,0,{}, {});
    shader_label(label_uniforms,"health_damage",true,false);
    check(label_uniforms.label_style[0]==13 && (label_uniforms.label[0]&255U)=='h');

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
