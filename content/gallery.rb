# frozen_string_literal: true
Fryer.define do
  fragment :fireworks do |color:, radius:, count:|
    parallel do
      ring ticks: 64, from: 18, to: radius, ease: :out_quad, color: color
      burst ticks: 78, from: 0, to: radius, ease: :out_quad, color: color, count: count
      glow ticks: 45, from: 2, to: 0, ease: :out_quad
    end
  end

  fragment :rubber_pop do
    sequence do
      parallel do
        stretch_x ticks: 8, from: 1, to: 1.30, ease: :in_quad
        stretch_y ticks: 8, from: 1, to: 0.68, ease: :in_quad
      end
      parallel do
        stretch_x ticks: 32, from: 1.30, to: 1, ease: :out_back
        stretch_y ticks: 32, from: 0.68, to: 1, ease: :out_back
      end
    end
  end

  recipe :critical_hit do
    param :power, default: 1, min: 0.5, max: 2
    parallel do
      scale ticks: 30, from: 1.75, to: 1, ease: :out_back
      shake ticks: 28, from: bind(:power, scale: 19), to: 0, ease: :out_quad
      flash ticks: 14, from: 1, to: 0
      use :fireworks, color: "#ff396d", radius: bind(:power, scale: 130), count: 64
      use :fireworks, at: 10, color: "#ffcf55", radius: 185, count: 72
      rotation ticks: 32, from: -0.2, to: 0, ease: :out_back
    end
  end

  recipe :level_up do
    param :power, default: 1, min: 0.5, max: 2
    parallel do
      scale ticks: 76, from: 2.0, to: 1, ease: :out_back
      cycle ticks: 105, from: 0, to: 2
      rise ticks: 76, from: -35, to: 0, ease: :out_back
      use :fireworks, color: "#70ffda", radius: bind(:power, scale: 150), count: 90
      sequence do
        wait 15
        use :fireworks, color: "#bd65ff", radius: 190, count: 90
        use :fireworks, color: "#ffe657", radius: 205, count: 110
      end
    end
  end

  recipe :perfect_pickup do
    parallel do
      use :rubber_pop
      scale ticks: 38, from: 1.65, to: 1, ease: :out_back
      cycle ticks: 56, from: 0.15, to: 0.75
      rotation ticks: 65, from: 0, to: 6.283185, ease: :out_quad
      use :fireworks, color: "#62ff9b", radius: 135, count: 48
    end
  end

  recipe :combo_overload do
    param :power, default: 1, min: 0.5, max: 2
    parallel do
      use :rubber_pop
      scale ticks: 48, from: bind(:power, scale: 0.5, offset: 1), to: 1, ease: :out_back
      cycle ticks: 120, from: 0, to: 3
      shake ticks: 40, from: bind(:power, scale: 12), to: 0
      use :fireworks, color: "#ff6d00", radius: bind(:power, scale: 105), count: 80
      use :fireworks, at: 18, color: "#ffed83", radius: 125, count: 64
    end
  end

  recipe :turbo_ignition do
    param :power, default: 1, min: 0.5, max: 2
    sequence do
      parallel do
        stretch_x ticks: 12, from: 1, to: 0.72, ease: :in_quad
        stretch_y ticks: 12, from: 1, to: 1.3, ease: :in_quad
        glow ticks: 12, from: 0, to: 2
      end
      parallel do
        stretch_x ticks: 42, from: 1.9, to: 1, ease: :out_back
        stretch_y ticks: 42, from: 0.56, to: 1, ease: :out_back
        shake ticks: 36, from: 14, to: 0
        flash ticks: 12, from: 1, to: 0
        use :fireworks, color: "#39a7ff", radius: bind(:power, scale: 180), count: 128
        use :fireworks, at: 16, color: "#dafcff", radius: 150, count: 64
      end
    end
  end

  recipe :big_red_button do
    sequence do
      use :rubber_pop
      parallel do
        glow ticks: 55, from: 2, to: 0
        scale ticks: 34, from: 1.15, to: 1, ease: :out_back
        use :fireworks, color: "#ff5b5b", radius: 150, count: 70
        use :fireworks, at: 6, color: "#ffbe75", radius: 100, count: 40
      end
    end
  end
end
