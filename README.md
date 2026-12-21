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

**Shader gallery is now the primary executable.** It opens a five-by-five
overview across **four pages and 100 shader-authored scenes**. The pages are
Classic Juice, Procedural Materials, Reactive UI & Rewards, and Combat &
Transitions. Press **1–4** or Page Up / Page Down to change page. Only the
visible page's 25 entries are sampled and rendered. Every tile samples its compiled recipe on a staggered looping timeline and runs the same GPU passes as the full view. Every tile has its exact recipe ID in the image, highlighted on hover, and the focused scene shows its ID at the top. Hover also identifies it in the window title; click to open, or use left/right to select. Space retriggers, G returns to
the overview, A toggles autoplay, up/down changes heat, W/S changes the recipe
power binding, R enables reduced motion, and Escape backs out to the overview (Escape there quits).

The gallery uses SDL GPU/Vulkan, not SDL_Renderer geometry. Its HDR scene target
feeds a second pass with localized UV distortion, RGB channel separation,
multi-tap bright-region bloom, optional pixelation, vignette and tone mapping.
It includes procedural shield lattices, plasma, velocity tunnels, portal
membranes, dissolves, holographic loot, actual masked progress bars, animated
numeric counters and a diagonal screen wipe. Five additional showcases add comic slam, prism fracture, jackpot confetti, elastic badge and gravity burst. The original 25 scenes remain on page one. See [effect catalog](docs/effect-catalog.md).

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
shake, flash, color cycling, shockwave rings, seeded particle bursts, tumbling shards, fluttering confetti and directional streaks. Shader-facing channels
include normalized fill, opacity, trail extent, distortion, chromatic separation,
dissolve threshold and numeric counters. Easing:
linear, quadratic-in/out, cubic-in-out, back-out, elastic-out and bounce-out.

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

## Stackable juice kit

The gem now includes optional, reusable fragments. They compile to ordinary
tracks; consumers do not need the gallery or its scene-specific shaders.
Use them alongside your own recipes and fragments:

```ruby
Fryer.define do
  kit :juice

  recipe :heavy_reward do
    param :power, default: 1, min: 0.5, max: 2
    parallel do
      use :fryer_elastic, from_scale: 0.25, ticks: 75
      use :fryer_impact, color: "#ffb83d",
          radius: bind(:power, scale: 240), strength: bind(:power, scale: 18), count: 55
      use :fryer_confetti, at: 15, color: "#6affce", radius: 265, count: 80
      use :fryer_fracture, at: 30, color: "#ffffff", radius: 185, count: 32
      glow ticks: 90, from: 2, to: 0
    end
  end
end
```

The kit also includes `fryer_gravity` (inward anticipation, collapse,
then explosive rebound). Colors, radii, recoil strength, emitter counts,
elastic scale and duration, composition timing and authored tracks remain
customizable; the runtime resolves bound scalar endpoints per emission.
The existing `Player` still handles overlapping recipe instances.

## Shader integration

`include/fryer/shader.hpp` exposes the aligned, renderer-independent uniform
contract for the authored frame channels. `shader_uniforms` maps effect age,
viewport, tint, settings and sampled values to eight std140 vec4 fields, including a source-texture region for isolated viewport post-processing.
The reusable `effect.vert` / `effect.frag` pair draws actual sampled rings,
sparks, tumbling shards, confetti, and streaks as instanced HDR quads.
`pack_effect_batch(frame, first, aspect, batch, anchor)` generates a bounded,
renderer-independent std140 block of up to 64 instances (ring and particle
order preserved); iterate until `effect_count(frame)` is exhausted. Its
720-pixel design coordinates are relative to the viewport center, including
the optional anchor, so thumbnails and full-screen effects have the same
proportions. Each effect batch is 3,088 bytes. Blend additively into the
scene target before the post pass; the shader's vertex uniform is set 1,
binding 0. No GPU buffer allocation is required per particle.

