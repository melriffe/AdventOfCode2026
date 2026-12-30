# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/aoc2026/day_02"
require_relative "../lib/aoc2026/input"

class Day02Test < Minitest::Test
  def test_example_programs
    assert_equal 16, Aoc2026::Day02.part1("obbvb")
    assert_equal 11, Aoc2026::Day02.part1("roygbv")
    assert_equal 30, Aoc2026::Day02.part1("vbgyor")
    assert_equal 35, Aoc2026::Day02.part1("vvvvvv")
  end

  def test_empty_program
    assert_equal 0, Aoc2026::Day02.part1("")
    assert_equal 0, Aoc2026::Day02.part2("")
  end

  def test_unknown_color
    assert_raises(ArgumentError) { Aoc2026::Day02.part1("x") }
  end

  def test_example_part_two
    assert_equal 32, Aoc2026::Day02.part2("rybryb")
    assert_equal 33, Aoc2026::Day02.part2("vrvbvg")
    assert_equal 55, Aoc2026::Day02.part2("groovyyoyo")
    assert_equal 103, Aoc2026::Day02.part2("roygbvroygbvroygbv")
  end

  def test_exercise_part_one
    input = Aoc2026::Input.read_text("data/day_02.data")
    assert_equal 3756, Aoc2026::Day02.part1(input)
  end

  def test_exercise_part_two
    input = Aoc2026::Input.read_text("data/day_02.data")
    assert_equal 6247, Aoc2026::Day02.part2(input)
  end
end
