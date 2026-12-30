# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/aoc2026/day_10"
require_relative "../lib/aoc2026/input"

class Day10Test < Minitest::Test
  EXAMPLE = <<~TEXT
    ###################
    #@#...#@....#@....#
    #.#.#.#.###.#.#####
    #...#.#.#.#.#.#...#
    #.#####.#.#.#.#.#.#
    #....S#...#S#...#S#
    ###################

    #########################
    #@..#.#@....#@..#.#@....#
    #.###.#.#####.#.#.#####.#
    #.....#.#...#.#.#.#.#...#
    #####.#.#.###.###.#.#.###
    #....S#....S#....S#....S#
    #########################

    #########################
    #@..#...#@....#.#@......#
    #.#.#.#.#.#####.#.#.#####
    #.#...#.#.#.....#.#.....#
    #.#######.#.###.#.#####.#
    #...#...#.#...#.#.#...#.#
    #.#.#.###.###.#.#.###.#.#
    #.#....S#.....#S#...#..S#
    #########################
  TEXT

  def test_example_part_one
    assert_equal 48_384, Aoc2026::Day10.part1(EXAMPLE)
  end

  def test_example_part_two
    assert_equal 11_424, Aoc2026::Day10.part2(EXAMPLE)
  end

  def test_exercise_part_one
    input = Aoc2026::Input.read_text("data/day_10.data")
    assert_equal 47_145_369_600, Aoc2026::Day10.part1(input)
  end

  # Part 2 exercise is intentionally omitted from the default test run because
  # it is slow (mirrors the Smalltalk test suite, where it takes minutes).
end
