"""Tests for Day 7: Lava Flows."""

from __future__ import annotations

import unittest

from aoc2026.day_07 import LavaMap, part1, part2
from aoc2026.input import read_text

EXAMPLE = """\
A is at 10606,13707
B is +17,-161 from A
C is -91,+60 from D
E is at 10379,13888
G is +0,-0 from H
SHOVEL is between F and C
F is at 9960,13817
D is between E and B
"""


class Day07Test(unittest.TestCase):
    def test_example_intermediate_locations(self) -> None:
        day = LavaMap(EXAMPLE)
        self.assertEqual(day.coordinates_of("B"), (10623, 13546))
        self.assertEqual(day.coordinates_of("D"), (10501, 13717))
        self.assertEqual(day.coordinates_of("C"), (10410, 13777))

    def test_example_shovel(self) -> None:
        self.assertEqual(part1(EXAMPLE), (10185, 13797))

    def test_exercise_part_one(self) -> None:
        self.assertEqual(part1(read_text("data/day_07.data")), (14770, 18422))

    def test_exercise_part_two(self) -> None:
        self.assertEqual(part2(read_text("data/day_07.data")), (10783, 16349))


if __name__ == "__main__":
    unittest.main()
