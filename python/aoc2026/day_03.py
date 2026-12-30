"""Day 3: Foggy Forest.

Learning-oriented, idiomatic Python solution.

Puzzle
------
A map marks tree locations with ``#``. We count squares whose four corners are
trees.

- Part 1: axis-aligned (grid-aligned) squares only.
- Part 2: squares at any rotation.

Key Python ideas demonstrated
-----------------------------
- A ``set`` of ``(x, y)`` coordinate tuples gives O(1) "is there a tree here?"
  membership tests. Tuples are immutable and hashable, so they can live in sets.
- For Part 1 we also build a list of integer bitmasks per row so we can test
  "both rows have trees at column c and c+side" with bit operations, mirroring a
  fast low-level trick in a readable way.
- For Part 2 we enumerate squares by choosing two tree points as one side
  (p -> q). The other two corners are determined by rotating that side 90
  degrees; we check they exist. A small geometric filter (q is below p, and not
  to the left, with the rotated corner going "left/up" relative to the side)
  counts each square exactly once.
"""

from __future__ import annotations

from dataclasses import dataclass


@dataclass(frozen=True)
class Point:
    """An immutable 2D grid point.

    ``@dataclass(frozen=True)`` auto-generates ``__init__``, equality, hashing,
    and a readable repr. ``frozen`` makes instances immutable (and thus hashable)
    so they can be stored in a ``set``.
    """

    x: int
    y: int


def parse_map(text: str) -> tuple[list[int], set[Point], int, int]:
    """Parse the map into (row_masks, tree_set, width, height).

    ``row_masks`` is a list of integers where bit ``x`` is set if row ``y`` has a
    tree at column ``x``. ``tree_set`` holds the same information as Points for
    the rotation check. Both are built in one pass.
    """

    rows: list[int] = []
    trees: set[Point] = set()
    width = 0
    # Keep empty lines out (like the Smalltalk code's "reject isEmpty").
    lines = [line for line in text.splitlines() if line]
    for y, line in enumerate(lines):
        width = max(width, len(line))
        mask = 0
        for x, ch in enumerate(line):
            if ch == "#":
                mask |= 1 << x
                trees.add(Point(x, y))
        rows.append(mask)
    return rows, trees, width, len(rows)


def _bit_count(n: int) -> int:
    """Count set bits. Python 3.8+ provides ``int.bit_count()``; use it."""

    return n.bit_count()


def count_squares(text: str) -> int:
    """Part 1: number of axis-aligned squares with tree corners.

    For two rows separated by ``side`` (which is also the square's side length),
    a square exists at column c if both rows have trees at c and c+side.
    Bitwise AND of the two row masks gives columns present in both rows; ANDing
    that with itself shifted left by ``side`` keeps only columns where c+side is
    also present. The popcount is the number of squares for that row pair.
    """

    row_masks, _trees, _w, _h = parse_map(text)
    total = 0
    for i in range(len(row_masks)):
        for j in range(i + 1, len(row_masks)):
            side = j - i
            common = row_masks[i] & row_masks[j]
            # columns where both c and c+side are set
            corners = common & (common >> side)
            total += _bit_count(corners)
    return total


def count_all_squares(text: str) -> int:
    """Part 2: number of squares at any rotation with tree corners.

    For any square, let p be its topmost-leftmost corner and q the next corner
    clockwise around the square. The vector q-p = (dc, dr) has dr > 0 and dc >= 0
    (going down-and-to-the-right, or straight down). The other two corners are
    p + v and q + v where v is q-p rotated 90 degrees toward "upper-left" so that
    p stays the topmost-leftmost corner:
        - if dc == 0 (vertical side): v = (dr, 0)  (to the right)
        - else (dc > 0):              v = (-dr, dc) (up-left-ish)

    This enumerates each square exactly once.
    """

    _row_masks, trees, _w, _h = parse_map(text)
    total = 0
    for p in trees:
        for q in trees:
            dr = q.y - p.y
            dc = q.x - p.x
            if dr > 0 and dc >= 0:
                if dc == 0:
                    # vertical side going down; the square extends to the right
                    wx, wy = dr, 0
                else:
                    # side goes down-right; rotate to keep p topmost-leftmost
                    wx, wy = -dr, dc
                r = Point(p.x + wx, p.y + wy)
                s = Point(q.x + wx, q.y + wy)
                if r in trees and s in trees:
                    total += 1
    return total


def part1(text: str) -> int:
    return count_squares(text)


def part2(text: str) -> int:
    return count_all_squares(text)
