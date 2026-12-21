# frozen_string_literal: true
# Authoring catalog: scene IDs are stable. Themes specify timeline composition,
# not renderer logic; the same fragments are available to any consumer.
module Fryer
  module GalleryPages
    ENTRIES = [
      [:molten_basalt, "#ff6828", :heat],
      [:frost_bloom, "#9cdfff", :crystal],
      [:aurora_ribbons, "#53ffbb", :flow],
      [:soap_film, "#c980ff", :flow],
      [:brushed_gold, "#ffd563", :reveal],
      [:liquid_mercury, "#bcdeed", :flow],
      [:circuit_trace, "#37eaff", :charge],
      [:stained_glass, "#e8a0ff", :crystal],
      [:carbon_fiber, "#73aaff", :reveal],
      [:hologram_weave, "#49ffcd", :scan],
      [:lightning_cage, "#b7ceff", :impact],
      [:ember_plume, "#ff8935", :heat],
      [:acid_pool, "#8dff41", :flow],
      [:bioluminescent_spores, "#53ffe8", :flow],
      [:cosmic_nebula, "#b68bff", :flow],
      [:water_caustics, "#47bfff", :flow],
      [:oil_slick, "#fa7cef", :flow],
      [:glitch_fabric, "#fa44b4", :glitch],
      [:crystal_geode, "#b783ff", :crystal],
      [:volcanic_fissure, "#ff5d28", :heat],
      [:plasma_sun, "#ffd751", :heat],
      [:ink_marbling, "#91c3ff", :flow],
      [:spectral_ghost, "#83ffd5", :scan],
      [:laser_lattice, "#fa54dd", :charge],
      [:diamond_facets, "#d9f7ff", :crystal],
      [:segmented_armor, "#69b8ff", :meter],
      [:overheal_reservoir, "#59ffb1", :meter],
      [:mana_vial, "#9c7fff", :meter],
      [:overcharge_capacitor, "#ffdf62", :charge],
      [:milestone_bar, "#57ffac", :meter],
      [:radial_countdown, "#ff6e72", :countdown],
      [:ammo_belt, "#f4c85f", :countdown],
      [:combo_odometer, "#ffb44b", :score],
      [:rank_insignia, "#b79fff", :reward],
      [:victory_seal, "#ffda7e", :reward],
      [:legendary_card, "#ffb13d", :reward],
      [:loot_beacon, "#ffd666", :charge],
      [:card_flip, "#7fbbff", :flip],
      [:coin_counter, "#ffc346", :score],
      [:objective_locator, "#59eeff", :charge],
      [:checkpoint_banner, "#6bff9b", :toast],
      [:achievement_medal, "#ffe375", :reward],
      [:selection_brackets, "#54e9ff", :focus],
      [:lock_release, "#ff8b57", :break],
      [:menu_ripple, "#bc84ff", :focus],
      [:tab_slider, "#4af1ce", :meter],
      [:slider_knob, "#ff89d9", :meter],
      [:directional_damage, "#ff415b", :impact],
      [:reward_wheel, "#c18cff", :spin],
      [:star_upgrade, "#ffe585", :reward],
      [:crescent_slash, "#71e9ff", :slash],
      [:cross_cut, "#ff79d7", :slash],
      [:forked_lightning, "#a1afff", :impact],
      [:rail_cannon, "#70d9ff", :charge],
      [:ion_contrail, "#51dcff", :dash],
      [:cone_blast, "#ff8948", :impact],
      [:radial_barrage, "#ffce5c", :impact],
      [:missile_salvo, "#ffa35b", :dash],
      [:meteor_strike, "#ff6642", :impact],
      [:diamond_rupture, "#d19bff", :break],
      [:ritual_circle, "#be83ff", :charge],
      [:portal_collapse, "#9655ff", :collapse],
      [:gravitational_lens, "#ab92ff", :collapse],
      [:warp_corridor, "#57bfff", :dash],
      [:flame_wall, "#ff742d", :heat],
      [:ice_lance, "#a8edff", :slash],
      [:healing_bloom, "#6affad", :reward],
      [:toxic_miasma, "#a4ff4f", :flow],
      [:shield_deflect, "#59cfff", :impact],
      [:blink_step, "#e6a3ff", :dash],
      [:ash_disintegration, "#ffb179", :break],
      [:iris_transition, "#bf8dff", :wipe],
      [:checkerboard_wipe, "#38edca", :wipe],
      [:radial_curtain, "#ff69a4", :wipe],
      [:spectral_supernova, "#ffe89a", :impact],
    ].freeze

    def self.install(author)
      author.instance_eval do
        Fryer::GalleryPages::ENTRIES.each do |name, rgb, style|
          color = rgb
          recipe name do
            param :power, default: 1, min: 0.5, max: 2
            parallel do
              use :"fryer_scene_#{style}", color: color, power: bind(:power, scale: 1)
              # A common glow envelope makes every material responsive to heat.
              glow ticks: 144, from: bind(:power, scale: 0.7), to: 0.15, ease: :out_quad
            end
          end
        end
      end
    end
  end
end
