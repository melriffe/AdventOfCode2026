# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/aoc2026/day_09"
require_relative "../lib/aoc2026/input"

class Day09Test < Minitest::Test
  EXAMPLE = <<~TEXT
    ...#..
    ......
    F...F.
    L..7..
    ......
    ...#..
  TEXT

  TINY = <<~TEXT
    F-7
    |#|
    L-J
  TEXT

  LARGE = <<~TEXT
    ..........
    .|.F..|...
    ..|....-..
    ...L.F-..J
    L...#...-.
    .....-...|
    ..7#L..|..
    |.........
    ..||..-.-.
    ..........
  TEXT

  def test_example_part_one
    board = Aoc2026::Day09.parse_board(EXAMPLE)
    Aoc2026::Day09.deduce(board)
    assert_equal "F-7#F7\nL.....\nF..JF.\nL..7..\nF.....\nL-J#LJ", board.to_s
    assert_equal 290_521, Aoc2026::Day09.total_print_time(board)
  end

  def test_tiny_board
    board = Aoc2026::Day09.parse_board(TINY)
    Aoc2026::Day09.deduce(board)
    assert_equal 50_104, Aoc2026::Day09.total_print_time(board)
  end

  def test_large_example_part_one
    board = Aoc2026::Day09.parse_board(LARGE)
    Aoc2026::Day09.deduce(board)
    expected = <<~BOARD.strip
      F7F-.....7
      |||F..|L..
      ..||FJL-..
      ...LJF-..J
      L..7#L..-7
      F..JF-.F7|
      |F7#L..|||
      |||F...JLJ
      ||||..---7
      LJLJL----J
    BOARD
    assert_equal expected, board.to_s
    assert_equal 1_853_455, Aoc2026::Day09.total_print_time(board)
  end

  def test_part_two_examples
    assert_equal 662_985, Aoc2026::Day09.part2(EXAMPLE)
    assert_equal 50_104, Aoc2026::Day09.part2(TINY)
    assert_equal 2_663_193, Aoc2026::Day09.part2(LARGE)
  end

  def test_exercise_part_one
    input = Aoc2026::Input.read_text("data/day_09.data")
    assert_equal 8_033_657_479, Aoc2026::Day09.part1(input)
  end

  def test_exercise_part_two
    input = Aoc2026::Input.read_text("data/day_09.data")
    assert_equal 8_730_964_912, Aoc2026::Day09.part2(input)
  end
end
