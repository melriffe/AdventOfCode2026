"""Tests for Day 4: Perilous Pier."""

from __future__ import annotations

import unittest

from aoc2026.day_04 import minimum_instructions, part1, part2
from aoc2026.input import read_text

EXAMPLE = """\
rgbrgbrgbr
?rv
o??v???y
??bg?v??
??b?????
???
"""

EXAMPLE_PART2 = """\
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
"""


class Day04Test(unittest.TestCase):
    def test_example_rgb(self) -> None:
        self.assertEqual(minimum_instructions("rgbrgbrgbr"), 3)

    def test_example_qrv(self) -> None:
        self.assertEqual(minimum_instructions("?rv"), 2)

    def test_example_oqyv(self) -> None:
        self.assertEqual(minimum_instructions("o??v???y"), 5)

    def test_example_bg(self) -> None:
        self.assertEqual(minimum_instructions("??bg?v??"), 4)

    def test_example_b(self) -> None:
        self.assertEqual(minimum_instructions("??b?????"), 1)

    def test_example_unknown(self) -> None:
        self.assertEqual(minimum_instructions("???"), 1)

    def test_example_total(self) -> None:
        self.assertEqual(part1(EXAMPLE), 16)

    def test_exercise_part_one(self) -> None:
        self.assertEqual(part1(read_text("data/day_04.data")), 7934)

    def test_example_part_two(self) -> None:
        self.assertEqual(part2(EXAMPLE_PART2), 16)

    def test_exercise_part_two(self) -> None:
        self.assertEqual(part2(read_text("data/day_04.data")), 1684)


if __name__ == "__main__":
    unittest.main()
