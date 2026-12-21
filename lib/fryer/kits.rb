# frozen_string_literal: true

module Fryer
  # Optional namespaced fragment collection. Import once per authoring file.
  # All scalar endpoints may be customized per use, including runtime bindings.
  module Kits
    def self.install(author, name)
      raise ArgumentError, "unknown kit: #{name}" unless name.to_s == "juice"
      author.instance_eval do
        fragment :fryer_impact do |color:, radius:, strength:, count: 48|
          parallel do
            shake ticks: 28, from: strength, to: 0, ease: :out_quad
            flash ticks: 12, from: 0.75, to: 0
            chromatic ticks: 36, from: 0.9, to: 0, ease: :out_quad
            distortion ticks: 44, from: 1, to: 0, ease: :out_quad
            ring ticks: 54, from: 16, to: radius, ease: :out_quad, color: color
            streaks ticks: 44, from: 12, to: radius, ease: :out_quad, color: color, count: count
          end
        end

        fragment :fryer_fracture do |color:, radius:, count: 64|
          parallel do
            shards ticks: 110, from: 20, to: radius, ease: :out_quad, color: color, count: count
            ring ticks: 65, from: 24, to: radius, ease: :out_quad, color: color
            flash ticks: 15, from: 0.7, to: 0
            chromatic ticks: 50, from: 0.85, to: 0
          end
        end

        fragment :fryer_confetti do |color:, radius:, count: 80|
          parallel do
            confetti ticks: 165, from: 12, to: radius, ease: :out_quad, color: color, count: count
            ring ticks: 70, from: 20, to: radius, ease: :out_quad, color: color
            glow ticks: 95, from: 2, to: 0, ease: :out_quad
          end
        end

        fragment :fryer_elastic do |from_scale: 0.4, ticks: 60|
          parallel do
            scale ticks: ticks, from: from_scale, to: 1, ease: :out_elastic
            stretch_x ticks: ticks, from: 0.6, to: 1, ease: :out_elastic
            stretch_y ticks: ticks, from: 1.38, to: 1, ease: :out_elastic
            rotation ticks: ticks, from: -0.18, to: 0, ease: :out_elastic
          end
        end

        fragment :fryer_meter_damage do |previous:, current:|
          parallel do
            fill ticks: 78, from: previous, to: current, ease: :out_quad
            stretch_y ticks: 55, from: 1.7, to: 1, ease: :out_elastic
            shake ticks: 24, from: 9, to: 0, ease: :out_quad
            flash ticks: 18, from: 0.9, to: 0, ease: :out_quad
            glow ticks: 52, from: 2, to: 0, ease: :out_quad
            distortion ticks: 54, from: 1, to: 0, ease: :out_quad
          end
        end

        fragment :fryer_meter_gain do |previous:, current:|
          parallel do
            fill ticks: 68, from: previous, to: current, ease: :out_quad
            stretch_y ticks: 65, from: 1.5, to: 1, ease: :out_elastic
            flash ticks: 24, from: 0.6, to: 0, ease: :out_quad
            glow ticks: 65, from: 2, to: 0, ease: :out_quad
          end
        end

        fragment :fryer_pickup_beacon do |strength: 1|
          sequence do
            parallel do
              scale ticks: 60, from: 1, to: 1.13, ease: :in_out_cubic
              glow ticks: 60, from: 0.2, to: strength, ease: :in_out_cubic
            end
            parallel do
              scale ticks: 60, from: 1.13, to: 1, ease: :in_out_cubic
              glow ticks: 60, from: strength, to: 0.2, ease: :in_out_cubic
            end
          end
        end

        fragment :fryer_pickup_collect do |strength: 2|
          parallel do
            scale ticks: 100, from: 0.45, to: 1, ease: :out_elastic
            glow ticks: 100, from: strength, to: 0, ease: :out_quad
            flash ticks: 24, from: 0.8, to: 0, ease: :out_quad
          end
        end

        fragment :fryer_incoming_warning do |urgency:|
          parallel do
            scale ticks: 120, from: 0.85, to: 1.1, ease: :in_out_cubic
            glow ticks: 120, from: 0.2, to: urgency, ease: :out_quad
          end
        end

        fragment :fryer_gravity do |color:, radius:, strength:, count: 70|
          sequence do
            parallel do
              ring ticks: 48, from: radius, to: 10, ease: :in_quad, color: color
              distortion ticks: 48, from: 0, to: 1, ease: :in_quad
              scale ticks: 48, from: 1, to: 0.35, ease: :in_quad
            end
            parallel do
              use :fryer_impact, color: color, radius: radius, strength: strength, count: count
              scale ticks: 56, from: 1.9, to: 1, ease: :out_elastic
              shards ticks: 100, from: 12, to: radius, ease: :out_quad, color: color, count: count
            end
          end
        end
        # Shader showcase fragments are independently reusable in gameplay recipes.
        fragment :fryer_scene_heat do |color:, power:|
          distortion ticks: 156, from: power, to: 0.15, ease: :out_quad
          cycle ticks: 156, from: 0.01, to: 0.16
          fill ticks: 156, from: 0.25, to: 1, ease: :out_quad
        end
        fragment :fryer_scene_flow do |color:, power:|
          distortion ticks: 180, from: power, to: 0.2, ease: :in_out_cubic
          fill ticks: 180, from: 0, to: 1
          chromatic ticks: 180, from: 0.3, to: 0
        end
        fragment :fryer_scene_crystal do |color:, power:|
          fill ticks: 154, from: 0, to: 1, ease: :out_quad
          chromatic ticks: 154, from: power, to: 0
          rotation ticks: 154, from: -0.24, to: 0.24, ease: :in_out_cubic
          shards at: 25, ticks: 120, from: 10, to: 150, color: color, count: 30, ease: :out_quad
        end
        fragment :fryer_scene_reveal do |color:, power:|
          fill ticks: 150, from: 0, to: 1, ease: :in_out_cubic
          flash ticks: 28, from: power, to: 0, ease: :out_quad
        end
        fragment :fryer_scene_scan do |color:, power:|
          fill ticks: 154, from: 0, to: 1
          chromatic ticks: 154, from: power, to: 0.1
          dissolve ticks: 154, from: 0.25, to: 0
        end
        fragment :fryer_scene_glitch do |color:, power:|
          chromatic ticks: 148, from: power, to: 0, ease: :out_bounce
          distortion ticks: 148, from: 0.85, to: 0, ease: :out_quad
          dissolve ticks: 148, from: 0.65, to: 0
        end
        fragment :fryer_scene_charge do |color:, power:|
          sequence do
            parallel do
              fill ticks: 110, from: 0, to: 1, ease: :in_quad
              distortion ticks: 110, from: 0, to: power, ease: :in_quad
            end
            parallel do
              flash ticks: 18, from: 0.75, to: 0
              ring ticks: 50, from: 28, to: 195, ease: :out_quad, color: color
            end
          end
        end
        fragment :fryer_scene_meter do |color:, power:|
          fill ticks: 144, from: 0.14, to: 1, ease: :in_out_cubic
          counter ticks: 144, from: 14, to: 100, ease: :in_out_cubic
          stretch_y ticks: 35, from: 0.88, to: 1, ease: :out_elastic
          flash at: 105, ticks: 35, from: 0.55, to: 0, ease: :out_quad
        end
        fragment :fryer_scene_countdown do |color:, power:|
          fill ticks: 144, from: 1, to: 0
          counter ticks: 144, from: 12, to: 0
          glow at: 110, ticks: 34, from: power, to: 0, ease: :out_bounce
        end
        fragment :fryer_scene_score do |color:, power:|
          counter ticks: 154, from: 12, to: 9876, ease: :out_quad
          use :fryer_elastic, from_scale: 0.45, ticks: 78
          use :fryer_confetti, at: 70, color: color, radius: 155, count: 42
        end
        fragment :fryer_scene_reward do |color:, power:|
          use :fryer_elastic, from_scale: 0.35, ticks: 85
          use :fryer_confetti, at: 38, color: color, radius: 195, count: 50
          fill ticks: 165, from: 0, to: 1, ease: :out_quad
          counter ticks: 165, from: 1, to: 99, ease: :out_quad
        end
        fragment :fryer_scene_flip do |color:, power:|
          fill ticks: 154, from: 0, to: 1, ease: :in_out_cubic
          chromatic ticks: 154, from: 0.35, to: 0
          glow ticks: 154, from: 0.2, to: power, ease: :out_quad
        end
        fragment :fryer_scene_toast do |color:, power:|
          sequence do
            parallel do
              rise ticks: 28, from: -80, to: 0, ease: :out_back
              opacity ticks: 28, from: 0, to: 1
            end
            wait 96
            parallel do
              rise ticks: 30, from: 0, to: 70, ease: :in_quad
              opacity ticks: 30, from: 1, to: 0
            end
          end
        end
        fragment :fryer_scene_focus do |color:, power:|
          fill ticks: 148, from: 0, to: 1, ease: :out_quad
          ring ticks: 65, from: 12, to: 100, color: color, ease: :out_quad
          scale ticks: 48, from: 1.2, to: 1, ease: :out_elastic
        end
        fragment :fryer_scene_break do |color:, power:|
          use :fryer_fracture, color: color, radius: 210, count: 65
          dissolve ticks: 140, from: 0, to: 1, ease: :out_quad
          shake ticks: 35, from: power, to: 0
          fill ticks: 140, from: 0, to: 1
        end
        fragment :fryer_scene_spin do |color:, power:|
          fill ticks: 168, from: 0, to: 1, ease: :out_quad
          counter ticks: 168, from: 1, to: 8, ease: :out_quad
          use :fryer_confetti, at: 126, color: color, radius: 120, count: 36
        end
        fragment :fryer_scene_impact do |color:, power:|
          use :fryer_impact, color: color, radius: 205, strength: 14, count: 42
          distortion ticks: 120, from: power, to: 0, ease: :out_quad
          fill ticks: 120, from: 0, to: 1, ease: :out_quad
        end
        fragment :fryer_scene_slash do |color:, power:|
          fill ticks: 98, from: 0, to: 1, ease: :out_quad
          streaks ticks: 72, from: 6, to: 210, ease: :out_quad, color: color, count: 36
          chromatic ticks: 98, from: power, to: 0
          flash ticks: 18, from: 0.55, to: 0
        end
        fragment :fryer_scene_dash do |color:, power:|
          trail ticks: 120, from: 280, to: 0, ease: :out_quad
          distortion ticks: 120, from: power, to: 0, ease: :out_quad
          fill ticks: 120, from: 0, to: 1
          streaks ticks: 100, from: 25, to: 245, ease: :out_quad, color: color, count: 48
        end
        fragment :fryer_scene_collapse do |color:, power:|
          use :fryer_gravity, color: color, radius: 210, strength: 16, count: 52
          distortion ticks: 145, from: power, to: 0, ease: :out_quad
          fill ticks: 145, from: 0, to: 1, ease: :in_out_cubic
        end
        fragment :fryer_scene_wipe do |color:, power:|
          sequence do
            fill ticks: 65, from: 0, to: 1, ease: :in_out_cubic
            fill ticks: 28, from: 1, to: 1
            fill ticks: 65, from: 1, to: 0, ease: :in_out_cubic
          end
        end
      end
    end
  end
end
