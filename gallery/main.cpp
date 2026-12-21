#include "fryer/shader.hpp"
#include "recipes.hpp"
#include <SDL3/SDL.h>
#include <array>
#include <fstream>
#include <iostream>
#include <iterator>
#include <string>
#include <vector>

namespace {
using namespace fryer;
constexpr std::array<Color,20> colors{{
    {255,57,109,255},{112,255,218,255},{98,255,155,255},{255,183,65,255},
    {57,167,255,255},{255,91,91,255},{105,190,255,255},{255,66,86,255},
    {131,255,195,255},{180,155,255,255},{255,206,97,255},{255,98,103,255},
    {97,234,255,255},{255,105,64,255},{118,252,201,255},{190,103,255,255},
    {94,255,236,255},{255,102,223,255},{255,183,100,255},{164,140,255,255}
}};
constexpr std::array<std::string_view,20> ids{
    "critical_hit","level_up","perfect_pickup","combo_overload","turbo_ignition","big_red_button",
    "shield_break","health_damage","experience_gain","cooldown_ready","rare_loot","floating_damage",
    "dash_afterimage","danger_telegraph","notification","screen_wipe","plasma_aura",
    "chromatic_shockwave","pixel_dissolve","vortex_portal"
};
class Gpu {
public:
    SDL_Window* window=nullptr;
    SDL_GPUDevice* device=nullptr;
    SDL_GPUGraphicsPipeline* scene=nullptr;
    SDL_GPUGraphicsPipeline* post=nullptr;
    SDL_GPUTexture* canvas=nullptr;
    SDL_GPUSampler* sampler=nullptr;
    Uint32 width=0,height=0;
    bool claimed=false;

