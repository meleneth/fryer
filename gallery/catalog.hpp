#pragma once
#include "fryer/runtime.hpp"
#include <array>
namespace fryer::gallery {
inline constexpr unsigned columns=5,rows=5,page_size=columns*rows,page_count=4;
inline constexpr std::array<std::string_view,page_count*page_size> ids{
    "critical_hit","level_up","perfect_pickup","combo_overload","turbo_ignition",
    "big_red_button","shield_break","health_damage","experience_gain","cooldown_ready",
    "rare_loot","floating_damage","dash_afterimage","danger_telegraph","notification",
    "screen_wipe","plasma_aura","chromatic_shockwave","pixel_dissolve","vortex_portal",
    "comic_slam","prism_shatter","jackpot_confetti","elastic_badge","gravity_burst",
    "molten_basalt","frost_bloom","aurora_ribbons","soap_film","brushed_gold",
    "liquid_mercury","circuit_trace","stained_glass","carbon_fiber","hologram_weave",
    "lightning_cage","ember_plume","acid_pool","bioluminescent_spores","cosmic_nebula",
    "water_caustics","oil_slick","glitch_fabric","crystal_geode","volcanic_fissure",
    "plasma_sun","ink_marbling","spectral_ghost","laser_lattice","diamond_facets",
    "segmented_armor","overheal_reservoir","mana_vial","overcharge_capacitor","milestone_bar",
    "radial_countdown","ammo_belt","combo_odometer","rank_insignia","victory_seal",
    "legendary_card","loot_beacon","card_flip","coin_counter","objective_locator",
    "checkpoint_banner","achievement_medal","selection_brackets","lock_release","menu_ripple",
    "tab_slider","slider_knob","directional_damage","reward_wheel","star_upgrade",
    "crescent_slash","cross_cut","forked_lightning","rail_cannon","ion_contrail",
    "cone_blast","radial_barrage","missile_salvo","meteor_strike","diamond_rupture",
    "ritual_circle","portal_collapse","gravitational_lens","warp_corridor","flame_wall",
    "ice_lance","healing_bloom","toxic_miasma","shield_deflect","blink_step",
    "ash_disintegration","iris_transition","checkerboard_wipe","radial_curtain","spectral_supernova",
};
inline constexpr std::array<Color,ids.size()> colors{{
    {255,57,109,255},{112,255,218,255},{98,255,155,255},{255,183,65,255},{57,167,255,255},
    {255,91,91,255},{105,190,255,255},{255,66,86,255},{131,255,195,255},{180,155,255,255},
    {255,206,97,255},{255,98,103,255},{97,234,255,255},{255,105,64,255},{118,252,201,255},
    {190,103,255,255},{94,255,236,255},{255,102,223,255},{255,183,100,255},{164,140,255,255},
    {255,93,32,255},{101,228,255,255},{255,197,68,255},{141,255,144,255},{196,87,255,255},
    {255,104,40,255},{156,223,255,255},{83,255,187,255},{201,128,255,255},{255,213,99,255},
    {188,222,237,255},{55,234,255,255},{232,160,255,255},{115,170,255,255},{73,255,205,255},
    {183,206,255,255},{255,137,53,255},{141,255,65,255},{83,255,232,255},{182,139,255,255},
    {71,191,255,255},{250,124,239,255},{250,68,180,255},{183,131,255,255},{255,93,40,255},
    {255,215,81,255},{145,195,255,255},{131,255,213,255},{250,84,221,255},{217,247,255,255},
    {105,184,255,255},{89,255,177,255},{156,127,255,255},{255,223,98,255},{87,255,172,255},
    {255,110,114,255},{244,200,95,255},{255,180,75,255},{183,159,255,255},{255,218,126,255},
    {255,177,61,255},{255,214,102,255},{127,187,255,255},{255,195,70,255},{89,238,255,255},
    {107,255,155,255},{255,227,117,255},{84,233,255,255},{255,139,87,255},{188,132,255,255},
    {74,241,206,255},{255,137,217,255},{255,65,91,255},{193,140,255,255},{255,229,133,255},
    {113,233,255,255},{255,121,215,255},{161,175,255,255},{112,217,255,255},{81,220,255,255},
    {255,137,72,255},{255,206,92,255},{255,163,91,255},{255,102,66,255},{209,155,255,255},
    {190,131,255,255},{150,85,255,255},{171,146,255,255},{87,191,255,255},{255,116,45,255},
    {168,237,255,255},{106,255,173,255},{164,255,79,255},{89,207,255,255},{230,163,255,255},
    {255,177,121,255},{191,141,255,255},{56,237,202,255},{255,105,164,255},{255,232,154,255},
}};
inline constexpr std::array<std::string_view,page_count> titles{"Classic juice","Procedural materials","Reactive UI & rewards","Combat & transitions"};
constexpr unsigned page(unsigned index) { return index/page_size; }
constexpr unsigned first(unsigned p) { return (p%page_count)*page_size; }
constexpr unsigned tile(unsigned p,unsigned x,unsigned y) {
    return first(p)+std::min(x,columns-1)+std::min(y,rows-1)*columns;
}
}
