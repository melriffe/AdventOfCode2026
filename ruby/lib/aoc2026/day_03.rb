# frozen_string_literal: true

require "set"

module Aoc2026
  # Day 3: Foggy Forest.
  #
  # Learning-oriented, idiomatic Ruby solution.
  #
  # Puzzle
  # ------
  # A map marks tree locations with '#'.
  # - Part 1: count axis-aligned squares whose four corners are trees.
  # - Part 2: count squares at any rotation whose four corners are trees.
  #
  # Key Ruby ideas demonstrated
  # ---------------------------
  # - Ruby's Integer is arbitrary-precision and supports bit operations
  #   (`<<`, `&`, `>>`, `|`), which work cleanly for row bitmasks of any width.
  # - `Set` (from stdlib "set") gives O(1) membership checks for `[x, y]` array
  #   coordinates. Arrays can be Set keys because two arrays with the same
  #   elements have equal `hash` and `==`.
  # - `each_with_index` and nested `each` with `next` keep loops readable.
  module Day03
    module_function

    # Return [row_masks, tree_set] where row_masks[y] has bit x set for '#'.
    def parse_map(text)
      row_masks = []
      trees = Set.new
      text.lines.reject { |l| l.strip.empty? }.each_with_index do |line, y|
        line.chomp.each_char.with_index do |ch, x|
          next unless ch == "#"

          row_masks[y] ||= 0
          row_masks[y] |= (1 << x)
          trees.add([x, y])
        end
        row_masks[y] ||= 0
      end
      [row_masks, trees]
    end

    # Popcount (number of set bits): Ruby Integer has no built-in bit_count,
    # so we use the classic "clear lowest set bit" trick (or n.to_s(2).count('1')).
    def bit_count(n)
      count = 0
      while n.positive?
        n &= (n - 1)
        count += 1
      end
      count
    end

    def part1(text)
      row_masks, = parse_map(text)
      total = 0
      row_masks.each_index do |i|
        ((i + 1)...row_masks.length).each do |j|
          side = j - i
          common = row_masks[i] & row_masks[j]
          # columns where both c and c+side are set
          total += bit_count(common & (common >> side))
        end
      end
      total
    end

    def part2(text)
      _row_masks, trees = parse_map(text)
      total = 0
      trees.each do |(px, py)|
        trees.each do |(qx, qy)|
          dr = qy - py
          dc = qx - px
          next unless dr.positive? && dc >= 0

          # Rotate side vector so p stays topmost-leftmost corner.
          if dc.zero?
            wx, wy = dr, 0
          else
            wx, wy = -dr, dc
          end
          total += 1 if trees.include?([px + wx, py + wy]) && trees.include?([qx + wx, qy + wy])
        end
      end
      total
    end
  end
end
