"""Tests for Day 5: Rhythmic Factory."""

from __future__ import annotations

import unittest

from aoc2026.day_05 import part1, part2, reachable_values
from aoc2026.input import read_text

EXAMPLE = "[9] [*9] [/2] [1->9] [oct] [bksp]"


class Day05Test(unittest.TestCase):
    def test_example_reachable_values(self) -> None:
        reached = reachable_values(EXAMPLE, presses=3)
        expected = {0, 1, 2, 4, 5, 8, 9, 11, 13, 36, 40, 49, 81, 89, 99, 119, 121, 143, 729, 819, 891, 999}
        self.assertEqual(reached, expected)
        self.assertEqual(sum(reached), 4268)

    def test_example_part_two(self) -> None:
        reached = reachable_values(EXAMPLE, presses=None, maximum=9999)
        self.assertEqual(len(reached), 8040)
        self.assertEqual(sum(reached), 35332647)

    def test_four_digit_limit(self) -> None:
        reached = reachable_values("[9] [*9]", presses=None, maximum=9999)
        self.assertIn(6561, reached)
        self.assertNotIn(59049, reached)

    def test_exercise_part_one(self) -> None:
        self.assertEqual(part1(read_text("data/day_05.data")), 23055)

    def test_exercise_part_two(self) -> None:
        self.assertEqual(part2(read_text("data/day_05.data")), 38595490)

    def test_append_button(self) -> None:
        self.assertIn(33, reachable_values("[3]", presses=3))

    def test_multiply_button(self) -> None:
        self.assertIn(1353, reachable_values("[123] [*11]", presses=3))

    def test_divide_button(self) -> None:
        reached = reachable_values("[118] [/7]", presses=3)
        self.assertIn(16, reached)
        self.assertIn(2, reached)

    def test_replace_button(self) -> None:
        self.assertIn(808, reachable_values("[101] [1->8]", presses=3))

    def test_replace_zero_button(self) -> None:
        self.assertIn(8, reachable_values("[0->8]", presses=3))

    def test_octal_button(self) -> None:
        reached = reachable_values("[123] [oct]", presses=3)
        self.assertIn(173, reached)
        self.assertIn(255, reached)

    def test_backspace_button(self) -> None:
        reached = reachable_values("[26] [bksp]", presses=3)
        self.assertIn(2, reached)
        self.assertIn(0, reached)


if __name__ == "__main__":
    unittest.main()
