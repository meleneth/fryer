# Fryer

**Supply the gameplay. Fryer makes it crispy.**

A single repository for a reusable game-feel library, Ruby authoring gem and
executable effect gallery. Author deliberately excessive presentation effects
once, then apply them across games without coupling visual effects to simulation.

## Build and run

Linux, CMake 3.24+, C++20, Ruby 3.3+ (Ruby 4 recommended), SDL3 3.2.6+.
Feral is optional. No GitHub CI.

```sh
bash build.sh
./build/native/fryer_gallery
```

Left/right select Critical Hit, Level Up, and Perfect Pickup. Space retriggers;
A toggles autoplay; up/down adjust heat; R enables reduced motion; Escape quits.

For a runtime-only build, no Ruby, SDL or Manyfold is required:

```sh
bash build.sh -DFRYER_BUILD_GALLERY=OFF
```

## Authoring and consumption

```ruby
Fryer.define do
  recipe :critical_hit do
    scale ticks: 30, from: 1.75, to: 1, ease: :out_back
    shake ticks: 28, from: 19, to: 0, ease: :out_quad
    ring ticks: 54, from: 24, to: 150, color: "#ff396d"
    burst ticks: 66, from: 0, to: 200, color: "#ffcf55", count: 72
  end
end
```

The authoring DSL is trusted Ruby; the resulting C++ contains only constexpr
recipe data. Tracks run in parallel by default; `at:` offsets their starts.
Durations use integer 120 Hz ticks. Current primitives: scale, shake, flash,
color cycle, shockwave ring and seeded particle burst; linear, quadratic-out
and back-out easing. The compiler validates timing, names, endpoint finiteness,
colors, and budgets.

```sh
ruby -Ilib exe/fryer compile content/gallery.rb /tmp/recipes.hpp
gem build fryer.gemspec
```

Consumers can add the CMake source directory (set FRYER_BUILD_GALLERY=OFF)
and link `fryer::fryer`. Call `sample(recipe, age, seed, settings)` and render
the returned frame using your own renderer. The application owns event
delivery, instance lifetime, clock, camera, and rendering. Runtime evaluation is
stateless, allocation-free, seekable and bounded (256 particles and 16 rings per
sample); same input yields the same output within the same build/platform.
Cross-platform bit identity is not promised for floating-point trigonometry.
Heat is clamped to 0–2. Reduced motion suppresses shake, scale, color cycling
and expanding effects, and attenuates flash. This is not a photosensitivity
compliance claim.

## Manyfold

An authored diamond spark OBJ lives in assets/spark. The gallery can consume the
typed cooked mesh embedded into its executable using Manyfold, instead of its
built-in fallback geometry. No asset parsing occurs at gameplay time.

```sh
bash build.sh -DFRYER_BUILD_GALLERY=ON -DFRYER_MANYFOLD_DIR=/absolute/path/to/manyfold
./build/native/fryer_gallery
```

Manyfold handles asset cooking and embedding; see its requirements (including
host llvm-objcopy). The gallery adapter currently expects the static
little-endian 8-float-per-vertex mesh representation on Linux.

## Feral

Feral currently has a single-language native project contract. Keep the gemspec
and CMake native manifests authoritative. Adopt the existing committed project
as C++ with the optional `bash bootstrap.sh` (or set FERAL_HOME to a source
checkout); Feral will commit its metadata. This is not needed for ordinary builds.
No scaffolding command overwrites the authored implementations.

## Roadmap

- Stateful effect instance scheduler and typed event bindings.
- Sequential and nested composition, named palettes and parameterized recipes.
- Sprite trails, squash/stretch axes, spring curves, sound and haptic cues.
- Richer gallery: independently layered effects, combo counters, reactive UI,
  hitstop requests, full-screen transitions, confetti and showcase scenes.
- Manyfold particle textures and atlases; renderer-specific adapters.
- GitLab CI, sanitizers and reproducible dependency pinning as integration matures.

Presentation must never silently mutate gameplay. Hitstop will be an explicit
host policy, not a side effect of sampling a visual recipe.
