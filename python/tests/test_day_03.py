"""Tests for Day 3: Foggy Forest."""

from __future__ import annotations

import unittest

from aoc2026.day_03 import part1, part2
from aoc2026.input import read_text


class Day03Test(unittest.TestCase):
    def test_example_single_square_corners(self) -> None:
        self.assertEqual(part1("#...#\n.....\n.....\n.....\n#...#"), 1)

    def test_example_single_square_offset(self) -> None:
        self.assertEqual(part1(".#..#\n.....\n.....\n.#..#\n....."), 1)

    def test_example_single_square_interior(self) -> None:
        self.assertEqual(part1(".....\n.....\n.##..\n.##..\n....."), 1)

    def test_example_single_square_dense(self) -> None:
        self.assertEqual(part1("#.###\n.##.#\n##.##\n.#.#.\n.##.#"), 1)

    def test_example_two_squares_frame(self) -> None:
        self.assertEqual(part1("#..#\n.##.\n.##.\n#..#"), 2)

    def test_example_two_squares_staggered(self) -> None:
        self.assertEqual(part1("#...#\n.....\n..#.#\n.....\n#.#.#"), 2)

    def test_example_two_squares_wide(self) -> None:
        self.assertEqual(
            part1("#...#..\n.......\n..#...#\n.......\n#...#..\n.......\n..#...#"),
            2,
        )

    def test_example_two_squares_cluster(self) -> None:
        self.assertEqual(part1(".##..\n.##.#\n.....\n#.##.\n..##."), 2)

    def test_example_five_squares(self) -> None:
        self.assertEqual(part1("#.#.#\n.....\n#.#.#\n.....\n#.#.#"), 5)

    def test_example_thirty_squares(self) -> None:
        self.assertEqual(part1("#####\n#####\n#####\n#####\n#####"), 30)

    def test_empty_map(self) -> None:
        self.assertEqual(part1(""), 0)

    def test_exercise_part_one(self) -> None:
        self.assertEqual(part1(read_text("data/day_03.data")), 270)

    def test_example_part_two_aligned(self) -> None:
        self.assertEqual(part2("#...#\n.....\n.....\n.....\n#...#"), 1)

    def test_example_part_two_tilted(self) -> None:
        self.assertEqual(part2(".#...\n....#\n.....\n#....\n...#."), 1)

    def test_example_part_two_diamond(self) -> None:
        self.assertEqual(part2("..#..\n.....\n#...#\n.....\n..#.."), 1)

    def test_example_part_two_large_tilted(self) -> None:
        self.assertEqual(
            part2("....#..\n.......\n#......\n.......\n......#\n.......\n..#...."),
            1,
        )

    def test_example_part_two_six_grid(self) -> None:
        self.assertEqual(
            part2("#..#..#\n.......\n.......\n#..#..#\n.......\n.......\n#..#..#"),
            6,
        )

    def test_example_part_two_six_rotated(self) -> None:
        self.assertEqual(
            part2("..#....\n....#..\n.#....#\n...#...\n#....#.\n..#....\n....#.."),
            6,
        )

    def test_example_part_two_five_mixed(self) -> None:
        self.assertEqual(part2("#.###\n.##.#\n##.##\n.#.#.\n.##.#"), 5)

    def test_example_part_two_full(self) -> None:
        self.assertEqual(
            part2("#######\n#######\n#######\n#######\n#######\n#######\n#######"),
            196,
        )

    def test_empty_map_all_rotations(self) -> None:
        self.assertEqual(part2(""), 0)

    def test_exercise_part_two(self) -> None:
        self.assertEqual(part2(read_text("data/day_03.data")), 821)


if __name__ == "__main__":
    unittest.main()
