# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/aoc2026/day_01"
require_relative "../lib/aoc2026/input"

# Tests for Day 1: Dusty Shed.
#
# These mirror the original Smalltalk SUnit tests (same example and same
# expected exercise answers) so the Ruby implementation is verified against the
# same puzzle contract.
#
# We use Minitest from Ruby's standard library (no gem dependency). Minitest's
# Test subclass with `def test_*` methods maps naturally to SUnit's TestCase.
class Day01Test < Minitest::Test
  EXAMPLE = <<~TEXT
    57
    57
    55
    57
    76
    78
    57
    45
    43
    78
    43
    76
    43
    78
    57
    45
    57
    76
    43
    43
    76
  TEXT

  def test_example_part_one
    assert_equal 186_276, Aoc2026::Day01.part1(EXAMPLE)
  end

  def test_example_part_two
    assert_equal 193_050, Aoc2026::Day01.part2(EXAMPLE)
  end

  def test_exercise_part_one
    # The exercise input is personal/gitignored data shared at the repo root.
    input = Aoc2026::Input.read_text("data/day_01.data")
    assert_equal 239_018_234, Aoc2026::Day01.part1(input)
  end

  def test_exercise_part_two
    input = Aoc2026::Input.read_text("data/day_01.data")
    assert_equal 136_246_968, Aoc2026::Day01.part2(input)
  end
end
