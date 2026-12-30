"""Tests for Day 9: Peaceful Parlor."""

from __future__ import annotations

import unittest

from aoc2026.day_09 import board_string, deduce, parse_board, part1, part2, total_print_time
from aoc2026.input import read_text

EXAMPLE = """\
...#..
......
F...F.
L..7..
......
...#..
"""

TINY = """\
F-7
|#|
L-J
"""

LARGE = """\
..........
.|.F..|...
..|....-..
...L.F-..J
L...#...-.
.....-...|
..7#L..|..
|.........
..||..-.-.
..........
"""


class Day09Test(unittest.TestCase):
    def test_example(self) -> None:
        board = parse_board(EXAMPLE)
        deduce(board)
        self.assertEqual(
            board_string(board),
            "F-7#F7\nL.....\nF..JF.\nL..7..\nF.....\nL-J#LJ",
        )
        self.assertEqual(total_print_time(board), 290521)

    def test_tiny_board(self) -> None:
        board = parse_board(TINY)
        deduce(board)
        self.assertEqual(total_print_time(board), 50104)

    def test_large_example(self) -> None:
        board = parse_board(LARGE)
        deduce(board)
        self.assertEqual(
            board_string(board),
            "F7F-.....7\n|||F..|L..\n..||FJL-..\n...LJF-..J\nL..7#L..-7\nF..JF-.F7|\n|F7#L..|||\n|||F...JLJ\n||||..---7\nLJLJL----J",
        )
        self.assertEqual(total_print_time(board), 1853455)

    def test_example_part_two(self) -> None:
        self.assertEqual(part2(EXAMPLE), 662985)

    def test_tiny_board_part_two(self) -> None:
        self.assertEqual(part2(TINY), 50104)

    def test_large_example_part_two(self) -> None:
        self.assertEqual(part2(LARGE), 2663193)

    def test_exercise_part_one(self) -> None:
        self.assertEqual(part1(read_text("data/day_09.data")), 8033657479)

    def test_exercise_part_two(self) -> None:
        self.assertEqual(part2(read_text("data/day_09.data")), 8730964912)


if __name__ == "__main__":
    unittest.main()
