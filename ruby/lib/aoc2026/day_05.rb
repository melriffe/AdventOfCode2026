# frozen_string_literal: true

require "set"

module Aoc2026
  # Day 5: Rhythmic Factory.
  #
  # Learning-oriented, idiomatic Ruby solution.
  #
  # Puzzle
  # ------
  # A microwave has buttons written like [9], [*9], [/2], [1->9], [oct], [bksp].
  # Starting at 0, pressing buttons transforms the current number:
  # - Part 1: sum distinct values reachable in at most 3 button presses.
  # - Part 2: sum distinct values reachable with unlimited presses, discarding
  #   any result > 9999 (more than 4 digits).
  #
  # Key Ruby ideas demonstrated
  # ---------------------------
  # - Lambdas (`->(value) { ... }` or `lambda { |value| ... }`) are first-class
  #   functions: each button can simply BE a lambda taking and returning an Int.
  # - Blocks capture local variables (`factor = token[1..].to_i` is closed over).
  # - `Integer#to_s(base)` and `String#to_i(base)` handle base conversions cleanly.
  #   Note: Smalltalk's [oct] formats the number in base 8 and re-reads those
  #   digits as decimal (123 -> "173" -> 173), which is `value.to_s(8).to_i`.
  module Day05
    module_function

    def parse_buttons(text)
      buttons = []
      token = nil
      text.each_char do |ch|
        case ch
        when "["
          token = +""
        when "]"
          buttons << button_for(token) if token
          token = nil
        else
          token << ch if token
        end
      end
      buttons
    end

    def button_for(token)
      case token
      when /\A\*(.+)\z/
        factor = token[1..].to_i
        ->(value) { value * factor }
      when %r{\A/(.+)\z}
        divisor = token[1..].to_i
        ->(value) { value / divisor } # Ruby Integer#/ floors for positive values
      when "oct"
        ->(value) { value.to_s(8).to_i }
      when "bksp"
        lambda do |value|
          s = value.to_s
          s.length == 1 ? 0 : s[0..-2].to_i
        end
      when /->/
        left, right = token.split("->", 2)
        ->(value) { value.to_s.gsub(left, right).to_i }
      else
        digits = token
        ->(value) { value.zero? ? digits.to_i : "#{value}#{digits}".to_i }
      end
    end

    def reachable(text, presses:, maximum: nil)
      buttons = parse_buttons(text)
      reached = Set.new([0])
      frontier = Set.new([0])
      rounds = 0
      until frontier.empty? || (presses && rounds >= presses)
        next_frontier = Set.new
        frontier.each do |value|
          buttons.each do |btn|
            result = btn.call(value)
            next if maximum && result > maximum
            next if reached.include?(result)

            next_frontier.add(result)
          end
        end
        reached.merge(next_frontier)
        frontier = next_frontier
        rounds += 1
      end
      reached
    end

    def part1(text)
      reachable(text, presses: 3).sum
    end

    def part2(text)
      reachable(text, presses: nil, maximum: 9999).sum
    end
  end
end
