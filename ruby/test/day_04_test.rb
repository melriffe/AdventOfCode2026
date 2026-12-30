# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/aoc2026/day_04"
require_relative "../lib/aoc2026/input"

class Day04Test < Minitest::Test
  EXAMPLE = <<~TEXT
    rgbrgbrgbr
    ?rv
    o??v???y
    ??bg?v??
    ??b?????
    ???
  TEXT

  EXAMPLE_PART_TWO = <<~TEXT
    rro??
    ?g
    ?g???
    ??r?????
    ??g?
    ??
    yy?v?o
    ???v
    b?g??
    ?y??v?or
    ????r?o
    ??
    ?????
    ?r??v?r
  TEXT

  def test_individual_barcodes
    {
      "rgbrgbrgbr" => 3,
      "?rv" => 2,
      "o??v???y" => 5,
      "??bg?v??" => 4,
      "??b?????" => 1,
      "???" => 1
    }.each do |barcode, expected|
      assert_equal expected, Aoc2026::Day04.minimum_instructions(barcode)
    end
  end

  def test_example_part_one
    assert_equal 16, Aoc2026::Day04.part1(EXAMPLE)
  end

  def test_exercise_part_one
    input = Aoc2026::Input.read_text("data/day_04.data")
    assert_equal 7934, Aoc2026::Day04.part1(input)
  end

  def test_example_part_two
    assert_equal 16, Aoc2026::Day04.part2(EXAMPLE_PART_TWO)
  end

  def test_exercise_part_two
    input = Aoc2026::Input.read_text("data/day_04.data")
    assert_equal 1684, Aoc2026::Day04.part2(input)
  end
end
