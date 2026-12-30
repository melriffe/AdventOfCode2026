"""Tests for Day 8: Word Pass."""

from __future__ import annotations

import unittest

from aoc2026.day_08 import extend_until, parse, part1, part2, password_at
from aoc2026.input import read_text

EXAMPLE = """\
Seed: abcde
Password start: 60
Password length: 8
"""


class Day08Test(unittest.TestCase):
    def test_example_extension_steps(self) -> None:
        self.assertEqual(extend_until("abcde", 6), "abcdea")
        self.assertEqual(extend_until("abcde", 8), "abcdeacb")
        self.assertEqual(extend_until("abcde", 11), "abcdeacbedc")

    def test_example_password(self) -> None:
        self.assertEqual(part1(EXAMPLE), "dceacbed")

    def test_example_part_two(self) -> None:
        self.assertEqual(part2(EXAMPLE), "edebcaac")

    def test_exercise_part_one(self) -> None:
        wp = parse(read_text("data/day_08.data"))
        self.assertEqual(part1(read_text("data/day_08.data")), "nhkbmvwmdwkbmdnh")
        self.assertEqual(password_at(wp.seed, 1240, 16), "nhkbmvwmdwkbmdnh")

    def test_exercise_part_two(self) -> None:
        self.assertEqual(part2(read_text("data/day_08.data")), "bdmvwnhkkwdnhkbm")


if __name__ == "__main__":
    unittest.main()
