# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/aoc2026/day_03"
require_relative "../lib/aoc2026/input"

class Day03Test < Minitest::Test
  PART1_CASES = {
    "#...#\n.....\n.....\n.....\n#...#" => 1,
    ".#..#\n.....\n.....\n.#..#\n....." => 1,
    ".....\n.....\n.##..\n.##..\n....." => 1,
    "#.###\n.##.#\n##.##\n.#.#.\n.##.#" => 1,
    "#..#\n.##.\n.##.\n#..#" => 2,
    "#...#\n.....\n..#.#\n.....\n#.#.#" => 2,
    "#...#..\n.......\n..#...#\n.......\n#...#..\n.......\n..#...#" => 2,
    ".##..\n.##.#\n.....\n#.##.\n..##." => 2,
    "#.#.#\n.....\n#.#.#\n.....\n#.#.#" => 5,
    "#####\n#####\n#####\n#####\n#####" => 30,
    "" => 0
  }.freeze

  PART2_CASES = {
    "#...#\n.....\n.....\n.....\n#...#" => 1,
    ".#...\n....#\n.....\n#....\n...#." => 1,
    "..#..\n.....\n#...#\n.....\n..#.." => 1,
    "....#..\n.......\n#......\n.......\n......#\n.......\n..#...." => 1,
    "#..#..#\n.......\n.......\n#..#..#\n.......\n.......\n#..#..#" => 6,
    "..#....\n....#..\n.#....#\n...#...\n#....#.\n..#....\n....#.." => 6,
    "#.###\n.##.#\n##.##\n.#.#.\n.##.#" => 5,
    "#######\n#######\n#######\n#######\n#######\n#######\n#######" => 196,
    "" => 0
  }.freeze

  def test_part_one_examples
    PART1_CASES.each do |map, expected|
      assert_equal expected, Aoc2026::Day03.part1(map), "map #{map.inspect}"
    end
  end

  def test_part_two_examples
    PART2_CASES.each do |map, expected|
      assert_equal expected, Aoc2026::Day03.part2(map), "map #{map.inspect}"
    end
  end

  def test_exercise_part_one
    input = Aoc2026::Input.read_text("data/day_03.data")
    assert_equal 270, Aoc2026::Day03.part1(input)
  end

  def test_exercise_part_two
    input = Aoc2026::Input.read_text("data/day_03.data")
    assert_equal 821, Aoc2026::Day03.part2(input)
  end
end
