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
check recipes.size == 3
check Fryer.compile(recipes) == Fryer.compile(recipes)
check Fryer.compile(recipes).include?("tracks_critical_hit")
rejects { Fryer.define { recipe(:bad) { ring ticks: 0, from: 1, to: 2 } } }
rejects { Fryer.define { recipe(:bad) { burst ticks: 1, from: 1, to: 2, count: 257 } } }
rejects { Fryer.define { recipe("bad!") { } } }
rejects { Fryer.define { recipe(:bad) { scale ticks: 2, from: Float::NAN, to: 1 } } }
puts "Fryer compiler: all checks passed"
