"""Tests for Day 6: Obscured Airfield."""

from __future__ import annotations

import unittest

from aoc2026.day_06 import center_light, coordinates_of_light, distances_from, parse_graph, part1, part2
from aoc2026.input import read_text

EXAMPLE = """\
7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3
"""


class Day06Test(unittest.TestCase):
    def test_example_corners(self) -> None:
        graph = parse_graph(EXAMPLE)
        # corners are nodes with degree 2
        deg2 = {n for n, nbrs in graph.items() if len(nbrs) == 2}
        self.assertEqual(deg2, {2, 4, 7, 3})

    def test_example_distances(self) -> None:
        graph = parse_graph(EXAMPLE)
        dist = distances_from(graph, 2)
        self.assertEqual(dist[8], 3)
        self.assertEqual(dist[7], 2)
        self.assertEqual(dist[3], 4)

    def test_example_center(self) -> None:
        self.assertEqual(center_light(parse_graph(EXAMPLE)), 6)

    def test_example_part_two(self) -> None:
        graph = parse_graph(EXAMPLE)
        anchors = {1: (11, 20), 2: (10, 22), 3: (12, 20)}
        self.assertEqual(coordinates_of_light(graph, 7, anchors), (12, 22))

    def test_exercise_part_one(self) -> None:
        self.assertEqual(part1(read_text("data/day_06.data")), 1625)

    def test_exercise_part_two(self) -> None:
        self.assertEqual(part2(read_text("data/day_06.data")), (27, 54))


if __name__ == "__main__":
    unittest.main()
