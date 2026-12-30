"""Tests for Day 1: Dusty Shed.

These mirror the original Smalltalk SUnit tests (same example and the same
expected exercise answers) so the Python implementation is verified against the
same puzzle contract.

We use ``unittest`` from the standard library (no external dependency). It maps
naturally to SUnit's TestCase: a class with ``test_*`` methods and assertions.
"""

from __future__ import annotations

import unittest

from aoc2026.day_01 import part1, part2
from aoc2026.input import read_text

EXAMPLE = """\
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
"""


class Day01Test(unittest.TestCase):
    def test_example_part_one(self) -> None:
        self.assertEqual(part1(EXAMPLE), 186276)

    def test_example_part_two(self) -> None:
        self.assertEqual(part2(EXAMPLE), 193050)

    def test_exercise_part_one(self) -> None:
        # The exercise input is personal/gitignored data shared at the repo root.
        self.assertEqual(part1(read_text("data/day_01.data")), 239018234)

    def test_exercise_part_two(self) -> None:
        self.assertEqual(part2(read_text("data/day_01.data")), 136246968)


if __name__ == "__main__":
    unittest.main()
