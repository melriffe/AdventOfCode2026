# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/aoc2026/day_11"
require_relative "../lib/aoc2026/input"

class Day11Test < Minitest::Test
  EXAMPLE = <<~TEXT
    acc = acc + 48 if acc < 460
    acc = 1538 - acc
    acc = 2109 - acc if acc > 1055
    acc = acc + 513
    acc = acc + -8 if acc > 1554
    acc = 3937 - acc
    acc = 4773 - acc if acc > 2385
    acc = acc + 1 if acc > 2380
    acc = 4765 - acc if acc < 2382
    acc = acc + -1 if acc < 2384
    acc = 4769 - acc if acc < 2385
    acc = acc + -359
  TEXT

  def test_example_part_one
    assert_equal 3545, Aoc2026::Day11.part1(EXAMPLE)
  end

  def test_example_part_two
    assert_equal 40, Aoc2026::Day11.part2(EXAMPLE)
  end

  def test_exercise_part_one
    input = Aoc2026::Input.read_text("data/day_11.data")
    assert_equal 5_227_723, Aoc2026::Day11.part1(input)
  end

  def test_exercise_part_two
    input = Aoc2026::Input.read_text("data/day_11.data")
    assert_equal 165_854_596_323_440, Aoc2026::Day11.part2(input)
  end
end
