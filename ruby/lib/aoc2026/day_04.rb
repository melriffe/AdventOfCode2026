# frozen_string_literal: true

module Aoc2026
  # Day 4: Perilous Pier.
  #
  # Learning-oriented, idiomatic Ruby solution.
  #
  # Puzzle
  # ------
  # Each line is a damaged barcode: letters are colors, '?' is unknown. A barcode
  # can be printed by repeating a base pattern of length p. Find the smallest p.
  # - Part 1: sum minimum periods over each barcode line.
  # - Part 2: remove newlines to form one long barcode and compute its period.
  #
  # Key Ruby ideas demonstrated
  # ---------------------------
  # - Predicate methods end with `?` in Ruby (`period_fits?`).
  # - `find` returns the first element of an Enumerable satisfying the block
  #   (or nil if none do), avoiding manual flag variables.
  # - `Array.new(period)` makes a fixed-size array filled with nil.
  module Day04
    module_function

    def parse_barcodes(text)
      text.lines.map(&:strip).reject(&:empty?)
    end

    def period_fits?(barcode, period)
      # Each residue class modulo period must have a single consistent color.
      seen = Array.new(period)
      barcode.each_char.with_index do |ch, i|
        next if ch == "?"

        bucket = i % period
        return false if seen[bucket] && seen[bucket] != ch

        seen[bucket] = ch
      end
      true
    end

    def minimum_instructions(barcode)
      n = barcode.length
      (1..n).find { |p| period_fits?(barcode, p) } || n
    end

    def part1(text)
      parse_barcodes(text).sum { |bc| minimum_instructions(bc) }
    end

    def part2(text)
      minimum_instructions(parse_barcodes(text).join)
    end
  end
end
