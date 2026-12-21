# frozen_string_literal: true
require_relative "lib/fryer"
Gem::Specification.new do |s|
  s.name = "fryer"
  s.version = Fryer::VERSION
  s.summary = "Compile game-feel recipes into C++20 data"
  s.authors = ["Fryer contributors"]
  s.files = Dir["lib/**/*.rb", "exe/fryer", "README.md", "shaders/**/*"]
  s.bindir = "exe"
  s.executables = ["fryer"]
  s.required_ruby_version = ">= 3.3"
end
