"""Day 4: Perilous Pier.

Learning-oriented, idiomatic Python solution.

Puzzle
------
Each line is a damaged barcode: letters are colors, ``?`` is unknown. A barcode
can be printed by repeating some base pattern of length *p*. We want the smallest
*p* (fewest printer instructions) consistent with the known colors.

- Part 1: sum the minimum period over each barcode line.
- Part 2: remove newlines to form one long barcode and compute its minimum
  period.

Key Python ideas demonstrated
-----------------------------
- The "period fits" test: for a candidate period ``p``, every position ``i``
  must agree with position ``i % p``. Unknowns (``?``) are wildcards.
- A simple nested loop is clear and plenty fast for the input sizes here.
- Functions take/return plain strings/lists; no class is required.
"""

from __future__ import annotations


def parse_barcodes(text: str) -> list[str]:
    """Return non-empty barcode lines, stripped of line endings."""

    return [line.strip() for line in text.splitlines() if line.strip()]


def minimum_instructions(barcode: str) -> int:
    """Smallest period p such that the barcode could repeat every p colors.

    We try p = 1..len(barcode). For a fixed p, we check each index i: if the
    char is known, it constrains bucket (i % p). Two known chars in the same
    bucket must match. The first (smallest) p that fits is the answer.
    """

    n = len(barcode)
    for period in range(1, n + 1):
        if period_fits(barcode, period):
            return period
    return n


def period_fits(barcode: str, period: int) -> bool:
    """Check whether ``barcode`` is consistent with a repeating pattern of
    length ``period``.

    ``known`` holds the required color for each position in the pattern, or
    ``None`` if that position has only been seen as ``?`` so far.
    """

    known: list[str | None] = [None] * period
    for i, ch in enumerate(barcode):
        if ch == "?":
            continue
        bucket = i % period
        if known[bucket] is None:
            known[bucket] = ch
        elif known[bucket] != ch:
            return False
    return True


def part1(text: str) -> int:
    """Sum of minimum instructions over all barcodes."""

    return sum(minimum_instructions(bc) for bc in parse_barcodes(text))


def part2(text: str) -> int:
    """Minimum instructions for the single barcode formed by joining all lines."""

    combined = "".join(parse_barcodes(text))
    return minimum_instructions(combined)
