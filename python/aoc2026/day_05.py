"""Day 5: Rhythmic Factory.

Learning-oriented, idiomatic Python solution.

Puzzle
------
A fancy microwave has a set of buttons. Starting at 0, we may press at most 3
buttons (a sequence, in order, each time applying a button to the current
number). Each button is one of:
- ``[N]``      append digits N (e.g. 0 -> 33 after pressing [3] twice)
- ``[*N]``     multiply by N
- ``[/N]``     integer divide by N (floor)
- ``[A->B]``   replace all occurrences of string A with B in the decimal form
- ``[oct]``    reinterpret the decimal digits as an octal literal (123 -> 0o123 = 83? wait: 123 octal is 83 decimal? Let's compute: 1*64+2*8+3=83, but example says 173)
  (see note below)
- ``[bksp]``   backspace: drop the last decimal digit (26 -> 2, 2 -> 0)

Part 1: sum of all distinct values reachable in at most 3 presses.
Part 2: sum of all distinct values reachable by any number of presses, but a
result with more than 4 digits is "blocked" (treated as doing nothing / not
produced).

Note on [oct]
-------------
The Smalltalk reference computes ``(String streamContents: [:s | value printOn: s
base: 8]) asInteger``. That means: take the value's *octal representation* and
read those digits back as a decimal number. So 123 (decimal) -> "173" in octal
-> 173 (decimal). Pressing again gives 255 (0173 octal digits read as decimal).
This is a digit-reinterpretation, not a numeric base conversion in the usual
direction.

Key Python ideas demonstrated
-----------------------------
- Represent each button as a small callable (a function). This makes applying a
  button just ``button(value)``.
- Parsing dispatches on the token's prefix/content to build the right callable.
- Breadth-first expansion over a ``set`` of reachable values models "any number
  of presses" naturally; for Part 1 we just stop after 3 rounds.
"""

from __future__ import annotations

from collections.abc import Callable


Button = Callable[[int], int]


def parse_buttons(text: str) -> list[Button]:
    """Parse the bracketed button tokens from the input into callables."""

    buttons: list[Button] = []
    token: list[str] | None = None
    for ch in text:
        if ch == "[":
            token = []
        elif ch == "]":
            if token is not None:
                buttons.append(_button_for("".join(token)))
                token = None
        elif token is not None:
            token.append(ch)
    return buttons


def _button_for(token: str) -> Button:
    """Build the callable implementing one button token."""

    if token.startswith("*"):
        factor = int(token[1:])
        return lambda value, factor=factor: value * factor

    if token.startswith("/"):
        divisor = int(token[1:])
        # Puzzle states division rounds down; Python's // does floor division,
        # which matches for positive values used here.
        return lambda value, divisor=divisor: value // divisor

    if token == "oct":
        def oct_button(value: int) -> int:
            # Reinterpret: format value as octal digits, then read as decimal.
            # format(value, 'o') gives the octal string without a '0o' prefix.
            return int(format(value, "o"))

        return oct_button

    if token == "bksp":
        def bksp(value: int) -> int:
            s = str(value)
            return 0 if len(s) == 1 else int(s[:-1])

        return bksp

    # Replacement button looks like "A->B" (arrow at position 1 in Smalltalk,
    # i.e. "from->to" where 'from' can be one or more chars).
    if "->" in token:
        left, right = token.split("->", 1)
        return lambda value, left=left, right=right: int(str(value).replace(left, right))

    # Otherwise it's a plain digit-append button like "9" or "123".
    def append(value: int, digits: str = token) -> int:
        if value == 0:
            return int(digits)
        # String concatenation mirrors "display then press" semantics.
        return int(str(value) + digits)

    return append


def _expand(frontier: set[int], reached: set[int], buttons: list[Button], maximum: int | None) -> set[int]:
    """One round of button presses.

    From every value in ``frontier``, try each button. A result is accepted if
    it is within ``maximum`` (when given) and not already reached. Newly reached
    values form the next frontier.

    This is a standard "BFS layer" over an implicit graph.
    """

    next_frontier: set[int] = set()
    for value in frontier:
        for button in buttons:
            result = button(value)
            if maximum is not None and result > maximum:
                continue
            if result not in reached:
                next_frontier.add(result)
    reached.update(next_frontier)
    return next_frontier


def reachable_values(text: str, presses: int | None = 3, maximum: int | None = None) -> set[int]:
    """Values reachable from 0.

    - ``presses`` limits the number of button presses (None means unlimited).
    - ``maximum`` discards results above this value (used for Part 2's 4-digit
      limit of 9999).
    """

    buttons = parse_buttons(text)
    reached: set[int] = {0}
    frontier: set[int] = {0}
    rounds = 0
    while frontier and (presses is None or rounds < presses):
        frontier = _expand(frontier, reached, buttons, maximum)
        rounds += 1
    return reached


def part1(text: str) -> int:
    """Sum of distinct values reachable in at most 3 presses."""

    return sum(reachable_values(text, presses=3, maximum=None))


def part2(text: str) -> int:
    """Sum of distinct values reachable with any number of presses, 4-digit max."""

    return sum(reachable_values(text, presses=None, maximum=9999))
