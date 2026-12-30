# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/aoc2026/day_07"
require_relative "../lib/aoc2026/input"

class Day07Test < Minitest::Test
  EXAMPLE = <<~TEXT
    A is at 10606,13707
    B is +17,-161 from A
    C is -91,+60 from D
    E is at 10379,13888
    G is +0,-0 from H
    SHOVEL is between F and C
    F is at 9960,13817
    D is between E and B
  TEXT

  def test_example_intermediate_locations
    eqs = Aoc2026::Day07.parse_equations(EXAMPLE)
    assert_equal [10_623, 13_546], Aoc2026::Day07.coordinates_of(eqs, "B")
    assert_equal [10_501, 13_717], Aoc2026::Day07.coordinates_of(eqs, "D")
    assert_equal [10_410, 13_777], Aoc2026::Day07.coordinates_of(eqs, "C")
  end

  def test_example_shovel
    assert_equal [10_185, 13_797], Aoc2026::Day07.part1(EXAMPLE)
  end

  def test_exercise_part_one
    input = Aoc2026::Input.read_text("data/day_07.data")
    assert_equal [14_770, 18_422], Aoc2026::Day07.part1(input)
  end

  def test_exercise_part_two
    input = Aoc2026::Input.read_text("data/day_07.data")
    assert_equal [10_783, 16_349], Aoc2026::Day07.part2(input)
  end
end
