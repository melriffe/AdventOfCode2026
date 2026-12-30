"""Tests for Day 11: Sprawling Warehouse."""

from __future__ import annotations

import unittest

from aoc2026.day_11 import part1, part2
from aoc2026.input import read_text

EXAMPLE = """\
acc = acc + 48 if acc < 460
acc = 1538 - acc
acc = 2109 - acc if acc > 1055
acc = acc + 513
acc = acc + -8 if acc > 1554
acc = 3937 - acc
acc = 4773 - acc if acc > 2385
acc = acc + 1 if acc > 2380
acc = 4765 - acc if acc < 2382
acc = acc + -1 if acc < 2384
acc = 4769 - acc if acc < 2385
acc = acc + -359
"""


class Day11Test(unittest.TestCase):
    def test_example_part_one(self) -> None:
        self.assertEqual(part1(EXAMPLE), 3545)

    def test_example_part_two(self) -> None:
        self.assertEqual(part2(EXAMPLE), 40)

    def test_exercise_part_one(self) -> None:
        self.assertEqual(part1(read_text("data/day_11.data")), 5227723)

    def test_exercise_part_two(self) -> None:
        self.assertEqual(part2(read_text("data/day_11.data")), 165854596323440)


if __name__ == "__main__":
    unittest.main()
