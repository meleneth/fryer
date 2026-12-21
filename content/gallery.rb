# frozen_string_literal: true
require_relative "gallery_pages"
Fryer.define do
  kit :juice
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
      counter ticks: 120, from: 12, to: bind(:power, scale: 42), ease: :out_quad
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
  # UI feedback and progression. Fill is an application-facing, normalized channel.
  recipe :shield_break do
    parallel do
      shake ticks: 32, from: 22, to: 0, ease: :out_quad
      fill ticks: 40, from: 1, to: 0, ease: :out_quad
      flash ticks: 12, from: 1, to: 0
      use :fireworks, color: "#69beff", radius: 150, count: 112
      opacity at: 12, ticks: 75, from: 1, to: 0
    end
  end

  recipe :health_damage do
    param :power, default: 1, min: 0.5, max: 2
    parallel do
      shake ticks: 30, from: 9, to: 0
      fill ticks: 90, from: 1, to: bind(:power, scale: -0.35, offset: 1), ease: :out_quad
      flash ticks: 14, from: 0.8, to: 0
      glow ticks: 55, from: 1.5, to: 0
    end
  end

  recipe :experience_gain do
    sequence do
      parallel do
        fill ticks: 78, from: 0.2, to: 1, ease: :in_out_cubic
        glow ticks: 78, from: 0.1, to: 1.5
      end
      parallel do
        use :rubber_pop
        fill ticks: 90, from: 1, to: 1
        use :fireworks, color: "#83ffc3", radius: 145, count: 90
      end
    end
  end

  recipe :cooldown_ready do
    sequence do
      fill ticks: 100, from: 0, to: 1, ease: :linear
      parallel do
        glow ticks: 55, from: 2, to: 0
        use :rubber_pop
        use :fireworks, color: "#b49bff", radius: 100, count: 48
      end
    end
  end

  recipe :rare_loot do
    parallel do
      rise ticks: 70, from: -52, to: 0, ease: :out_back
      rotation ticks: 95, from: -0.18, to: 0, ease: :out_back
      glow ticks: 130, from: 2, to: 0.4
      use :fireworks, color: "#ffce61", radius: 165, count: 96
      use :fireworks, at: 25, color: "#ff94ff", radius: 125, count: 64
    end
  end

  recipe :floating_damage do
    param :power, default: 1, min: 0.5, max: 2
    parallel do
      scale ticks: 40, from: bind(:power, scale: 0.6, offset: 1), to: 1, ease: :out_back
      counter ticks: 96, from: bind(:power, scale: 420), to: bind(:power, scale: 420)
      rise ticks: 96, from: 0, to: 120, ease: :out_quad
      opacity at: 42, ticks: 54, from: 1, to: 0
      shake ticks: 12, from: 9, to: 0
      use :fireworks, color: "#ff6267", radius: 80, count: 25
    end
  end

  recipe :dash_afterimage do
    parallel do
      trail ticks: 48, from: 300, to: 0, ease: :out_quad
      stretch_x ticks: 48, from: 1.9, to: 1, ease: :out_back
      stretch_y ticks: 48, from: 0.6, to: 1, ease: :out_back
      glow ticks: 48, from: 1.9, to: 0
      use :fireworks, color: "#61eaff", radius: 120, count: 32
    end
  end

  recipe :danger_telegraph do
    sequence do
      parallel do
        fill ticks: 96, from: 0, to: 1
        glow ticks: 96, from: 0, to: 2
        ring ticks: 96, from: 150, to: 30, color: "#ff6940"
      end
      parallel do
        shake ticks: 24, from: 15, to: 0
        use :fireworks, color: "#ff6940", radius: 220, count: 100
      end
    end
  end

  recipe :notification do
    sequence do
      parallel do
        rise ticks: 28, from: -35, to: 0, ease: :out_back
        opacity ticks: 18, from: 0, to: 1
        scale ticks: 28, from: 0.8, to: 1, ease: :out_back
      end
      wait 80
      parallel do
        rise ticks: 26, from: 0, to: 25, ease: :in_quad
        opacity ticks: 26, from: 1, to: 0
      end
    end
  end

  recipe :screen_wipe do
    sequence do
      fill ticks: 45, from: 0, to: 1, ease: :in_out_cubic
      fill ticks: 12, from: 1, to: 1
      fill ticks: 45, from: 1, to: 0, ease: :in_out_cubic
    end
  end

  # These channels are consumed by the optional SDL GPU shader gallery.
  recipe :plasma_aura do
    parallel do
      glow ticks: 145, from: 2, to: 0.3
      distortion ticks: 145, from: 1, to: 0
      chromatic ticks: 145, from: 0.9, to: 0
      cycle ticks: 145, from: 0, to: 2
      use :fireworks, color: "#5effec", radius: 160, count: 70
    end
  end

  recipe :chromatic_shockwave do
    parallel do
      distortion ticks: 120, from: 1, to: 0
      chromatic ticks: 120, from: 1, to: 0
      glow ticks: 120, from: 1.4, to: 0
      fill ticks: 120, from: 0, to: 1, ease: :out_quad
      use :fireworks, color: "#ff66df", radius: 210, count: 96
    end
  end

  recipe :pixel_dissolve do
    parallel do
      dissolve ticks: 150, from: 0, to: 1
      glow ticks: 150, from: 0.8, to: 1.6
      opacity at: 100, ticks: 50, from: 1, to: 0
      use :fireworks, color: "#ffb764", radius: 135, count: 48
    end
  end

  recipe :vortex_portal do
    parallel do
      distortion ticks: 150, from: 1, to: 0.1
      chromatic ticks: 150, from: 0.8, to: 0.2
      rotation ticks: 150, from: 0, to: 6.283185
      glow ticks: 150, from: 2, to: 0.3
      cycle ticks: 150, from: 0.6, to: 1.6
      use :fireworks, color: "#a48cff", radius: 155, count: 84
    end
  end
  # These are compositions of the reusable juice kit, not gallery-only logic.
  recipe :comic_slam do
    param :power, default: 1, min: 0.5, max: 2
    sequence do
      parallel do
        scale ticks: 14, from: 0.65, to: 1.4, ease: :in_quad
        stretch_x ticks: 14, from: 1.3, to: 0.75
        stretch_y ticks: 14, from: 0.6, to: 1.4
      end
      parallel do
        use :fryer_impact, color: "#ff6c24", radius: bind(:power, scale: 235), strength: bind(:power, scale: 26), count: 62
        use :fryer_impact, at: 8, color: "#fff1a0", radius: 170, strength: 9, count: 44
        scale ticks: 60, from: 1.75, to: 1, ease: :out_elastic
        stretch_y ticks: 60, from: 0.63, to: 1, ease: :out_elastic
        counter ticks: 90, from: 99, to: 999, ease: :out_bounce
      end
    end
  end

  recipe :prism_shatter do
    param :power, default: 1, min: 0.5, max: 2
    parallel do
      use :fryer_fracture, color: "#65e4ff", radius: bind(:power, scale: 260), count: 75
      use :fryer_fracture, at: 12, color: "#bc84ff", radius: 190, count: 60
      use :fryer_impact, color: "#e8ffff", radius: 215, strength: 16, count: 32
      scale ticks: 62, from: 1.2, to: 1, ease: :out_bounce
      dissolve ticks: 130, from: 0, to: 1, ease: :out_quad
    end
  end

  recipe :jackpot_confetti do
    param :power, default: 1, min: 0.5, max: 2
    parallel do
      use :fryer_elastic, from_scale: 0.25, ticks: 75
      use :fryer_confetti, color: "#ffc544", radius: bind(:power, scale: 245), count: 70
      use :fryer_confetti, at: 16, color: "#ff4db3", radius: 290, count: 65
      use :fryer_confetti, at: 32, color: "#60ffc0", radius: 240, count: 64
      counter ticks: 185, from: 5, to: 9999, ease: :out_quad
    end
  end

  recipe :elastic_badge do
    sequence do
      use :fryer_elastic, from_scale: 0.15, ticks: 80
      parallel do
        use :fryer_impact, color: "#aaff9f", radius: 180, strength: 5, count: 38
        scale ticks: 50, from: 1.2, to: 1, ease: :out_bounce
      end
    end
  end

  recipe :gravity_burst do
    param :power, default: 1, min: 0.5, max: 2
    parallel do
      use :fryer_gravity, color: "#c457ff", radius: bind(:power, scale: 245), strength: bind(:power, scale: 20), count: 72
      use :fryer_fracture, at: 55, color: "#8df5ff", radius: 210, count: 44
      cycle ticks: 148, from: 0.7, to: 1.3
    end
  end

  Fryer::GalleryPages.install(self)

end
