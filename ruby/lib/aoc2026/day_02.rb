# frozen_string_literal: true

module Aoc2026
  # Day 2: Fulminating Farmland.
  #
  # Learning-oriented, idiomatic Ruby solution.
  #
  # Puzzle
  # ------
  # A robot follows a color word on a circular ring of waypoints "roygbv"
  # (red, orange, yellow, green, blue, violet), moving clockwise to the next
  # waypoint of that color (a full lap of 6 if already on it).
  # - Part 1: total distance for the program as written.
  # - Part 2: reorder the same instructions to maximize total distance.
  #
  # Key Ruby ideas demonstrated
  # ---------------------------
  # - Strings in Ruby are sequences of characters: `each_char` iterates them.
  # - Constants like COLORS and INDEX_OF model fixed puzzle tables cleanly.
  # - `Hash.new(0)` creates a hash whose default value for missing keys is 0,
  #   which is Ruby's idiomatic "counter" pattern (simpler than a separate
  #   frequency class and avoids mutating nested lookups).
  # - `max_by` with a block expresses "pick the best candidate by this score".
  module Day02
    COLORS = "roygbv"
    RING_SIZE = COLORS.length
    INDEX_OF = COLORS.chars.each_with_index.to_h.freeze

    module_function

    def parse_program(text)
      text.gsub(/\s/, "")
    end

    # Clockwise distance on the ring from current index to target index.
    # Modulo returns 0 when already there; puzzle rule says full lap (6).
    def clockwise_step(current, target)
      step = (target - current) % RING_SIZE
      step.zero? ? RING_SIZE : step
    end

    def part1(text)
      position = 0
      distance = 0
      parse_program(text).each_char do |ch|
        target = INDEX_OF[ch]
        raise ArgumentError, "Unknown waypoint color: #{ch.inspect}" if target.nil?

        distance += clockwise_step(position, target)
        position = target
      end
      distance
    end

    def part2(text)
      program = parse_program(text)
      # Validate early (mirrors Part 1's behavior on unknown colors).
      program.each_char do |ch|
        raise ArgumentError, "Unknown waypoint color: #{ch.inspect}" unless INDEX_OF.key?(ch)
      end

      # Hash.new(0) is the idiomatic Ruby counting hash: missing keys read as 0.
      remaining = Hash.new(0)
      program.each_char { |ch| remaining[ch] += 1 }

      position = 0
      distance = 0
      loop do
        candidates = COLORS.chars.select { |c| remaining[c] > 0 }
        break if candidates.empty?

        best_color = candidates.max_by { |c| clockwise_step(position, INDEX_OF[c]) }
        target = INDEX_OF[best_color]
        distance += clockwise_step(position, target)
        position = target
        remaining[best_color] -= 1
      end
      distance
    end
  end
end