The shipped `shaders/fryer.glsl` contains the original rotating shimmer star as `shimmerStar`, plus `comicImpact`, `prismFracture`, `jackpotCrown`, `elasticBadge`, and `gravityBurst`. These return HDR emissive contributions for game materials, parameterized by local coordinates, time, normalized phase, numeric value and tint. It also contains reusable masks, distance functions,
domain-warped noise, palettes, numeric glyphs, energy outlines, and radial-wave
UV displacement. `shaders/post.frag` consumes an arbitrary scene color texture.
The gallery's four scene shaders (`scene.frag`, `materials.frag`, `interface.frag`,
`spectacle.frag`) are showcase-specific and demonstrates composition
of those common primitives; it is not a mandatory game renderer.

CMake compiles shader sources offline to SPIR-V and tracks their include file
as an explicit dependency. The gem includes GLSL sources as authored assets.
Games can reuse the GLSL functions and post pass, or write materials using the
same uniform contract. No shader compiler is invoked by the runtime.

The focused gallery demonstrates one recipe at a time; the grid concurrently previews all 25. The reusable C++ Player supports overlapping instances, and the batch adapter accepts their sampled frames and converted anchors. Arbitrary entity textures, automatic scene-wide effect composition, and full gameplay integration remain future work.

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
- Physical sprite trails, continuously integrable springs, sound and haptic cues.
- Reactive text/layout systems, physical ribbon trails, hitstop requests,
  confetti, layered impact textures and real in-scene shader effects.
- Multi-pass render graph, separable/downsampled bloom, history buffers,
  material instances and render-target lifetimes.
- Scene-wide budgets, target-relative effects and renderer adapters.
- Manyfold particle textures and atlases; renderer-specific adapters.
- GitLab CI, sanitizers and reproducible dependency pinning as integration matures.

Presentation must never silently mutate gameplay. Hitstop will be an explicit
host policy, not a side effect of sampling a visual recipe.

### Reactive meters

`fryer_meter_damage` and `fryer_meter_gain` are reusable juice-kit fragments
with `previous:` and `current:` scalar bindings (normalized 0–1).
`fryer::Meter` samples those authored recipes while retaining an authoritative
displayed fill, a separate animated damage/gain trail, and the sampled effect
channels. Repeated damage starts from the current trail instead of snapping.
The shared GLSL `fryerMeter` material renders the filled amount, lingering
damage, gain, segmented chassis, edge flash and emissive glow.

### Gameplay cues

The juice kit includes three composable fragments: `fryer_pickup_beacon`
(looping 120-tick scale and glow, adjustable strength), `fryer_pickup_collect`
(elastic collection pop, adjustable glow strength), and
`fryer_incoming_warning` (sample by normalized urgency rather than elapsed time).
The corresponding GLSL materials `fryerPickupBeacon`, `fryerPickupCollect`
and `fryerIncomingWarning` accept isotropic local coordinates, tint and sampled
recipe values. Pickup types 0, 1 and 2 represent heal, rapid and shield; warning
chevrons point along local +X, so consumers rotate into their predicted entry
direction. Compose these over a game's own hull, icon or warning UI.


## Reusable combat materials

Include `shaders/combat.glsl` in fragment shaders (GLSL 450, normal offline
include support). `fryerRibbon(age, intensity, lateral, outer, hot, taper)`
evaluates a projectile ribbon or tapered exhaust; signed lateral coordinates
are normalized across the ribbon and age runs from head (0) to tail (1).
`fryerCombatEffect(uv, progress, kind, tint)` evaluates coating, electric
strike, plasma ignition, pressure wave, mist, corona, rail muzzle flash,
capture or vortex using the named `FRYER_*` constants. Both return linear HDR
RGB and alpha suitable for source-alpha additive composition; they do not
read wall-clock time, own a device, or depend on a game. `fryerGlowTap` and
`fryerGlowBoundary` support asset-specific emission sampling.

Vectorburn supplies the trail history, palette, gameplay effect IDs and
normalized ages. The shared gallery's ion trails, missile exhaust and meteor
impact also use these same material functions. Parallax owns the stream and
blend pipelines. Improve the shader once and every pinned consumer can update.
