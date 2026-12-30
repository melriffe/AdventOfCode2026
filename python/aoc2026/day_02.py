"""Day 2: Fulminating Farmland.

Learning-oriented, idiomatic Python solution.

Puzzle
------
A robot follows a "color word" on a circular ring of waypoints
``r, o, y, g, b, v`` (red, orange, yellow, green, blue, violet), always in that
order. It reads the program left-to-right, moves clockwise to the next waypoint
of that color (a full lap of 6 if already there), and sums the distance.

- Part 1: total distance for the program as written.
- Part 2: reorder the same instructions to maximize the total distance. A
  greedy choice works: from the current position, always pick a remaining color
  that is farthest away (largest clockwise step).

Key Python ideas demonstrated
-----------------------------
- A ``str`` is already an iterable of characters, so we can loop over it
  directly.
- ``dict`` maps a color character to its ring index for O(1) lookup.
- ``collections.Counter`` counts how many of each color remain (a multiset),
  which is perfect for "consume one instruction of this color" in Part 2.
- ``max(..., key=...)`` expresses "pick the best item by this score" clearly.
"""

from __future__ import annotations

from collections import Counter

# The ring order is fixed by the puzzle. Index 0 means "r", 1 means "o", etc.
COLORS = "roygbv"
INDEX_OF: dict[str, int] = {color: i for i, color in enumerate(COLORS)}
RING_SIZE = len(COLORS)


def parse_program(text: str) -> str:
    """Return the program as a string of color letters, ignoring whitespace."""

    # A generator expression inside join keeps only non-whitespace characters.
    return "".join(ch for ch in text if not ch.isspace())


def clockwise_step(current: int, target: int) -> int:
    """Clockwise distance on the ring from ``current`` index to ``target``.

    ``(target - current) % RING_SIZE`` gives 0 when already on the color; the
    puzzle says that means a full lap of ``RING_SIZE`` (6), not 0.
    """

    step = (target - current) % RING_SIZE
    return RING_SIZE if step == 0 else step


def part1(text: str) -> int:
    """Total distance traveled following the program in order."""

    position = 0  # the robot starts at red (index 0)
    distance = 0
    for instruction in parse_program(text):
        if instruction not in INDEX_OF:
            raise ValueError(f"Unknown waypoint color: {instruction!r}")
        target = INDEX_OF[instruction]
        distance += clockwise_step(position, target)
        position = target
    return distance


def part2(text: str) -> int:
    """Maximum distance by reordering the same instructions (greedy).

    We keep a count of remaining instructions per color. Repeating until empty:
    - consider colors we still have,
    - pick the one with the largest clockwise step from the current position,
    - travel there and consume one of that color.

    This is greedy but optimal here because each move's cost depends only on the
    current position and the chosen color, and taking the farthest legal move
    never blocks a better total for this ring.
    """

    remaining = Counter(parse_program(text))
    # Defensive validation (mirrors the Smalltalk error on unknown colors).
    for color in remaining:
        if color not in INDEX_OF:
            raise ValueError(f"Unknown waypoint color: {color!r}")

    position = 0
    distance = 0
    total = sum(remaining.values())
    for _ in range(total):
        # Candidates are colors still available; score each by travel distance.
        # max() with key= is an idiomatic "argmax" over a small fixed set.
        best_color = max(
            (color for color in COLORS if remaining[color] > 0),
            key=lambda color: clockwise_step(position, INDEX_OF[color]),
        )
        distance += clockwise_step(position, INDEX_OF[best_color])
        position = INDEX_OF[best_color]
        remaining[best_color] -= 1
        # Counter keeps zero-count entries; deleting is optional but keeps it tidy.
        if remaining[best_color] == 0:
            del remaining[best_color]
    return distance
