"""Advent of Code 2026 — Python learning implementation.

This package is a parallel, additive implementation alongside the original
GNU Smalltalk project at the repository root. The Smalltalk version is the
canonical/original implementation; this Python version exists as a learning
resource.

Package layout notes (Python idioms):
- ``aoc2026`` is a regular package (a directory with ``__init__.py``). That
  makes modules importable as ``aoc2026.day_01``.
- ``__all__`` declares the public names intentionally exported by the package.
  It is optional, but it documents intent and controls ``from aoc2026 import *``.
"""

__all__ = ["day_01", "input"]
