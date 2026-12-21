# frozen_string_literal: true
Fryer.define do
  recipe :critical_hit do
    scale ticks: 30, from: 1.75, to: 1, ease: :out_back
    shake ticks: 28, from: 19, to: 0, ease: :out_quad
    flash ticks: 14, from: 1, to: 0
    ring ticks: 54, from: 24, to: 150, ease: :out_quad, color: "#ff396d"
    burst ticks: 66, from: 0, to: 200, ease: :out_quad, color: "#ffcf55", count: 72
  end
  recipe :level_up do
    scale ticks: 76, from: 2.0, to: 1, ease: :out_back
    cycle ticks: 105, from: 0, to: 2
    ring ticks: 95, from: 30, to: 230, color: "#70ffda", ease: :out_quad
    ring at: 12, ticks: 83, from: 30, to: 200, color: "#bd65ff", ease: :out_quad
    burst ticks: 110, from: 0, to: 215, color: "#ffe657", count: 120, ease: :out_quad
    burst at: 14, ticks: 100, from: 0, to: 180, color: "#9c8bff", count: 100
  end
  recipe :perfect_pickup do
    scale ticks: 38, from: 1.65, to: 1, ease: :out_back
    cycle ticks: 56, from: 0.15, to: 0.75
    burst ticks: 65, from: 0, to: 135, color: "#62ff9b", count: 48, ease: :out_quad
    ring ticks: 45, from: 15, to: 105, color: "#53f9ff"
  end
end
