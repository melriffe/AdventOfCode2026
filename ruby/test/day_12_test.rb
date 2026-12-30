# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/aoc2026/day_12"
require_relative "../lib/aoc2026/input"

class Day12Test < Minitest::Test
  EXAMPLE = <<~TEXT
    Room "T":

    92tt9
    2929t
    TTt2T
    ttt29
    99t9t

    ##.##
    ##..#
    ..#..
    #...#
    ##.##


    Room "t":

    t9tt9
    9t2tt
    t9t9t
    tt22t
    9tt29

    ##.##
    ##..#
    ..#..
    #..##
    ##.##


    Room "9":

    92229
    ttt9t
    t2ttt
    t9t29
    9tt9t

    ##.##
    ###.#
    ..#..
    #.###
    ##.##


    Room "2":

    92299
    222t2
    222t2
    9t222
    29229

    ##.##
    #..##
    ..#..
    ##..#
    ##.##
  TEXT

  def test_example_no_expansion
    assert_equal 40, Aoc2026::Day12.part1(EXAMPLE, expansions: 0)
  end

  def test_example_eight_expansions
    assert_equal 19_472_200, Aoc2026::Day12.part1(EXAMPLE, expansions: 8)
  end

  def test_exercise_part_one
    input = Aoc2026::Input.read_text("data/day_12.data")
    assert_equal 969_026_638_395_306, Aoc2026::Day12.part1(input, expansions: 8)
  end
end
