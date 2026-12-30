# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/aoc2026/day_06"
require_relative "../lib/aoc2026/input"

class Day06Test < Minitest::Test
  EXAMPLE = <<~TEXT
    7-8
    6-9,8
    1-4,6
    5-7,6,2
    9-2,4
    3-1
    8-3
  TEXT

  def test_example_corners_and_distances
    graph = Aoc2026::Day06.parse_graph(EXAMPLE)
    assert_equal Set[2, 4, 7, 3], Set.new(Aoc2026::Day06.corners(graph))
    dist = Aoc2026::Day06.distances_from(graph, 2)
    assert_equal 3, dist[8]
    assert_equal 2, dist[7]
    assert_equal 4, dist[3]
  end

  def test_example_center
    graph = Aoc2026::Day06.parse_graph(EXAMPLE)
    assert_equal 6, Aoc2026::Day06.center_light(graph)
  end

  def test_example_part_two
    graph = Aoc2026::Day06.parse_graph(EXAMPLE)
    anchors = { 1 => [11, 20], 2 => [10, 22], 3 => [12, 20] }
    assert_equal [12, 22], Aoc2026::Day06.coordinates_of_light(graph, 7, anchors)
  end

  def test_exercise_part_one
    input = Aoc2026::Input.read_text("data/day_06.data")
    assert_equal 1625, Aoc2026::Day06.part1(input)
  end

  def test_exercise_part_two
    input = Aoc2026::Input.read_text("data/day_06.data")
    assert_equal [27, 54], Aoc2026::Day06.part2(input)
  end
end
