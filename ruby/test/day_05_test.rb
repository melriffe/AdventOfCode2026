# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/aoc2026/day_05"
require_relative "../lib/aoc2026/input"

class Day05Test < Minitest::Test
  EXAMPLE = "[9] [*9] [/2] [1->9] [oct] [bksp]"

  def test_example_part_one
    reached = Aoc2026::Day05.reachable(EXAMPLE, presses: 3)
    expected = [0, 1, 2, 4, 5, 8, 9, 11, 13, 36, 40, 49, 81, 89, 99, 119, 121, 143, 729, 819, 891, 999]
    assert_equal expected.sort, reached.to_a.sort
    assert_equal 4268, reached.sum
  end

  def test_example_part_two
    reached = Aoc2026::Day05.reachable(EXAMPLE, presses: nil, maximum: 9999)
    assert_equal 8040, reached.size
    assert_equal 35_332_647, reached.sum
  end

  def test_four_digit_limit
    reached = Aoc2026::Day05.reachable("[9] [*9]", presses: nil, maximum: 9999)
    assert_includes reached, 6561
    refute_includes reached, 59049
  end

  def test_buttons
    assert_includes Aoc2026::Day05.reachable("[3]", presses: 3), 33
    assert_includes Aoc2026::Day05.reachable("[123] [*11]", presses: 3), 1353
    div = Aoc2026::Day05.reachable("[118] [/7]", presses: 3)
    assert_includes div, 16
    assert_includes div, 2
    assert_includes Aoc2026::Day05.reachable("[101] [1->8]", presses: 3), 808
    assert_includes Aoc2026::Day05.reachable("[0->8]", presses: 3), 8
    oct = Aoc2026::Day05.reachable("[123] [oct]", presses: 3)
    assert_includes oct, 173
    assert_includes oct, 255
    bksp = Aoc2026::Day05.reachable("[26] [bksp]", presses: 3)
    assert_includes bksp, 2
    assert_includes bksp, 0
  end

  def test_exercise_part_one
    input = Aoc2026::Input.read_text("data/day_05.data")
    assert_equal 23_055, Aoc2026::Day05.part1(input)
  end

  def test_exercise_part_two
    input = Aoc2026::Input.read_text("data/day_05.data")
    assert_equal 38_595_490, Aoc2026::Day05.part2(input)
  end
end
