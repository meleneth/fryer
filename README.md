# Fryer

**Supply the gameplay. Fryer makes it crispy.**

A single repository for a reusable game-feel library, Ruby authoring gem and
executable effect gallery. Author deliberately excessive presentation effects
once, then apply them across games without coupling visual effects to simulation.

## Build and run

Linux, CMake 3.24+, C++20, Ruby 3.3+ (Ruby 4 recommended), SDL3 3.2.6+,
a working Vulkan driver, and either glslc or glslangValidator (Debian packages
`glslc` or `glslang-tools`). Feral is optional. No GitHub CI.

```sh
bash build.sh
./build/native/fryer_gallery
```

**Shader gallery is now the primary executable.** It opens a five-by-four
overview of 20 shader-authored scenes. Hover a tile to identify it in the window
title; click to open, or use left/right to select. Space retriggers, G returns to
the overview, A toggles autoplay, up/down changes heat, W/S changes the recipe
power binding, R enables reduced motion, and Escape quits.

The gallery uses SDL GPU/Vulkan, not SDL_Renderer geometry. Its HDR scene target
feeds a second pass with localized UV distortion, RGB channel separation,
multi-tap bright-region bloom, optional pixelation, vignette and tone mapping.
It includes procedural shield lattices, plasma, velocity tunnels, portal
membranes, dissolves, holographic loot, actual masked progress bars, animated
numeric counters and a diagonal screen wipe. See [effect catalog](docs/effect-catalog.md).

For a runtime-only build, no Ruby, SDL or Manyfold is required:

```sh
bash build.sh -DFRYER_BUILD_GALLERY=OFF
```

## Authoring and consumption

```ruby
Fryer.define do
  fragment :sparks do |radius:, color:|
    ring ticks: 45, from: 12, to: radius, color: color
    burst ticks: 60, from: 0, to: radius, color: color, count: 72
  end
  recipe :critical_hit do
    param :power, default: 1, min: 0.5, max: 2
    sequence do
      parallel do
        stretch_x ticks: 8, from: 1, to: 1.3
        stretch_y ticks: 8, from: 1, to: 0.7
      end
      parallel do
        shake ticks: 28, from: bind(:power, scale: 19), to: 0
        use :sparks, radius: bind(:power, scale: 150), color: "#ff396d"
        use :sparks, at: 12, radius: 110, color: "#ffcf55"
        scale ticks: 30, from: 1.75, to: 1, ease: :out_back
      end
    end
  end
end
```

The DSL is trusted Ruby. It compiles nested sequences, parallel groups, waits,
and reusable fragments into flattened constexpr tracks. Within a sequence,
`at:` is a delay from the current cursor; within parallel groups it is relative
to the group's origin. A sequence advances by the longest child of a parallel
group, including offsets. Fragments expand at author time. A named parameter
binds a scalar endpoint at runtime; scale and offset form an affine expression.
The compiler validates parameter bounds, endpoint ranges, names, timing,
nesting, colors, and budgets (64 tracks, eight parameters, 60 seconds at
120 Hz). Groups and fragments do not require runtime traversal.

Current primitives: scale, per-axis stretch, rotation (radians), rise, glow,
shake, flash, color cycling, shockwave rings, seeded particle bursts. Shader-facing channels
include normalized fill, opacity, trail extent, distortion, chromatic separation,
dissolve threshold and numeric counters. Easing:
linear, quadratic-in/out, cubic-in-out, and back-out.

```sh
ruby -Ilib exe/fryer compile content/gallery.rb /tmp/recipes.hpp
gem build fryer.gemspec
```

Consumers can add the CMake source directory (set FRYER_BUILD_GALLERY=OFF)
and link `fryer::fryer`. The generated recipe table provides non-owning views of
static recipe data.

```cpp
#include "fryer/player.hpp"
#include "recipes.hpp"

fryer::Player effects;
auto recipe = fryer::generated::recipes.front();
fryer::Bindings params;
if (!params.set(recipe, "power", 1.8f)) { /* invalid parameter */ }
effects.emit(recipe, 100, {320, 200}, 42, params);
effects.advance(110);
effects.visit({}, [](const fryer::Instance& instance, const fryer::Frame& frame) {
    // Render frame relative to instance.anchor using your renderer.
});
```

