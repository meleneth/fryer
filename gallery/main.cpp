#include "fryer/runtime.hpp"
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
void color(SDL_Renderer* r, Color c, float alpha=1) {
    SDL_SetRenderDrawColor(r,c.r,c.g,c.b,static_cast<Uint8>(std::clamp(alpha,0.f,1.f)*c.a));
}
void line(SDL_Renderer* r,float x,float y,float xx,float yy) { SDL_RenderLine(r,x,y,xx,yy); }
void ring(SDL_Renderer* r,Point center,float radius,Color c,float alpha) {
    color(r,c,alpha);
    for (unsigned i=0;i<72;++i) {
        float a=2*pi*static_cast<float>(i)/72, b=2*pi*static_cast<float>(i+1)/72;
        line(r,center.x+radius*std::cos(a),center.y+radius*std::sin(a),
             center.x+radius*std::cos(b),center.y+radius*std::sin(b));
    }
}
void label(SDL_Renderer* r,float x,float y,const std::string& s,Color c={200,218,240,255}) {
    color(r,c); SDL_RenderDebugText(r,x,y,s.c_str());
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
void draw_mesh(SDL_Renderer* r,const std::vector<Point>& mesh,Point center,float size,Color c,float alpha) {
    std::vector<SDL_Vertex> vertices;
    vertices.reserve(mesh.size());
    for(auto p:mesh) vertices.push_back({{center.x+p.x*size,center.y+p.y*size},
        {c.r/255.f,c.g/255.f,c.b/255.f,alpha*c.a/255.f},{0,0}});
    SDL_RenderGeometry(r,nullptr,vertices.data(),static_cast<int>(vertices.size()),nullptr,0);
}
}
int main() {
    if(!SDL_Init(SDL_INIT_VIDEO)) { std::cerr<<SDL_GetError()<<'\n'; return 1; }
    SDL_Window* window=nullptr; SDL_Renderer* renderer=nullptr;
    if(!SDL_CreateWindowAndRenderer("FRYER / Effect gallery",1280,800,SDL_WINDOW_RESIZABLE,&window,&renderer)) {
        std::cerr<<SDL_GetError()<<'\n'; SDL_Quit(); return 1;
    }
    SDL_SetRenderLogicalPresentation(renderer,1280,800,SDL_LOGICAL_PRESENTATION_LETTERBOX);
    SDL_SetRenderDrawBlendMode(renderer,SDL_BLENDMODE_BLEND);
    SDL_SetRenderVSync(renderer,1);
    const auto mesh=spark_mesh();
    unsigned selected=0; std::uint32_t seed=1; Settings settings;
    Uint64 start=SDL_GetTicks();
    bool running=true, autoplay=true;
    auto trigger=[&] { start=SDL_GetTicks(); ++seed; };
    while(running) {
        SDL_Event e;
        while(SDL_PollEvent(&e)) {
            if(e.type==SDL_EVENT_QUIT) running=false;
            if(e.type==SDL_EVENT_KEY_DOWN && !e.key.repeat) {
                switch(e.key.key) {
                case SDLK_ESCAPE: running=false; break;
                case SDLK_LEFT: selected=(selected+generated::recipes.size()-1)%generated::recipes.size(); trigger(); break;
                case SDLK_RIGHT: selected=(selected+1)%generated::recipes.size(); trigger(); break;
                case SDLK_SPACE: trigger(); break;
                case SDLK_A: autoplay=!autoplay; break;
                case SDLK_R: settings.reduced_motion=!settings.reduced_motion; break;
                case SDLK_UP: settings.heat=std::min(2.f,settings.heat+0.25f); break;
                case SDLK_DOWN: settings.heat=std::max(0.f,settings.heat-0.25f); break;
                default: break;
                }
            }
        }
        auto age=(SDL_GetTicks()-start)*tick_hz/1000;
        const auto recipe=generated::recipes[selected];
        if(autoplay && age>duration(recipe)+45) { trigger(); age=0; }
        const auto f=sample(recipe,age,seed,settings);
        color(renderer,{12,15,26,255}); SDL_RenderClear(renderer);
        for(int x=40;x<1280;x+=40) { color(renderer,{27,35,51,255}); line(renderer,x,95,x,700); }
        for(int y=100;y<700;y+=40) { color(renderer,{27,35,51,255}); line(renderer,0,y,1280,y); }
        label(renderer,32,28,"F R Y E R   /   EFFECT  GALLERY",{255,154,74,255});
        label(renderer,32,52,"LEFT / RIGHT: recipe    SPACE: trigger    A: autoplay    UP / DOWN: heat    R: reduced motion");
        constexpr Point center{640,390};
        for(unsigned i=0;i<f.ring_count;++i) {
            auto a=f.rings[i]; ring(renderer,center,a.radius,a.color,a.alpha);
            ring(renderer,center,a.radius+3,a.color,a.alpha*0.4f);
        }
        for(unsigned i=0;i<f.particle_count;++i) {
            auto a=f.particles[i]; Point p{center.x+a.offset.x,center.y+a.offset.y};
            draw_mesh(renderer,mesh,p,a.size*2.5f,a.color,a.alpha*0.12f);
            draw_mesh(renderer,mesh,p,a.size,a.color,a.alpha);
        }
        Point target{center.x+f.shake.x,center.y+f.shake.y};
        Color tint{static_cast<unsigned char>(std::lerp(float(f.tint.r),255.f,f.flash)),
                   static_cast<unsigned char>(std::lerp(float(f.tint.g),255.f,f.flash)),
                   static_cast<unsigned char>(std::lerp(float(f.tint.b),255.f,f.flash)),255};
        draw_mesh(renderer,mesh,target,48*f.scale,tint,0.12f);
        draw_mesh(renderer,mesh,target,27*f.scale,tint,1);
        label(renderer,32,718,std::string(recipe.name)+"   HEAT "+std::to_string(settings.heat).substr(0,4)+
              "   PARTICLES "+std::to_string(f.particle_count)+"   "+(settings.reduced_motion?"REDUCED MOTION":"FULL MOTION")+
              "   "+(autoplay?"AUTO":"MANUAL"));
#ifdef FRYER_MANYFOLD
        label(renderer,32,748,"SPARK MESH: MANYFOLD / EMBEDDED COOKED BUNDLE");
#else
        label(renderer,32,748,"SPARK MESH: BUILT-IN FALLBACK");
#endif
        SDL_RenderPresent(renderer);
    }
    SDL_DestroyRenderer(renderer); SDL_DestroyWindow(window); SDL_Quit();
}
