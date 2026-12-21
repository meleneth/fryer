#include "fryer/shader.hpp"
#include "recipes.hpp"
#include "catalog.hpp"
#include <SDL3/SDL.h>
#include <array>
#include <fstream>
#include <iostream>
#include <iterator>
#include <string>
#include <vector>

namespace {
using namespace fryer;
using namespace fryer::gallery;
constexpr unsigned gallery_columns=columns,gallery_rows=rows;
class Gpu {
public:
    SDL_Window* window=nullptr;
    SDL_GPUDevice* device=nullptr;
    std::array<SDL_GPUGraphicsPipeline*,page_count> scenes{};
    SDL_GPUGraphicsPipeline* post=nullptr;
    SDL_GPUGraphicsPipeline* effects=nullptr;
    SDL_GPUTexture* canvas=nullptr;
    SDL_GPUSampler* sampler=nullptr;
    Uint32 width=0,height=0;
    bool claimed=false;

    ~Gpu() {
        if(device) {
            SDL_WaitForGPUIdle(device);
            if(canvas) SDL_ReleaseGPUTexture(device,canvas);
            if(sampler) SDL_ReleaseGPUSampler(device,sampler);
            for(auto* scene:scenes) if(scene) SDL_ReleaseGPUGraphicsPipeline(device,scene);
            if(post) SDL_ReleaseGPUGraphicsPipeline(device,post);
            if(effects) SDL_ReleaseGPUGraphicsPipeline(device,effects);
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
    SDL_GPUGraphicsPipeline* pipeline(const char* frag,SDL_GPUTextureFormat format, Uint32 samplers,bool overlay=false) const {
        auto* vs=shader(overlay?"effect.vert.spv":"fullscreen.vert.spv",SDL_GPU_SHADERSTAGE_VERTEX,overlay?1:0,0);
        auto* fs=shader(frag,SDL_GPU_SHADERSTAGE_FRAGMENT,overlay?0:1,samplers);
        SDL_GPUGraphicsPipeline* result=nullptr;
        if(vs && fs) {
            SDL_GPUColorTargetDescription target{};
            target.format=format;
            if(overlay) {
                auto& blend=target.blend_state;
                blend.enable_blend=true;
                blend.src_color_blendfactor=SDL_GPU_BLENDFACTOR_ONE;
                blend.dst_color_blendfactor=SDL_GPU_BLENDFACTOR_ONE;
                blend.color_blend_op=SDL_GPU_BLENDOP_ADD;
                blend.src_alpha_blendfactor=SDL_GPU_BLENDFACTOR_ZERO;
                blend.dst_alpha_blendfactor=SDL_GPU_BLENDFACTOR_ONE;
                blend.alpha_blend_op=SDL_GPU_BLENDOP_ADD;
            }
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
        constexpr std::array shader_names{"scene.frag.spv","materials.frag.spv","interface.frag.spv","spectacle.frag.spv"};
        for(unsigned i=0;i<scenes.size();++i) {
            scenes[i]=pipeline(shader_names[i],SDL_GPU_TEXTUREFORMAT_R16G16B16A16_FLOAT,0);
            if(!scenes[i]) return false;
        }
        effects=pipeline("effect.frag.spv",SDL_GPU_TEXTUREFORMAT_R16G16B16A16_FLOAT,0,true);
        post=pipeline("post.frag.spv",SDL_GetGPUSwapchainTextureFormat(device,window),1);
        SDL_GPUSamplerCreateInfo info{};
        info.min_filter=SDL_GPU_FILTER_LINEAR; info.mag_filter=SDL_GPU_FILTER_LINEAR;
        info.mipmap_mode=SDL_GPU_SAMPLERMIPMAPMODE_NEAREST;
        info.address_mode_u=info.address_mode_v=info.address_mode_w=SDL_GPU_SAMPLERADDRESSMODE_CLAMP_TO_EDGE;
        sampler=SDL_CreateGPUSampler(device,&info);
        return post && effects && sampler;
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
    void post_tile(SDL_GPUCommandBuffer* cmd,SDL_GPURenderPass* pass,ShaderUniforms values,SDL_Rect bounds) const {
        if(bounds.w<=0 || bounds.h<=0) return;
        const SDL_GPUViewport view{float(bounds.x),float(bounds.y),float(bounds.w),float(bounds.h),0,1};
        SDL_SetGPUViewport(pass,&view);
        SDL_SetGPUScissor(pass,&bounds);
        values.region={float(bounds.x)/width,float(bounds.y)/height,float(bounds.w)/width,float(bounds.h)/height};
        SDL_BindGPUGraphicsPipeline(pass,post);
        SDL_GPUTextureSamplerBinding binding{canvas,sampler};
        SDL_BindGPUFragmentSamplers(pass,0,&binding,1);
        SDL_PushGPUFragmentUniformData(cmd,0,&values,sizeof(values));
        SDL_DrawGPUPrimitives(pass,3,1,0,0);
    }
    void tile(SDL_GPUCommandBuffer* cmd,SDL_GPURenderPass* pass,const Frame& state,
              Tick age,Tick length,unsigned selected,Settings settings,SDL_Rect bounds) const {
        if(bounds.w<=0 || bounds.h<=0) return;
        const SDL_GPUViewport view{float(bounds.x),float(bounds.y),float(bounds.w),float(bounds.h),0,1};
        SDL_SetGPUViewport(pass,&view);
        SDL_SetGPUScissor(pass,&bounds);
        const auto values=shader_uniforms(state,age,length,unsigned(bounds.w),unsigned(bounds.h),
                                         selected,colors[selected],settings,false);
        SDL_BindGPUGraphicsPipeline(pass,scenes[page(selected)]);
        SDL_PushGPUFragmentUniformData(cmd,0,&values,sizeof(values));
        SDL_DrawGPUPrimitives(pass,3,1,0,0);
        SDL_BindGPUGraphicsPipeline(pass,effects);
        EffectBatch batch;
        for(unsigned i=0;i<effect_count(state);i+=gpu_batch_capacity) {
            const auto count=pack_effect_batch(state,i,float(bounds.w)/float(bounds.h),batch);
            SDL_PushGPUVertexUniformData(cmd,0,&batch,sizeof(batch));
            SDL_DrawGPUPrimitives(pass,6,count,0,0);
        }
    }
    bool frame(const Frame& state,Tick age,Tick length,unsigned selected,Settings settings,
               bool overview,Tick clock,float power) {
        auto* cmd=SDL_AcquireGPUCommandBuffer(device);
        if(!cmd) return false;
        SDL_GPUTexture* output=nullptr;
        Uint32 w=0,h=0;
        if(!SDL_WaitAndAcquireGPUSwapchainTexture(cmd,window,&output,&w,&h)) {
            SDL_CancelGPUCommandBuffer(cmd); return false;
        }
        if(!output) return SDL_SubmitGPUCommandBuffer(cmd);
        if(!resize(w,h)) { SDL_SubmitGPUCommandBuffer(cmd); return false; }
        SDL_GPUColorTargetInfo info{};
        info.texture=canvas;info.clear_color={.025f,.04f,.064f,1};
        info.load_op=SDL_GPU_LOADOP_CLEAR;info.store_op=SDL_GPU_STOREOP_STORE;
        auto* pass=SDL_BeginGPURenderPass(cmd,&info,1,nullptr);
        std::array<ShaderUniforms,page_size> post_values{};
        std::array<SDL_Rect,page_size> post_bounds{};
        if(overview) {
            constexpr unsigned columns=gallery_columns,rows=gallery_rows;
            for(unsigned local_index=0;local_index<page_size;++local_index) {
                const auto i=first(page(selected))+local_index;
                const auto recipe=generated::recipes[i];
                const auto total=duration(recipe);
                const auto elapsed=clock+i*17;
                const auto period=total+45;
                const auto local=elapsed%period;
                Bindings bindings;bindings.set(recipe,"power",power);
                const auto preview=sample(recipe,local,static_cast<std::uint32_t>(elapsed/period+i*41),settings,bindings);
                const unsigned col=local_index%columns,row=local_index/columns;
                const int x=static_cast<int>(col*w/columns),y=static_cast<int>(row*h/rows);
                const int right=static_cast<int>((col+1)*w/columns),bottom=static_cast<int>((row+1)*h/rows);
                auto bounds=SDL_Rect{x+2,y+2,right-x-4,bottom-y-4};
                tile(cmd,pass,preview,local,total,i,settings,bounds);
                post_bounds[local_index]=bounds;
                post_values[local_index]=shader_uniforms(preview,local,total,unsigned(std::max(1,bounds.w)),unsigned(std::max(1,bounds.h)),i,colors[i],settings);
                shader_label(post_values[local_index],ids[i],i==selected,true);
            }
        } else {
            tile(cmd,pass,state,age,length,selected,settings,{0,0,static_cast<int>(w),static_cast<int>(h)});
        }
        SDL_EndGPURenderPass(pass);
        info.texture=output;
        pass=SDL_BeginGPURenderPass(cmd,&info,1,nullptr);
        if(overview) {
            for(unsigned i=0;i<page_size;++i) post_tile(cmd,pass,post_values[i],post_bounds[i]);
        } else {
            auto values=shader_uniforms(state,age,length,w,h,selected,colors[selected],settings);
            shader_label(values,ids[selected],true,false);
            post_tile(cmd,pass,values,{0,0,static_cast<int>(w),static_cast<int>(h)});
        }
        SDL_EndGPURenderPass(pass);
        return SDL_SubmitGPUCommandBuffer(cmd);
    }
};
}
int main() {
    using namespace fryer;
    using namespace fryer::gallery;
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
        std::string value="Fryer / Page "+std::to_string(page(selected)+1)+"/"+std::to_string(page_count)+" "+std::string(titles[page(selected)])+" | "+std::to_string(selected+1)+"/"+std::to_string(ids.size())+" "+std::string(ids[selected])+
            " | Heat "+std::to_string(settings.heat).substr(0,4)+" Power "+std::to_string(power).substr(0,4)+
            (overview?" | Click a tile":" | G: overview")+
            (settings.reduced_motion?" | Reduced motion":"")+" | 1-4 / PgUp,PgDn: pages / Arrows: select / Space: replay / A: auto / Esc: back / R: motion / W,S: power";
        SDL_SetWindowTitle(gpu.window,value.c_str());
    };
    auto trigger=[&] {began=now();++seed;};
    auto tile=[&](float xpos,float ypos) {
        int w=1,h=1;SDL_GetWindowSize(gpu.window,&w,&h);
        unsigned x=static_cast<unsigned>(std::clamp(xpos/std::max(1,w)*gallery_columns,0.f,float(gallery_columns)-.001f));
        unsigned y=static_cast<unsigned>(std::clamp(ypos/std::max(1,h)*gallery_rows,0.f,float(gallery_rows)-.001f));
        return fryer::gallery::tile(page(selected),x,y);
    };
    auto select_page=[&](unsigned p) {selected=first(p);overview=true;trigger();};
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
                case SDLK_ESCAPE: if(overview) running=false; else {overview=true;trigger();} break;
                case SDLK_1: select_page(0);break;
                case SDLK_2: select_page(1);break;
                case SDLK_3: select_page(2);break;
                case SDLK_4: select_page(3);break;
                case SDLK_PAGEUP: select_page((page(selected)+page_count-1)%page_count);break;
                case SDLK_PAGEDOWN: select_page((page(selected)+1)%page_count);break;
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
        if(!gpu.frame(state,age,length,selected,settings,overview,now(),power)) {
            std::cerr<<"GPU frame: "<<SDL_GetError()<<'\n';return 1;
        }
    }
}
