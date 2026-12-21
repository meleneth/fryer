#pragma once
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <span>
#include <string_view>

namespace fryer {
using Tick = std::uint64_t;
inline constexpr unsigned tick_hz = 120;
enum class Kind { scale, shake, flash, cycle, ring, burst };
enum class Ease { linear, out_quad, out_back };
struct Color { unsigned char r, g, b, a; };
struct Track {
    Kind kind;
    unsigned start, duration;
    float from, to;
    Ease ease;
    Color color;
    unsigned count;
};
struct Recipe { std::string_view name; std::span<const Track> tracks; };
struct Point { float x, y; };
struct Ring { float radius, alpha; Color color; };
struct Particle { Point offset; float size, alpha; Color color; };
struct Frame {
    float scale = 1, flash = 0;
    Point shake{};
    Color tint{255,255,255,255};
    std::array<Ring, 16> rings{};
    std::array<Particle, 256> particles{};
    unsigned ring_count = 0, particle_count = 0;
};
struct Settings { float heat = 1; bool reduced_motion = false; };
float ease(Ease curve, float progress);
Tick duration(Recipe recipe);
Frame sample(Recipe recipe, Tick age, std::uint32_t seed, Settings settings = {});
}
