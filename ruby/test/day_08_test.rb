# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/aoc2026/day_08"
require_relative "../lib/aoc2026/input"

class Day08Test < Minitest::Test
  EXAMPLE = <<~TEXT
    Seed: abcde
    Password start: 60
    Password length: 8
  TEXT

  def test_extension_steps
    assert_equal "abcdea", Aoc2026::Day08.extend_until("abcde", 6)
    assert_equal "abcdeacb", Aoc2026::Day08.extend_until("abcde", 8)
    assert_equal "abcdeacbedc", Aoc2026::Day08.extend_until("abcde", 11)
  end

  def test_example_passwords
    assert_equal "dceacbed", Aoc2026::Day08.part1(EXAMPLE)
    assert_equal "edebcaac", Aoc2026::Day08.part2(EXAMPLE)
  end

  def test_exercise_part_one
    input = Aoc2026::Input.read_text("data/day_08.data")
    assert_equal "nhkbmvwmdwkbmdnh", Aoc2026::Day08.part1(input)
    seed, = Aoc2026::Day08.parse(input)
    assert_equal "nhkbmvwmdwkbmdnh", Aoc2026::Day08.password_at(seed, 1240, 16)
  end

  def test_exercise_part_two
    input = Aoc2026::Input.read_text("data/day_08.data")
    assert_equal "bdmvwnhkkwdnhkbm", Aoc2026::Day08.part2(input)
  end
end
