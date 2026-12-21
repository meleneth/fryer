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
      end
    end
  end
end
