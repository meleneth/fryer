# Fryer effect catalog

The purpose of the gallery is to expose a broad vocabulary of reusable
presentation techniques, not merely vary an emitter's color or count.
Each example is an original procedural study. Recipe time and scalar options
are described in Ruby; C++ evaluates them; GLSL renders the material.

## Current shader gallery

| Showcase | Technique |
| --- | --- |
| Critical hit | Radial shock front, angular fractures, localized flash and recoil |
| Level up | Rotating sigil, layered spectral arcs, vertical energy pillar |
| Perfect pickup | Faceted gem, iridescent material, elastic rotation |
| Combo overload | Bound numeric glyphs, elastic plate, electric arc |
| Turbo ignition | Polar reciprocal-depth speed tunnel, radial streaks |
| Big red button | Signed-distance cap, bevel, changing rim and squeeze |
| Shield break | Warped hex lattice, curved field, radial disruption |
| Health damage | Rounded mask, animated damage fill, glow and shake |
| Experience gain | Animated liquid fill, segmented chassis, completion pop |
| Cooldown ready | Circular sweep, segmented mechanical dial, rebound |
| Rare loot | Holographic scanlines, metallic highlight, vertical light pillar |
| Floating damage | Bound numeric vector glyphs, upward motion and fade |
| Dash afterimage | Distance-controlled silhouette echoes and plasma trail |
| Danger telegraph | Sector countdown and contracting hazard ring |
| Notification | Glass toast mask, enter/hold/exit composition |
| Screen wipe | Diagonal material mask between two contrasting backgrounds |
| Plasma aura | Domain-warped fractal noise, electric filaments |
| Chromatic shockwave | Radial UV displacement and RGB-separated sampled scene |
| Pixel dissolve | Tiled threshold mask, animated emissive edge, pixel sampling |
| Vortex portal | Logarithmic spiral, turbulent membrane, radial swirl |
| Comic slam | Anticipation, elastic recoil, high-contrast impact glyph, stacked streaks |
| Prism shatter | Voronoi fracture mask, ballistic tumbling colored shards |
| Jackpot confetti | Count-up, elastic crown, distinct timed confetti waves |
| Elastic badge | Overshooting squash/stretch, thick checkmark badge, impact follow-through |
| Gravity burst | Inward contracting ring, collapse, outward detonation and distortion |

The paginated overview plays the visible 25 of the 100 actual compiled recipes with staggered start times, seeded repeat cycles, and clipped per-tile HDR and post passes. Selecting a tile plays the same timeline at full scale. The first twenty recipes are retained. The `juice` kit is independently importable into game recipes; all emitters and post-processing channels are renderer-independent runtime data. The second pass operates on an HDR scene
texture, not just a renamed geometry glow. There is currently no texture history
or screen-space physics. The bloom is a compact multi-tap filter, not a full
downsample/upsample bloom pyramid.

## 75 additional effects (pages 2–4)

The pages use separate graphics pipelines and GLSL material functions so new
technique families do not inflate the original scene shader. Their timing is
authored with 21 reusable `fryer_scene_*` fragments in the juice kit. The
gallery catalog composes those fragments with per-effect color and runtime
power bindings; the scene shaders remain independent of gameplay.

| Page | 25 material studies |
| --- | --- |
| Procedural materials | Molten basalt, frost bloom, aurora ribbons, soap film, brushed gold, liquid mercury, circuit trace, stained glass, carbon fiber, hologram weave, lightning cage, ember plume, acid pool, bioluminescent spores, cosmic nebula, water caustics, oil slick, glitch fabric, crystal geode, volcanic fissure, plasma sun, ink marbling, spectral ghost, laser lattice, diamond facets |
| Reactive UI & rewards | Segmented armor, overheal reservoir, mana vial, overcharge capacitor, milestone bar, radial countdown, ammo belt, combo odometer, rank insignia, victory seal, legendary card, loot beacon, card flip, coin counter, objective locator, checkpoint banner, achievement medal, selection brackets, lock release, menu ripple, tab slider, slider knob, directional damage, reward wheel, star upgrade |
| Combat & transitions | Crescent slash, cross cut, forked lightning, rail cannon, ion contrail, cone blast, radial barrage, missile salvo, meteor strike, diamond rupture, ritual circle, portal collapse, gravitational lens, warp corridor, flame wall, ice lance, healing bloom, toxic miasma, shield deflect, blink step, ash disintegration, iris transition, checkerboard wipe, radial curtain, spectral supernova |

Highlights include thin-film interference, an anisotropic brushed metal
surface, smooth-union metaballs, two-nearest-cell Voronoi seams, noise-warped
plasma, separate meter reservoirs, actual animated numeric glyphs, a
front/back card flip, direction-limited slash masks, a sample-space
gravitational lens, and spatially different reveals. As with the original
gallery, the GLSL output feeds the existing instanced effect overlays and HDR
post pass. The hover and focused labels continue to display exact recipe IDs.

## Design backlog - the high-value gaps

- **Material library:** fire, ice, liquid, glass, foil, electricity, stained
  light, holographic interference, reactive shields; layered masks and
  parameterized material instances.
- **Post-processing:** true separable bloom pyramid, screen-space refraction,
  temporal afterimages, glitch displacement maps, outline passes, lens effects,
  depth-aware fog; composable passes with explicit resource dependencies.
- **Geometry and texture integration:** Manyfold-cooked atlases, animated
  sprite masks, ribbons with history, mesh
  dissolve, damage decals and trails respecting world-space transforms.
- **UI and typography:** dynamic text shaping and layout, animated counters,
  fill masks, button interaction states, accessible focus and selection,
  reward hierarchy and notification sequencing.
- **Audio and haptics:** event-bound cues, pitch variation, transient mixing,
  rhythmic escalation, hitstop as an explicit host request.
- **Authoring:** material and pass DSL, typed uniform interfaces, parameter
  presets, repeatable before/after and reduced-motion comparison views.
- **Integration:** actual gameplay fixtures with repeated and competing
  effects, budgets across all instances and stable seeded replay.

## Prior art and further study

These are conceptual references, not copied source, art or game implementations.

- Martin Jonasson and Petri Purho, [Juice It or Lose It](https://gdcvault.com/play/1016789/Juice-It-or-Lose):
  layered responsive feedback and iterative comparisons.
- Jan Willem Nijman, [The Art of Screenshake](https://www.youtube.com/watch?v=AJdEqssNZ-U):
  impact and timing as feedback, rather than effect volume alone.
- Nicolae Berbece, [Game Feel: Why Your Death Animation Sucks](https://www.youtube.com/watch?v=pmSAG51BybY):
  coordinated animation, sound, particles and displacement.
- [SDL GPU architecture](https://wiki.libsdl.org/SDL3/CategoryGPU) and
  [shader binding conventions](https://wiki.libsdl.org/SDL3/SDL_CreateGPUShader):
  offline compilation and explicit GPU passes.
