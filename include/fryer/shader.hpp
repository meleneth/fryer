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
};
static_assert(sizeof(ShaderUniforms)==112);
static_assert(alignof(ShaderUniforms)==16);
static_assert(offsetof(ShaderUniforms,post)==48);
ShaderUniforms shader_uniforms(const Frame& frame, Tick age, Tick length, unsigned width, unsigned height,
                               unsigned scene, Color base, Settings settings, bool overview=false);
}
