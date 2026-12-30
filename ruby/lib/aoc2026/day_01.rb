# frozen_string_literal: true

module Aoc2026
  # Day 1: Dusty Shed.
  #
  # Learning-oriented, idiomatic Ruby solution.
  #
  # Puzzle
  # ------
  # The input is a container-ID inventory: one integer per line.
  # - Part 1: product of the three most common IDs.
  # - Part 2: product of the three least common IDs.
  #
  # Key Ruby ideas demonstrated
  # ---------------------------
  # - `String#lines` / `String#each_line` iterate over lines; `strip` removes
  #   whitespace so trailing newlines don't create empty values.
  # - `Enumerable#tally` (Ruby 2.7+) counts occurrences and returns a Hash of
  #   value => count. This is Ruby's built-in "frequency map" (like Python's
  #   Counter or Smalltalk's Bag).
  # - `Enumerable#max_by` / `min_by` can select by a block; for "top N" we sort
  #   the tally pairs.
  # - `reduce(1, :*)` multiplies a collection (a fold starting at 1).
  module Day01
    module_function

    def parse_ids(text)
      # `filter_map`/`each_line` style is possible, but a simple chain is clear:
      # split into lines, drop blanks, convert to integers.
      text.lines.map(&:strip).reject(&:empty?).map(&:to_i)
    end

    def part1(text)
      counts = parse_ids(text).tally
      # tally gives {id => count}. Sort by count descending, take 3 IDs, multiply.
      top_ids = counts.sort_by { |_id, count| -count }.first(3).map(&:first)
      top_ids.reduce(1, :*)
    end

    def part2(text)
      counts = parse_ids(text).tally
      # Sort by count ascending for the least common.
      bottom_ids = counts.sort_by { |_id, count| count }.first(3).map(&:first)
      bottom_ids.reduce(1, :*)
    end
  end
end
