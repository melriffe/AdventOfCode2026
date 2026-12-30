"""Tests for Day 12: Unfathomable Workshop."""

from __future__ import annotations

import unittest

from aoc2026.day_12 import part1
from aoc2026.input import read_text

EXAMPLE = """\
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
"""


class Day12Test(unittest.TestCase):
    def test_example_no_expansion(self) -> None:
        self.assertEqual(part1(EXAMPLE, expansions=0), 40)

    def test_example_eight_expansions(self) -> None:
        self.assertEqual(part1(EXAMPLE, expansions=8), 19472200)

    def test_exercise_part_one(self) -> None:
        self.assertEqual(part1(read_text("data/day_12.data"), expansions=8), 969026638395306)


if __name__ == "__main__":
    unittest.main()
