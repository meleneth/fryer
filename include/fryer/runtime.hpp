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
inline constexpr unsigned max_parameters = 8;
enum class Kind { scale, shake, flash, cycle, ring, burst, stretch_x, stretch_y, rotation, rise, glow, fill, opacity, trail, distortion, chromatic, dissolve, counter, shards, confetti, streaks };
enum class Ease { linear, out_quad, out_back, in_quad, in_out_cubic, out_elastic, out_bounce };
struct Color { unsigned char r, g, b, a; };
struct Scalar {
    float offset = 0;
    int parameter = -1;
    float multiplier = 1;
    constexpr Scalar() = default;
    constexpr Scalar(float value) : offset(value) {}
    constexpr Scalar(float bias, int slot, float factor) : offset(bias), parameter(slot), multiplier(factor) {}
};
struct Parameter { std::string_view name; float initial, minimum, maximum; };
struct Track {
    Kind kind;
    unsigned start, duration;
    Scalar from, to;
    Ease ease;
    Color color;
    unsigned count;
};
struct Recipe {
    std::string_view name;
    std::span<const Track> tracks;
    std::span<const Parameter> parameters{};
};
class Bindings {
public:
    // Values are associated with parameter slots of the supplied recipe.
    bool set(Recipe recipe, std::string_view name, float value);
    float resolve(Recipe recipe, Scalar scalar) const;
private:
    std::array<float, max_parameters> values_{};
    std::array<std::string_view, max_parameters> names_{};
    std::array<bool, max_parameters> present_{};
};
struct Point { float x, y; };
struct Ring { float radius, alpha; Color color; };
enum class ParticleShape { spark=1, shard, confetti, streak };
struct Particle {
    Point offset;
    float size, alpha;
    Color color;
    float rotation=0, aspect=1;
    ParticleShape shape=ParticleShape::spark;
};
struct Frame {
    float scale = 1, flash = 0, stretch_x = 1, stretch_y = 1, rotation = 0, rise = 0, glow = 0;
    float fill = 1, opacity = 1, trail = 0, distortion = 0, chromatic = 0, dissolve = 0;
    float value = 0;
    bool fill_set = false, value_set = false;
    Point shake{};
    Color tint{255,255,255,255};
    bool tinted = false;
    std::array<Ring, 16> rings{};
    std::array<Particle, 256> particles{};
    unsigned ring_count = 0, particle_count = 0;
};
struct Settings { float heat = 1; bool reduced_motion = false; };
float ease(Ease curve, float progress);
Tick duration(Recipe recipe);
Frame sample(Recipe recipe, Tick age, std::uint32_t seed, Settings settings = {}, const Bindings& bindings = {});
}
