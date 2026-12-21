# frozen_string_literal: true

module Fryer
  VERSION = "0.5.0"
  KINDS = %i[scale shake flash cycle ring burst stretch_x stretch_y rotation rise glow fill opacity trail distortion chromatic dissolve counter shards confetti streaks].freeze
  EASES = %i[linear out_quad out_back in_quad in_out_cubic out_elastic out_bounce].freeze
  MAX_TICKS = 120 * 60
  MAX_PARAMETERS = 8
  MAX_DEPTH = 16
  Track = Struct.new(:kind, :start, :duration, :from, :to, :ease, :color, :count, keyword_init: true)
  Parameter = Struct.new(:name, :initial, :minimum, :maximum, keyword_init: true)
  Binding = Struct.new(:slot, :factor, :offset, keyword_init: true)
  Recipe = Struct.new(:name, :tracks, :parameters, keyword_init: true)

  def self.identifier(name)
    value = name.to_s.dup
    raise ArgumentError, "invalid identifier: #{value}" unless /\A[a-z][a-z0-9_]*\z/.match?(value)
    value.freeze
  end

  def self.number(value)
    unless value.is_a?(Numeric) && value.real? && value.finite? && value.abs <= 10_000
      raise ArgumentError, "invalid numeric value: #{value.inspect}"
    end
    value.to_f
  end

  class Author
    attr_reader :recipes

    def initialize
      @recipes = []
      @fragments = {}
    end

    def kit(name)
      Kits.install(self, name)
    end

    # Fragments are author-time composition, not runtime code.
    def fragment(name, &block)
      name = Fryer.identifier(name)
      raise ArgumentError, "duplicate fragment: #{name}" if @fragments.key?(name)
      raise ArgumentError, "fragment requires a block" unless block
      @fragments[name] = block
    end

    def recipe(name, &block)
      name = Fryer.identifier(name)
      raise ArgumentError, "duplicate recipe: #{name}" if recipes.any? { |r| r.name == name }
      builder = RecipeBuilder.new(fragments: @fragments)
      builder.instance_eval(&block)
      raise ArgumentError, "empty recipe: #{name}" if builder.tracks.empty?
      recipes << Recipe.new(name: name, tracks: builder.tracks.freeze, parameters: builder.parameters.freeze).freeze
    end
  end

  class RecipeBuilder
    attr_reader :tracks, :parameters, :extent

    def initialize(fragments:, tracks: [], parameters: [], origin: 0, mode: :parallel, depth: 0)
      @fragments, @tracks, @parameters = fragments, tracks, parameters
      @origin, @mode, @depth = origin, mode, depth
      @extent = 0
    end

    def param(name, default:, min:, max:)
      raise ArgumentError, "parameters must be declared at recipe root" unless @depth.zero?
      name = Fryer.identifier(name)
      raise ArgumentError, "duplicate parameter: #{name}" if parameters.any? { |p| p.name == name }
      raise ArgumentError, "parameter budget exceeded" if parameters.size >= MAX_PARAMETERS
      initial, minimum, maximum = [default, min, max].map { |v| Fryer.number(v) }
      raise ArgumentError, "invalid parameter bounds" unless minimum <= initial && initial <= maximum
      parameters << Parameter.new(name: name, initial: initial, minimum: minimum, maximum: maximum).freeze
    end

    def bind(name, scale: 1, offset: 0)
      slot = parameters.index { |p| p.name == name.to_s }
      raise ArgumentError, "unknown parameter: #{name}" unless slot
      Binding.new(slot: slot, factor: Fryer.number(scale), offset: Fryer.number(offset)).freeze
    end

    def parallel(at: 0, &block)
      group(:parallel, at, {}, block)
    end

    def sequence(at: 0, &block)
      group(:sequence, at, {}, block)
    end

    def wait(ticks)
      raise ArgumentError, "wait belongs inside a sequence" unless @mode == :sequence
      validate_ticks(ticks)
      place(0, ticks)
    end

    def use(name, at: 0, **args)
      block = @fragments.fetch(name.to_s) { raise ArgumentError, "unknown fragment: #{name}" }
      group(:parallel, at, args, block)
    end

    KINDS.each do |kind|
      define_method(kind) do |at: 0, ticks:, from:, to:, ease: :linear, color: "#ffffff", count: nil|
        validate_ticks(ticks)
        from, to = [from, to].map { |v| endpoint(v) }
        raise ArgumentError, "invalid ease" unless EASES.include?(ease)
        raise ArgumentError, "invalid color" unless color.is_a?(String) && /\A#[0-9a-fA-F]{6}\z/.match?(color)
        emitter = %i[burst shards confetti streaks].include?(kind)
        count = emitter ? 24 : 0 if count.nil?
        unless count.is_a?(Integer) && (emitter ? (1..256).cover?(count) : count.zero?)
          raise ArgumentError, "invalid particle count"
        end
        raise ArgumentError, "recipe track budget exceeded" if tracks.size >= 64
        start = place(at, ticks)
        tracks << Track.new(kind: kind, start: start, duration: ticks, from: from, to: to,
                            ease: ease, color: color.delete_prefix("#").scan(/../).map { |v| v.to_i(16) }.freeze, count: count).freeze
      end
    end

    private

    def validate_ticks(value, allow_zero: false)
      unless value.is_a?(Integer) && value >= (allow_zero ? 0 : 1) && value <= MAX_TICKS
        raise ArgumentError, "invalid tick count: #{value}"
      end
    end

    def base(at)
      validate_ticks(at, allow_zero: true)
      (@mode == :sequence ? @extent : 0) + at
    end

    def place(at, length)
      local = base(at)
      raise ArgumentError, "timeline exceeds #{MAX_TICKS} ticks" if @origin + local + length > MAX_TICKS
      @extent = [@extent, local + length].max
      @origin + local
    end

    def group(mode, at, args, block)
      raise ArgumentError, "timeline nesting budget exceeded" if @depth >= MAX_DEPTH
      raise ArgumentError, "timeline requires a block" unless block
      local = base(at)
      child = RecipeBuilder.new(fragments: @fragments, tracks: tracks, parameters: parameters,
                                origin: @origin + local, mode: mode, depth: @depth + 1)
      child.instance_exec(**args, &block)
      place(at, child.extent)
    end

    def endpoint(value)
      return Fryer.number(value) unless value.is_a?(Binding)
      p = parameters.fetch(value.slot)
      [p.minimum, p.maximum].each { |v| Fryer.number(v * value.factor + value.offset) }
      value
    end
  end

  def self.define(&block)
    author = Author.new
    author.instance_eval(&block)
    author.recipes.freeze
  end

  def self.scalar(value)
    return "#{value}f" unless value.is_a?(Binding)
    "Scalar{#{value.offset}f, #{value.slot}, #{value.factor}f}"
  end

  def self.compile(recipes)
    lines = ["// Generated by Fryer #{VERSION}; do not edit.", "#pragma once", '#include "fryer/runtime.hpp"',
             "namespace fryer::generated {"]
    recipes.each do |recipe|
      lines << "inline constexpr std::array<Parameter, #{recipe.parameters.size}> params_#{recipe.name}{{"
      recipe.parameters.each { |p| lines << "  {\"#{p.name}\", #{p.initial}f, #{p.minimum}f, #{p.maximum}f}," }
      lines << "}};"
      lines << "inline constexpr std::array<Track, #{recipe.tracks.size}> tracks_#{recipe.name}{{"
      recipe.tracks.each do |t|
        lines << "  {Kind::#{t.kind}, #{t.start}, #{t.duration}, #{scalar(t.from)}, #{scalar(t.to)}, Ease::#{t.ease}, {#{t.color.join(', ')}, 255}, #{t.count}},"
      end
      lines << "}};"
    end
    lines << "inline constexpr std::array<Recipe, #{recipes.size}> recipes{{"
    recipes.each { |r| lines << "  {\"#{r.name}\", tracks_#{r.name}, params_#{r.name}}," }
    lines << "}};" << "}" << ""
    lines.join("\n")
  end
end

require_relative "fryer/kits"