`Player` accepts events in monotonic integer ticks, removes instances exactly
at their end tick, preserves insertion order and rejects new effects when all
64 slots are occupied. It retains non-owning recipe views, so arrays and names
must outlive all instances. Parameter overrides are copied at emission.
The host owns the clock, presentation target, camera, event delivery and rendering.
Call `sample` directly for stateless seekable previews and deterministic replay.

Sampling and scheduling are allocation-free and bounded (256 particles and 16
rings per effect; final scale and stretch capped at 16). Same inputs give the
same result within a build/platform; cross-platform floating-point bit identity
is not promised. Overlapping effects compose in stable track order; transform
scales multiply, offsets add, glow/flash take the maximum, and the latest
active cycle supplies the tint. Heat is clamped to 0–2. Reduced motion disables
transforms, shaking, color cycling and expanding effects, and attenuates
flash. It is not a photosensitivity compliance claim.

With Ruby installed, CTest checks authoring and the actual compiled recipe
header even with the gallery disabled. Otherwise only C++ runtime tests run.

## Shader integration

`include/fryer/shader.hpp` exposes the aligned, renderer-independent uniform
contract for the authored frame channels. `shader_uniforms` maps effect age,
viewport, tint, settings and sampled values to seven std140 vec4 fields.
The shipped `shaders/fryer.glsl` contains reusable masks, distance functions,
domain-warped noise, palettes, numeric glyphs, energy outlines, and radial-wave
UV displacement. `shaders/post.frag` consumes an arbitrary scene color texture.
The gallery's `scene.frag` is showcase-specific and demonstrates composition
of those common primitives; it is not a mandatory game renderer.

CMake compiles shader sources offline to SPIR-V and tracks their include file
as an explicit dependency. The gem includes GLSL sources as authored assets.
Games can reuse the GLSL functions and post pass, or write materials using the
same uniform contract. No shader compiler is invoked by the runtime.

The current GPU showcase plays one selected recipe at a time; the reusable
C++ Player can still schedule overlapping instances, but GPU instancing,
arbitrary entity textures and scene-wide effect composition are future work.

## Manyfold

An authored diamond spark OBJ lives in assets/spark. The optional legacy renderer harness can consume the
typed cooked mesh embedded into its executable using Manyfold, instead of its
built-in fallback geometry. No asset parsing occurs at gameplay time.

```sh
bash build.sh -DFRYER_BUILD_GALLERY=OFF -DFRYER_BUILD_LEGACY_GALLERY=ON -DFRYER_MANYFOLD_DIR=/absolute/path/to/manyfold
./build/native/fryer_legacy_gallery
```

Manyfold handles asset cooking and embedding; see its requirements (including
host llvm-objcopy). The gallery adapter currently expects the static
little-endian 8-float-per-vertex mesh representation on Linux.

The primary GPU gallery currently uses procedural materials rather than Manyfold
textures. Moving cooked material/texture resources onto the GPU is a separate
integration milestone.

## Feral

Feral currently has a single-language native project contract. Keep the gemspec
and CMake native manifests authoritative. Adopt the existing committed project
as C++ with the optional `bash bootstrap.sh` (or set FERAL_HOME to a source
checkout); Feral will commit its metadata. This is not needed for ordinary builds.
No scaffolding command overwrites the authored implementations.

## Roadmap

- Named palettes, typed gameplay-event adapters and non-scalar bindings.
- Sprite trails, spring curves, sound and haptic cues.
- Reactive text/layout systems, physical ribbon trails, hitstop requests,
  confetti, layered impact textures and real in-scene shader effects.
- Multi-pass render graph, separable/downsampled bloom, history buffers,
  material instances and render-target lifetimes.
- Scene-wide budgets, target-relative effects and renderer adapters.
- Manyfold particle textures and atlases; renderer-specific adapters.
- GitLab CI, sanitizers and reproducible dependency pinning as integration matures.

Presentation must never silently mutate gameplay. Hitstop will be an explicit
host policy, not a side effect of sampling a visual recipe.
