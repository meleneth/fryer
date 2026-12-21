#pragma once
#include "fryer/runtime.hpp"
#include <cstddef>
namespace fryer {
// std140 vec4 groups, shared by scene and post-processing shaders.
// No renderer types or shader toolchain dependencies.
struct alignas(16) ShaderUniforms {
    std::array<float,4> viewport{}; // width, height, elapsed seconds, normalized timeline age
    std::array<float,4> pose{};     // scale, stretch x/y, rotation
    std::array<float,4> appearance{}; // opacity, fill, glow, flash
    std::array<float,4> post{};     // distortion, chromatic separation, dissolve, trail
    std::array<float,4> color{};    // linear-ish authored RGB and alpha
    std::array<float,4> control{};  // scene index, heat, reduced motion, overview
    std::array<float,4> motion{};   // shake x/y in pixels, rise in pixels, numeric counter
    std::array<float,4> region{0,0,1,1}; // normalized source texture rectangle for isolated post effects
    std::array<std::uint32_t,8> label{}; // 32 packed ASCII characters
    std::array<float,4> label_style{}; // length, emphasis, bottom placement
};
// Bounded, renderer-independent instance payload. Geometry is in reference
// pixels (720-pixel-high design canvas), with +y down, angle in radians.
inline constexpr unsigned gpu_batch_capacity=64;
struct alignas(16) EffectQuad {
    std::array<float,4> geometry{}; // center x/y, half-size, rotation
    std::array<float,4> color{};    // linear-ish RGB, alpha
    std::array<float,4> style{};    // shape (0 ring), aspect, ring radius/half-size, reserved
};
struct alignas(16) EffectBatch {
    std::array<float,4> viewport{}; // aspect, reference height, reserved
    std::array<EffectQuad,gpu_batch_capacity> instances{};
};
static_assert(sizeof(EffectQuad)==48);
static_assert(sizeof(EffectBatch)==3088);
unsigned effect_count(const Frame& frame);
unsigned pack_effect_batch(const Frame& frame,unsigned first,float aspect,EffectBatch& batch,Point anchor={});
static_assert(sizeof(ShaderUniforms)==176);
static_assert(alignof(ShaderUniforms)==16);
static_assert(offsetof(ShaderUniforms,post)==48);
void shader_label(ShaderUniforms& uniforms,std::string_view name,bool emphasized,bool bottom);
ShaderUniforms shader_uniforms(const Frame& frame, Tick age, Tick length, unsigned width, unsigned height,
                               unsigned scene, Color base, Settings settings, bool overview=false);
}
