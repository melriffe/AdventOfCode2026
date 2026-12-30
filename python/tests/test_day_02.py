"""Tests for Day 2: Fulminating Farmland."""

from __future__ import annotations

import unittest

from aoc2026.day_02 import part1, part2
from aoc2026.input import read_text


class Day02Test(unittest.TestCase):
    def test_example_obbvb(self) -> None:
        self.assertEqual(part1("obbvb"), 16)

    def test_example_roygbv(self) -> None:
        self.assertEqual(part1("roygbv"), 11)

    def test_example_vbgyor(self) -> None:
        self.assertEqual(part1("vbgyor"), 30)

    def test_example_vvvvvv(self) -> None:
        self.assertEqual(part1("vvvvvv"), 35)

    def test_empty_program(self) -> None:
        self.assertEqual(part1(""), 0)

    def test_unknown_color(self) -> None:
        with self.assertRaises(ValueError):
            part1("x")

    def test_exercise_part_one(self) -> None:
        self.assertEqual(part1(read_text("data/day_02.data")), 3756)

    def test_example_part_two_rybryb(self) -> None:
        self.assertEqual(part2("rybryb"), 32)

    def test_example_part_two_vrvbvg(self) -> None:
        self.assertEqual(part2("vrvbvg"), 33)

    def test_example_part_two_groovyyoyo(self) -> None:
        self.assertEqual(part2("groovyyoyo"), 55)

    def test_example_part_two_roygbv_repeat(self) -> None:
        self.assertEqual(part2("roygbvroygbvroygbv"), 103)

    def test_empty_program_maximum(self) -> None:
        self.assertEqual(part2(""), 0)

    def test_exercise_part_two(self) -> None:
        self.assertEqual(part2(read_text("data/day_02.data")), 6247)


if __name__ == "__main__":
    unittest.main()
