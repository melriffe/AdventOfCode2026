"""Tests for Day 10: Icy Expanse."""

from __future__ import annotations

import unittest

from aoc2026.day_10 import part1, part2
from aoc2026.input import read_text

EXAMPLE = """\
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
"""


class Day10Test(unittest.TestCase):
    def test_example_part_one(self) -> None:
        self.assertEqual(part1(EXAMPLE), 48384)

    def test_example_part_two(self) -> None:
        self.assertEqual(part2(EXAMPLE), 11424)

    def test_exercise_part_one(self) -> None:
        self.assertEqual(part1(read_text("data/day_10.data")), 47145369600)

    # Part 2 exercise is intentionally slow (mirrors Smalltalk note: ~6m39s in
    # GNU Smalltalk). It is omitted from the default fast test run.


if __name__ == "__main__":
    unittest.main()
