require_relative "../lib/fryer"
def check(value)
  raise "compiler assertion failed" unless value
end
def rejects
  yield
  raise "expected ArgumentError"
rescue ArgumentError
  true
end
path = File.expand_path("../content/gallery.rb", __dir__)
recipes = eval(File.read(path), TOPLEVEL_BINDING, path)
check recipes.size == 100
check recipes.map(&:name).uniq.size == 100
check recipes[25].name == "molten_basalt"
check recipes[50].name == "segmented_armor"
check recipes[75].name == "crescent_slash"
check recipes.last.name == "spectral_supernova"
check Fryer.compile(recipes) == Fryer.compile(recipes)
check Fryer.compile(recipes).include?("tracks_critical_hit")
fixture = Fryer.define do
  fragment :pulse do |value:|
    ring ticks: 5, from: 0, to: value
  end
  recipe :nested do
    param :power, default: 1, min: 0.5, max: 2
    sequence at: 3 do
      wait 2
      parallel do
        use :pulse, value: bind(:power, scale: 10)
        scale at: 2, ticks: 11, from: 2, to: 1
      end
      shake ticks: 4, from: 8, to: 0
    end
    flash ticks: 2, from: 1, to: 0
  end
end
check fixture.first.tracks.map(&:start) == [5, 7, 18, 0]
check fixture.first.tracks.map(&:duration) == [5, 11, 4, 2]
check Fryer.compile(fixture).include?("Scalar{0.0f, 0, 10.0f}")
check Fryer.compile(fixture).include?('{"power", 1.0f, 0.5f, 2.0f}')
rejects { Fryer.define { recipe(:bad) { ring ticks: 0, from: 1, to: 2 } } }
rejects { Fryer.define { recipe(:bad) { burst ticks: 1, from: 1, to: 2, count: 257 } } }
rejects { Fryer.define { recipe("bad!") { } } }
rejects { Fryer.define { recipe(:bad) { scale ticks: 2, from: Float::NAN, to: 1 } } }
rejects { Fryer.define { recipe(:bad) { wait 2 } } }
rejects { Fryer.define { recipe(:bad) { scale ticks: 1, from: bind(:missing), to: 1 } } }
rejects { Fryer.define { recipe(:bad) { param :p, default: 2, min: 0, max: 1 } } }
rejects { Fryer.define { recipe(:bad) { sequence { wait 7200; scale ticks: 1, from: 1, to: 2 } } } }
rejects { Fryer.define { fragment(:loop) { use :loop }; recipe(:bad) { use :loop } } }
rejects { Fryer.define { recipe(:bad) { param :p, default: 1, min: 0, max: 2; scale ticks: 1, from: bind(:p, scale: 10000), to: 1 } } }
kit_fixture = Fryer.define do
  kit :juice
  recipe :personalized do
    param :force, default: 1, min: 0.5, max: 2
    parallel do
      use :fryer_elastic, from_scale: 0.5, ticks: 70
      use :fryer_impact, color: "#ff0099", radius: bind(:force, scale: 180), strength: 9
      use :fryer_confetti, at: 20, color: "#00ffff", radius: 260, count: 35
    end
  end
end
check kit_fixture.first.tracks.any? { |t| t.kind == :streaks }
check kit_fixture.first.tracks.any? { |t| t.kind == :confetti && t.start == 20 && t.count == 35 }
check kit_fixture.first.tracks.any? { |t| t.ease == :out_elastic }
rejects { Fryer.define { kit :missing } }
rejects { Fryer.define { recipe(:bad) { confetti ticks: 5, from: 0, to: 100, count: 257 } } }

cue_fixture = Fryer.define do
  kit :juice
  recipe :beacon do
    use :fryer_pickup_beacon, strength: 1.3
  end
  recipe :collect do
    use :fryer_pickup_collect
  end
  recipe :incoming do
    param :urgency, default: 0, min: 0, max: 1
    use :fryer_incoming_warning, urgency: bind(:urgency)
  end
end
check cue_fixture[0].tracks.any? { |t| t.kind == :scale && t.start == 60 }
check cue_fixture[1].tracks.any? { |t| t.kind == :flash }
check cue_fixture[2].tracks.any? { |t| t.kind == :glow }
puts "Fryer compiler: all checks passed"