    ~Gpu() {
        if(device) {
            SDL_WaitForGPUIdle(device);
            if(canvas) SDL_ReleaseGPUTexture(device,canvas);
            if(sampler) SDL_ReleaseGPUSampler(device,sampler);
            if(scene) SDL_ReleaseGPUGraphicsPipeline(device,scene);
            if(post) SDL_ReleaseGPUGraphicsPipeline(device,post);
            if(claimed) SDL_ReleaseWindowFromGPUDevice(device,window);
            SDL_DestroyGPUDevice(device);
        }
        if(window) SDL_DestroyWindow(window);
        SDL_Quit();
    }
    SDL_GPUShader* shader(const char* name, SDL_GPUShaderStage stage, Uint32 uniforms,Uint32 samplers) const {
        const std::string path=std::string(FRYER_SHADER_DIR)+"/"+name;
        std::ifstream in(path,std::ios::binary);
        std::vector<Uint8> data((std::istreambuf_iterator<char>(in)),{});
        if(data.empty()) { std::cerr<<"missing shader: "<<path<<'\n'; return nullptr; }
        SDL_GPUShaderCreateInfo info{};
        info.code_size=data.size(); info.code=data.data(); info.entrypoint="main";
        info.format=SDL_GPU_SHADERFORMAT_SPIRV; info.stage=stage;
        info.num_uniform_buffers=uniforms; info.num_samplers=samplers;
        return SDL_CreateGPUShader(device,&info);
    }
    SDL_GPUGraphicsPipeline* pipeline(const char* frag,SDL_GPUTextureFormat format, Uint32 samplers) const {
        auto* vs=shader("fullscreen.vert.spv",SDL_GPU_SHADERSTAGE_VERTEX,0,0);
        auto* fs=shader(frag,SDL_GPU_SHADERSTAGE_FRAGMENT,1,samplers);
        SDL_GPUGraphicsPipeline* result=nullptr;
        if(vs && fs) {
            SDL_GPUColorTargetDescription target{};
            target.format=format;
            SDL_GPUGraphicsPipelineCreateInfo info{};
            info.vertex_shader=vs; info.fragment_shader=fs;
            info.primitive_type=SDL_GPU_PRIMITIVETYPE_TRIANGLELIST;
            info.rasterizer_state.cull_mode=SDL_GPU_CULLMODE_NONE;
            info.rasterizer_state.fill_mode=SDL_GPU_FILLMODE_FILL;
            info.multisample_state.sample_count=SDL_GPU_SAMPLECOUNT_1;
            info.target_info.color_target_descriptions=&target;
            info.target_info.num_color_targets=1;
            result=SDL_CreateGPUGraphicsPipeline(device,&info);
        }
        if(vs) SDL_ReleaseGPUShader(device,vs);
        if(fs) SDL_ReleaseGPUShader(device,fs);
        return result;
    }
    bool init() {
        if(!SDL_Init(SDL_INIT_VIDEO)) return false;
        window=SDL_CreateWindow("Fryer / GPU gallery",1280,800,SDL_WINDOW_RESIZABLE);
        if(!window) return false;
        device=SDL_CreateGPUDevice(SDL_GPU_SHADERFORMAT_SPIRV,false,"vulkan");
        if(!device) return false;
        claimed=SDL_ClaimWindowForGPUDevice(device,window);
        if(!claimed) return false;
        scene=pipeline("scene.frag.spv",SDL_GPU_TEXTUREFORMAT_R16G16B16A16_FLOAT,0);
        post=pipeline("post.frag.spv",SDL_GetGPUSwapchainTextureFormat(device,window),1);
        SDL_GPUSamplerCreateInfo info{};
        info.min_filter=SDL_GPU_FILTER_LINEAR; info.mag_filter=SDL_GPU_FILTER_LINEAR;
        info.mipmap_mode=SDL_GPU_SAMPLERMIPMAPMODE_NEAREST;
        info.address_mode_u=info.address_mode_v=info.address_mode_w=SDL_GPU_SAMPLERADDRESSMODE_CLAMP_TO_EDGE;
        sampler=SDL_CreateGPUSampler(device,&info);
        return scene && post && sampler;
    }
    bool resize(Uint32 w,Uint32 h) {
        if(canvas && w==width && h==height) return true;
        SDL_GPUTextureCreateInfo info{};
        info.type=SDL_GPU_TEXTURETYPE_2D; info.format=SDL_GPU_TEXTUREFORMAT_R16G16B16A16_FLOAT;
        info.usage=SDL_GPU_TEXTUREUSAGE_COLOR_TARGET|SDL_GPU_TEXTUREUSAGE_SAMPLER;
        info.width=w; info.height=h; info.layer_count_or_depth=1; info.num_levels=1;
        info.sample_count=SDL_GPU_SAMPLECOUNT_1;
        auto* next=SDL_CreateGPUTexture(device,&info);
        if(!next) return false;
        if(canvas) SDL_ReleaseGPUTexture(device,canvas);
        canvas=next; width=w; height=h; return true;
    }
    void draw(SDL_GPUCommandBuffer* cmd,SDL_GPUTexture* target,SDL_GPUGraphicsPipeline* pipeline,
              const ShaderUniforms& values,bool sampled) const {
        SDL_GPUColorTargetInfo info{};
        info.texture=target; info.clear_color={0,0,0,1};
        info.load_op=SDL_GPU_LOADOP_CLEAR; info.store_op=SDL_GPU_STOREOP_STORE;
        auto* pass=SDL_BeginGPURenderPass(cmd,&info,1,nullptr);
        SDL_BindGPUGraphicsPipeline(pass,pipeline);
        if(sampled) {
            SDL_GPUTextureSamplerBinding binding{canvas,sampler};
            SDL_BindGPUFragmentSamplers(pass,0,&binding,1);
        }
        SDL_PushGPUFragmentUniformData(cmd,0,&values,sizeof(values));
        SDL_DrawGPUPrimitives(pass,3,1,0,0);
        SDL_EndGPURenderPass(pass);
    }
    bool frame(const Frame& state,Tick age,Tick length,unsigned selected,Settings settings,bool overview) {
        auto* cmd=SDL_AcquireGPUCommandBuffer(device);
        if(!cmd) return false;
        SDL_GPUTexture* output=nullptr;
        Uint32 w=0,h=0;
        if(!SDL_WaitAndAcquireGPUSwapchainTexture(cmd,window,&output,&w,&h)) {
            SDL_CancelGPUCommandBuffer(cmd); return false;
        }
        if(!output) return SDL_SubmitGPUCommandBuffer(cmd);
        if(!resize(w,h)) { SDL_SubmitGPUCommandBuffer(cmd); return false; }
        const auto values=shader_uniforms(state,age,length,w,h,selected,colors[selected],settings,overview);
        draw(cmd,canvas,scene,values,false);
        draw(cmd,output,post,values,true);
        return SDL_SubmitGPUCommandBuffer(cmd);
    }
};
}
int main() {
    using namespace fryer;
    if(generated::recipes.size()!=ids.size()) {std::cerr<<"gallery catalog size mismatch\n";return 1;}
    for(unsigned i=0;i<ids.size();++i) if(generated::recipes[i].name!=ids[i]) {
        std::cerr<<"gallery recipe mismatch: "<<ids[i]<<'\n'; return 1;
    }
    Gpu gpu;
    if(!gpu.init()) { std::cerr<<"GPU gallery: "<<SDL_GetError()<<'\n'; return 1; }
    unsigned selected=0;
    std::uint32_t seed=1;
    Settings settings;
    float power=1;
    bool running=true,overview=true,autoplay=true;
    Tick began=0;
    const auto start=SDL_GetTicks();
    auto now=[&] { return (SDL_GetTicks()-start)*tick_hz/1000; };
    auto title=[&] {
        std::string value="Fryer / "+std::to_string(selected+1)+"/"+std::to_string(ids.size())+" "+std::string(ids[selected])+
            " | Heat "+std::to_string(settings.heat).substr(0,4)+" Power "+std::to_string(power).substr(0,4)+
            (overview?" | Click a tile":" | G: overview")+
            (settings.reduced_motion?" | Reduced motion":"")+" | Arrows: select / Space: replay / A: auto / R: motion / W,S: power";
        SDL_SetWindowTitle(gpu.window,value.c_str());
    };
    auto trigger=[&] {began=now();++seed;};
    auto tile=[&](float xpos,float ypos) {
        int w=1,h=1;SDL_GetWindowSize(gpu.window,&w,&h);
        unsigned x=static_cast<unsigned>(std::clamp(xpos/std::max(1,w)*5.f,0.f,4.999f));
        unsigned y=static_cast<unsigned>(std::clamp(ypos/std::max(1,h)*4.f,0.f,3.999f));
        return y*5+x;
    };
    title();
    while(running) {
        SDL_Event e;
        while(SDL_PollEvent(&e)) {
            if(e.type==SDL_EVENT_QUIT) running=false;
            if(overview && e.type==SDL_EVENT_MOUSE_MOTION) {
                auto hover=tile(e.motion.x,e.motion.y);
                if(hover!=selected) {selected=hover;title();}
            }
            if(e.type==SDL_EVENT_MOUSE_BUTTON_DOWN && e.button.button==SDL_BUTTON_LEFT) {
                if(overview) {
                    selected=tile(e.button.x,e.button.y);overview=false;title();
                }
                trigger();
            }
            if(e.type==SDL_EVENT_KEY_DOWN && !e.key.repeat) {
                switch(e.key.key) {
                case SDLK_ESCAPE: running=false; break;
                case SDLK_LEFT: selected=(selected+ids.size()-1)%ids.size();overview=false;trigger();break;
                case SDLK_RIGHT: selected=(selected+1)%ids.size();overview=false;trigger();break;
                case SDLK_SPACE: overview=false;trigger();break;
                case SDLK_G: overview=!overview;trigger();break;
                case SDLK_A: autoplay=!autoplay;break;
                case SDLK_R: settings.reduced_motion=!settings.reduced_motion;break;
                case SDLK_UP: settings.heat=std::min(2.f,settings.heat+.25f);break;
                case SDLK_DOWN: settings.heat=std::max(0.f,settings.heat-.25f);break;
                case SDLK_W: power=std::min(2.f,power+.25f);trigger();break;
                case SDLK_S: power=std::max(.5f,power-.25f);trigger();break;
                default: break;
                }
                title();
            }
        }
        const auto recipe=generated::recipes[selected];
        const auto length=duration(recipe);
        auto age=now()-began;
        if(autoplay && !overview && age>length+30) {trigger();age=0;}
        Bindings bindings; bindings.set(recipe,"power",power);
        auto state=sample(recipe,age,seed,settings,bindings);
        if(overview) age=now()%1200;
        if(!gpu.frame(state,age,overview?1200:length,selected,settings,overview)) {
            std::cerr<<"GPU frame: "<<SDL_GetError()<<'\n';return 1;
        }
    }
}
