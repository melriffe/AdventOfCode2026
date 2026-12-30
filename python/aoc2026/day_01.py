"""Day 1: Dusty Shed.

Learning-oriented Python implementation.

This module is intentionally *idiomatic Python*, not a structural copy of the
original GNU Smalltalk solution (``lib/day_01.st``). Both solve the same puzzle
and agree on the same answers, but each should read naturally in its own
language.

Puzzle
------
The input is a container-ID inventory: one integer per line.

- Part 1: find the three most common IDs and return their product.
- Part 2: find the three least common IDs and return their product.

Key Python ideas demonstrated
-----------------------------
- ``collections.Counter`` is the standard-library "multiset"/frequency map. It
  counts how many times each value appears (the Python analog of Smalltalk's
  ``Bag``/``asBag`` + count queries).
- ``math.prod`` multiplies the items in an iterable (like a fold/inject with
  ``*`` starting at 1).
- Small, pure functions (``parse_ids``, ``part1``, ``part2``) are a common,
  idiomatic way to structure small puzzle solutions in Python.
- Type hints document what values flow in and out; they are checked by tools
  (not enforced at runtime).
"""

from __future__ import annotations

from collections import Counter
from math import prod


def parse_ids(text: str) -> list[int]:
    """Parse puzzle input into a list of integer IDs.

    How it works:
    - ``text.splitlines()`` splits on line boundaries and handles both Unix
      (``\n``) and Windows (``\r\n``) newlines.
    - ``line.strip()`` removes surrounding whitespace; we skip empty lines so a
      trailing newline in the input file doesn't produce a bogus value.
    - The ``[...]`` is a list comprehension: a compact, readable way to build a
      new list by transforming each item.

    We return a list (preserving the input order) because that is the most
      direct representation of "the lines we were given". Counting comes next.
    """

    return [int(line) for line in text.splitlines() if line.strip()]


def part1(text: str) -> int:
    """Answer Part 1: product of the three most common IDs.

    ``Counter(iterable)`` tallies frequencies. ``most_common(n)`` returns the
    ``n`` items with the highest counts as ``(value, count)`` pairs, ordered
    from most common to least common.

    We only need the ID values (not the counts), so we unpack each pair as
    ``(id_, _count)``. The leading underscore is a convention meaning "this
    value is intentionally unused".
    """

    counts = Counter(parse_ids(text))
    top_ids = [id_ for id_, _count in counts.most_common(3)]
    return prod(top_ids)


def part2(text: str) -> int:
    """Answer Part 2: product of the three least common IDs.

    ``most_common()`` with no argument returns *all* items, most-common first.
    Reversing that list gives least-common first. We then take the first three.

    (For this puzzle the input has a clear bottom three; if there were ties,
    ``Counter.most_common`` breaks equal-count ties by first-seen order, which
    makes the result deterministic.)
    """

    counts = Counter(parse_ids(text))
    least_common_first = list(reversed(counts.most_common()))
    bottom_ids = [id_ for id_, _count in least_common_first[:3]]
    return prod(bottom_ids)
