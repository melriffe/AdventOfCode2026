"""Day 8: Word Pass.

Learning-oriented, idiomatic Python solution.

Puzzle
------
Starting from a seed string, extend it by steps: at step 1 append reverse of
positions 1..1 (1-based in puzzle text), step 2 append reverse of 1..3, step 3
append reverse of 1..5, etc. (The Smalltalk code makes this concrete.)

- Part 1: build/derive enough characters and return the password slice at
  (start, length).
- Part 2: same, but starting at start + 10^14 (way beyond what you can build).

Key Python ideas demonstrated
-----------------------------
- For Part 1 the string is small enough to just build a list of characters.
- For Part 2 we cannot materialize the string. Instead we define a recursive/
  index-mapping function ``char_at(i)`` that maps a large index back into the
  original seed by reversing the construction rule. This is a common trick:
  understand the generation function well enough to query it lazily.
"""

from __future__ import annotations

from dataclasses import dataclass


@dataclass
class WordPass:
    seed: str
    password_start: int
    password_length: int


def parse(text: str) -> WordPass:
    seed = ""
    start = 0
    length = 0
    for line in text.splitlines():
        if ":" not in line:
            continue
        key, value = line.split(":", 1)
        key = key.strip()
        value = value.strip()
        if key == "Seed":
            seed = value
        elif key == "Password start":
            start = int(value)
        elif key == "Password length":
            length = int(value)
    return WordPass(seed=seed, password_start=start, password_length=length)


def _length_at(seed_len: int, step: int) -> int:
    """Total length after ``step`` extension steps.

    Step k appends k characters (reversed slice of length k), so total added
    after n steps is 1+2+...+n = n*(n+1)/2.
    """

    return seed_len + step * (step + 1) // 2


def _step_for(index: int, seed_len: int) -> int:
    """Smallest step whose total length >= index (1-based index)."""

    # Solve n*(n+1)/2 >= index - seed_len approximately.
    remaining = max(0, index - seed_len)
    # quadratic: n^2 + n - 2*remaining >= 0
    estimate = int(((1 + 8 * remaining) ** 0.5 - 1) // 2)
    if estimate < 0:
        estimate = 0
    while _length_at(seed_len, estimate) < index:
        estimate += 1
    while estimate > 0 and _length_at(seed_len, estimate - 1) >= index:
        estimate -= 1
    return estimate


def char_at(index: int, seed: str) -> str:
    """Return the 1-based character at ``index`` without building the string.

    If index is within the seed, return it directly. Otherwise find which step
    produced it: step s produced indices (_length_at(s-1)+1 .. _length_at(s)),
    which are the reverse of source positions (s .. 2*s-1)?  Wait - derive from
    the Smalltalk code:

    Smalltalk:
      finish := step * 2 - 1.
      finish to: step by: -1 do: [:index | letters add: (letters at: index)].

    So step 1 (step=1): finish=1, adds letters[1] => appends 1 char.
    step 2 (step=2): finish=3, adds letters[3], letters[2] => 2 chars.
    step 3 (step=3): finish=5, adds 5,4,3 => 3 chars.

    Thus step s appends s chars: source positions 2*s-1 down to s.
    The k-th char produced by step s (k=1-based within that step) is
    source position (2*s - k).

    We map the queried index back to that source position and repeat until we
    land inside the original seed.
    """

    pos = index
    seed_len = len(seed)
    while pos > seed_len:
        step = _step_for(pos, seed_len)
        # offset within this step's appended block (1-based)
        offset = pos - _length_at(seed_len, step - 1)
        # source position is (2*step - offset)
        pos = 2 * step - offset
    return seed[pos - 1]


def password_at(seed: str, start: int, length: int) -> str:
    return "".join(char_at(start + i, seed) for i in range(length))


def extend_until(seed: str, desired_length: int) -> str:
    """Build the string explicitly (useful for small examples / tests)."""

    letters = list(seed)
    step = 1
    while len(letters) < desired_length:
        finish = step * 2 - 1  # 1-based
        # append reverse of positions step..finish (1-based)
        for idx in range(finish, step - 1, -1):
            letters.append(letters[idx - 1])  # convert to 0-based
        step += 1
    return "".join(letters)


def part1(text: str) -> str:
    wp = parse(text)
    return password_at(wp.seed, wp.password_start, wp.password_length)


def part2(text: str) -> str:
    wp = parse(text)
    return password_at(wp.seed, wp.password_start + 100000000000000, wp.password_length)
