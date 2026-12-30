"""Shared helpers for reading Advent of Code exercise inputs.

Learning notes:
- This mirrors the Smalltalk ``AocInput class >> contentsOfFile:`` helper.
- We resolve paths relative to the *repository root* (two levels up from this
  file: ``python/aoc2026/input.py`` -> repo root), so tests can be run from the
  ``python/`` directory or from the repo root and still find ``data/day_01.data``.
- ``pathlib.Path`` is the idiomatic modern Python way to work with filesystem
  paths (instead of stringly-typed ``os.path`` operations).
"""

from __future__ import annotations

from pathlib import Path


def repo_root() -> Path:
    """Return the repository root directory.

    ``Path(__file__)`` is the path to this source file. ``resolve()`` makes it
    absolute, and ``parents[2]`` walks up: aoc2026/ -> python/ -> repo root.
    """

    return Path(__file__).resolve().parents[2]


def read_text(relative_path: str) -> str:
    """Read a text file from the repository root.

    ``relative_path`` uses the same convention as the Smalltalk code, e.g.
    ``"data/day_01.data"``.

    We pass ``encoding="utf-8"`` explicitly so behavior is predictable across
    systems. (The exercise data is plain ASCII/UTF-8 text.)
    """

    return (repo_root() / relative_path).read_text(encoding="utf-8")
