#include "fryer/player.hpp"
#include "recipes.hpp"
#include <SDL3/SDL.h>
#include <array>
#include <cmath>
#include <cstring>
#include <iostream>
#include <numbers>
#include <string>
#include <stdexcept>
#include <vector>
#ifdef FRYER_MANYFOLD
#include "fryer_assets/index.hpp"
#include "fryer_asset_bytes.hpp"
#endif

namespace {
using namespace fryer;
constexpr float pi=std::numbers::pi_v<float>;
constexpr Point center{640,400};
struct Profile { std::string_view id,title,description; Color color; };
constexpr std::array profiles{
    Profile{"critical_hit","CRITICAL HIT","Heavy recoil / impact waves / secondary spark burst",{255,57,109,255}},
    Profile{"level_up","LEVEL UP","Staggered fireworks / chromatic badge / rising motion",{112,255,218,255}},
    Profile{"perfect_pickup","PERFECT PICKUP","Rubber bounce / spinning collectible / mint sparks",{98,255,155,255}},
    Profile{"combo_overload","COMBO OVERLOAD","Parameterized intensity / squash and stretch / stacked hits",{255,183,65,255}},
    Profile{"turbo_ignition","TURBO IGNITION","Anticipation / asymmetric stretch / blue plasma ignition",{57,167,255,255}},
    Profile{"big_red_button","BIG RED BUTTON","Press down / elastic rebound / delayed celebration",{255,91,91,255}}
};
const Profile& profile(std::string_view id) {
    for(const auto& p:profiles) if(p.id==id) return p;
    return profiles.front();
}
void color(SDL_Renderer* r, Color c, float alpha=1) {
    SDL_SetRenderDrawColor(r,c.r,c.g,c.b,static_cast<Uint8>(std::clamp(alpha,0.f,1.f)*c.a));
}
void line(SDL_Renderer* r,float x,float y,float xx,float yy) { SDL_RenderLine(r,x,y,xx,yy); }
void rect(SDL_Renderer* r,float x,float y,float w,float h,Color c,float alpha=1) {
    color(r,c,alpha); SDL_FRect area{x,y,w,h}; SDL_RenderFillRect(r,&area);
}
void ring(SDL_Renderer* r,Point c,float radius,Color tint,float alpha) {
    color(r,tint,alpha);
    for (unsigned i=0;i<64;++i) {
        float a=2*pi*static_cast<float>(i)/64, b=2*pi*static_cast<float>(i+1)/64;
        line(r,c.x+radius*std::cos(a),c.y+radius*std::sin(a),
             c.x+radius*std::cos(b),c.y+radius*std::sin(b));
    }
}
void label(SDL_Renderer* r,float x,float y,const std::string& s,Color c={200,218,240,255}) {
    color(r,c); SDL_RenderDebugText(r,x,y,s.c_str());
}
void centered(SDL_Renderer* r,Point c,const std::string& s,Color tint={200,218,240,255}) {
    label(r,c.x-4*static_cast<float>(s.size()),c.y-4,s,tint);
}
std::vector<Point> spark_mesh() {
#ifdef FRYER_MANYFOLD
    namespace g=manyfold::generated::fryer_assets;
    manyfold::Bundle bundle(std::as_bytes(std::span(fryer_asset_bytes)),g::index,g::manifest);
    const auto bytes=bundle.resolve(g::mesh::id_spark).bytes();
    if(bytes.empty() || bytes.size()%96!=0) throw std::runtime_error("invalid cooked spark mesh");
    std::vector<Point> points;
    for(std::size_t i=0;i<bytes.size();i+=32) {
        Point p{};
        std::memcpy(&p.x,bytes.data()+i,4);
        std::memcpy(&p.y,bytes.data()+i+4,4);
        points.push_back(p);
    }
    return points;
#else
    return {{0,-1},{0.6f,0},{0,1},{0,-1},{0,1},{-0.6f,0}};
#endif
}
class MeshBatch {
public:
    void append(std::span<const Point> mesh,Point center,float sx,float sy,float angle,Color c,float alpha) {
        const float co=std::cos(angle),si=std::sin(angle);
        for(auto p:mesh) {
            const float x=p.x*sx,y=p.y*sy;
            vertices_.push_back({{center.x+x*co-y*si,center.y+x*si+y*co},
                {c.r/255.f,c.g/255.f,c.b/255.f,std::clamp(alpha,0.f,1.f)*c.a/255.f},{0,0}});
        }
    }
    void flush(SDL_Renderer* r) {
        if(!vertices_.empty()) SDL_RenderGeometry(r,nullptr,vertices_.data(),static_cast<int>(vertices_.size()),nullptr,0);
        vertices_.clear();
    }
private:
    std::vector<SDL_Vertex> vertices_;
};
std::vector<Point> polygon(unsigned sides) {
    std::vector<Point> out;
    for(unsigned i=0;i<sides;++i) {
        const float a=2*pi*i/sides-pi/2,b=2*pi*(i+1)/sides-pi/2;
        out.insert(out.end(),{{0,0},{std::cos(a),std::sin(a)},{std::cos(b),std::sin(b)}});
    }
    return out;
}
struct Shapes {
    std::vector<Point> diamond, hex=polygon(6), oct=polygon(8);
    std::array<Point,6> slab{{{-1,-1},{1,-1},{1,1},{-1,-1},{1,1},{-1,1}}};
    std::array<Point,6> jet{{{-1,-0.7f},{1,0},{-1,0.7f},{-1,-0.7f},{-0.5f,0},{-1,0.7f}}};
    std::span<const Point> target(std::string_view id) const {
        if(id=="critical_hit") return hex;
        if(id=="level_up") return oct;
        if(id=="turbo_ignition") return jet;
        if(id=="combo_overload" || id=="big_red_button") return slab;
        return diamond;
    }
};
Color flashed(Color base,float flash) {
    return {static_cast<unsigned char>(std::lerp(float(base.r),255.f,flash)),
            static_cast<unsigned char>(std::lerp(float(base.g),255.f,flash)),
            static_cast<unsigned char>(std::lerp(float(base.b),255.f,flash)),255};
}
struct Caption { Point position; std::string text; Color tint; };
void draw_effect(SDL_Renderer* renderer,MeshBatch& batch,const Shapes& shapes,const Profile& p,Point anchor,
                 const Frame& f,std::vector<Caption>& captions) {
    for(unsigned i=0;i<f.ring_count;++i) {
        const auto& a=f.rings[i];
        ring(renderer,anchor,a.radius,a.color,a.alpha);
        ring(renderer,anchor,a.radius+3,a.color,a.alpha*0.38f);
    }
    for(unsigned i=0;i<f.particle_count;++i) {
        const auto& a=f.particles[i];
        const Point pos{anchor.x+a.offset.x,anchor.y+a.offset.y};
        const float angle=std::atan2(a.offset.y,a.offset.x)+pi/2;
        batch.append(shapes.diamond,pos,a.size*2.8f,a.size*4.2f,angle,a.color,a.alpha*0.11f);
        batch.append(shapes.diamond,pos,a.size,a.size*1.8f,angle,a.color,a.alpha);
    }
    Point target{anchor.x+f.shake.x,anchor.y+f.shake.y-f.rise};
    const auto tint=flashed(f.tinted?f.tint:p.color,f.flash);
    const bool wide=p.id=="big_red_button" || p.id=="combo_overload" || p.id=="turbo_ignition";
    float sx=(wide?88.f:43.f)*f.scale*f.stretch_x,sy=(wide?29.f:43.f)*f.scale*f.stretch_y;
    auto shape=shapes.target(p.id);
    for(int layer=3;layer>0;--layer) {
        const float expansion=1+0.25f*layer+0.15f*f.glow;
        batch.append(shape,target,sx*expansion,sy*expansion,f.rotation,tint,(0.025f+0.04f*f.glow)/layer);
    }
    batch.append(shape,target,sx,sy,f.rotation,tint,0.95f);
    batch.append(shape,target,sx*0.74f,sy*0.68f,f.rotation,{15,20,34,255},0.83f);
    captions.push_back({target,std::string(p.title),tint});
}
}
int main() {
    if(!SDL_Init(SDL_INIT_VIDEO)) { std::cerr<<SDL_GetError()<<'\n'; return 1; }
    SDL_Window* window=nullptr; SDL_Renderer* renderer=nullptr;
    if(!SDL_CreateWindowAndRenderer("FRYER / Effect laboratory",1280,800,SDL_WINDOW_RESIZABLE,&window,&renderer)) {
        std::cerr<<SDL_GetError()<<'\n'; SDL_Quit(); return 1;
    }
    SDL_SetRenderLogicalPresentation(renderer,1280,800,SDL_LOGICAL_PRESENTATION_LETTERBOX);
    SDL_SetRenderDrawBlendMode(renderer,SDL_BLENDMODE_BLEND);
    SDL_SetRenderVSync(renderer,1);
    Shapes shapes; shapes.diamond=spark_mesh();
    MeshBatch batch;
    std::vector<Caption> captions;
    Player player;
    unsigned selected=0, combo=0, rejected=0;
    std::uint32_t seed=1;
    Settings settings;
    float power=1;
    Tick last_trigger=0;
    const Uint64 start=SDL_GetTicks();
    auto now=[&] { return (SDL_GetTicks()-start)*tick_hz/1000; };
    bool running=true, autoplay=true;
    auto trigger=[&](Point pos) {
        const auto recipe=generated::recipes[selected];
        Bindings bindings;
        bindings.set(recipe,"power",power);
        const auto t=now();
        if(player.emit(recipe,t,pos,++seed,bindings)) { last_trigger=t; ++combo; }
        else ++rejected;
    };
    trigger(center);
    while(running) {
        SDL_Event e;
        while(SDL_PollEvent(&e)) {
            if(e.type==SDL_EVENT_QUIT) running=false;
            if(e.type==SDL_EVENT_MOUSE_BUTTON_DOWN && e.button.button==SDL_BUTTON_LEFT) {
                SDL_ConvertEventToRenderCoordinates(renderer,&e);
                const Point p{e.button.x,e.button.y};
                if(p.y>=160 && p.y<630 && p.x>20 && p.x<1260) trigger(p);
            }
            if(e.type==SDL_EVENT_KEY_DOWN && !e.key.repeat) {
                switch(e.key.key) {
                case SDLK_ESCAPE: running=false; break;
                case SDLK_LEFT: selected=(selected+generated::recipes.size()-1)%generated::recipes.size(); trigger(center); break;
                case SDLK_RIGHT: selected=(selected+1)%generated::recipes.size(); trigger(center); break;
                case SDLK_SPACE: trigger(center); break;
                case SDLK_A: autoplay=!autoplay; break;
                case SDLK_R: settings.reduced_motion=!settings.reduced_motion; break;
                case SDLK_UP: settings.heat=std::min(2.f,settings.heat+0.25f); break;
                case SDLK_DOWN: settings.heat=std::max(0.f,settings.heat-0.25f); break;
                case SDLK_W: power=std::min(2.f,power+0.25f); break;
                case SDLK_S: power=std::max(0.5f,power-0.25f); break;
                case SDLK_C: player.clear(); combo=0; autoplay=false; break;
                default: break;
                }
            }
        }
        const auto age=now();
        player.advance(age);
        if(autoplay && age-last_trigger>=duration(generated::recipes[selected])+30) trigger(center);
        const auto& chosen=profile(generated::recipes[selected].name);
        color(renderer,{9,13,24,255}); SDL_RenderClear(renderer);
        for(int x=40;x<1280;x+=40) { color(renderer,{22,30,45,255}); line(renderer,x,150,x,640); }
        for(int y=160;y<640;y+=40) { color(renderer,{22,30,45,255}); line(renderer,0,y,1280,y); }
        rect(renderer,0,0,1280,150,{16,23,38,255});
        label(renderer,32,18,"F R Y E R  /  EFFECT LABORATORY",{255,154,74,255});
        label(renderer,32,44,"LEFT / RIGHT: recipe   SPACE or click: emit   A: autoplay   C: clear   R: reduced motion");
        label(renderer,32,65,"UP / DOWN: heat   W / S: recipe power");
        for(unsigned i=0;i<profiles.size();++i) {
            const auto& p=profiles[i];
            float x=25+205.f*i;
            rect(renderer,x,91,197,46,p.id==chosen.id?p.color:Color{35,46,65,255},p.id==chosen.id?0.85f:1.f);
            centered(renderer,{x+98,114},std::string(p.title),p.id==chosen.id?Color{8,14,24,255}:p.color);
        }
        ring(renderer,center,95,chosen.color,0.17f);
        ring(renderer,center,101,chosen.color,0.08f);
        captions.clear();
        if(player.size()==0) draw_effect(renderer,batch,shapes,chosen,center,Frame{},captions);
        unsigned particles=0;
        player.visit(settings,[&](const Instance& i,const Frame& f) {
            particles+=f.particle_count;
            draw_effect(renderer,batch,shapes,profile(i.recipe.name),i.anchor,f,captions);
        });
        batch.flush(renderer);
        for(const auto& c:captions) centered(renderer,c.position,c.text,c.tint);
        rect(renderer,0,640,1280,160,{16,23,38,255});
        label(renderer,32,658,std::string(chosen.title),chosen.color);
        label(renderer,32,677,std::string(chosen.description));
        label(renderer,32,704,"HEAT");
        rect(renderer,88,703,160,9,{45,58,80,255}); rect(renderer,88,703,80*settings.heat,9,chosen.color);
        label(renderer,280,704,"POWER");
        rect(renderer,344,703,160,9,{45,58,80,255}); rect(renderer,344,703,80*power,9,chosen.color);
        label(renderer,542,704,"EMITS "+std::to_string(combo)+"   ACTIVE "+std::to_string(player.size())+
              "/"+std::to_string(Player::capacity)+"   PARTICLES "+std::to_string(particles)+"   REJECTED "+std::to_string(rejected));
        label(renderer,32,732,std::string(settings.reduced_motion?"REDUCED MOTION":"FULL MOTION")+"   "+(autoplay?"AUTO":"MANUAL"));
#ifdef FRYER_MANYFOLD
        label(renderer,32,754,"SPARK MESH: MANYFOLD / EMBEDDED COOKED BUNDLE");
#else
        label(renderer,32,754,"SPARK MESH: BUILT-IN FALLBACK");
#endif
        SDL_RenderPresent(renderer);
    }
    SDL_DestroyRenderer(renderer); SDL_DestroyWindow(window); SDL_Quit();
}
