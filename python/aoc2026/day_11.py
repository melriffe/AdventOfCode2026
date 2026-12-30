"""Day 11: Sprawling Warehouse.

Learning-oriented, idiomatic Python solution.

Puzzle
------
The input is a small "assembly" program. Each line updates ``acc`` (an
accumulator / item location id), optionally guarded by ``if acc < N`` or
``if acc > N``. Operations are ``acc = acc +/- K`` or ``acc = K - acc``.

- Part 1: run the program starting from acc = 2026; return final acc.
- Part 2: count how many starting acc values produce final acc == 2026.

Part 2 is the interesting one: instead of testing values one by one, we work
*backwards* through the program, tracking which integer intervals of acc values
map to the target. Each instruction is an affine transform (x -> x+b or x -> b-x)
plus an optional conditional split, so preimages of intervals are intervals.
This is a classic "backward interval propagation" technique.

Key Python ideas demonstrated
-----------------------------
- Parsing into a small structured representation (tuples/dataclasses) keeps
  evaluation and reverse-mapping logic separate and clear.
- Integer interval arithmetic is just tuple math; merging/splitting intervals is
  explicit and testable.
- Walking a list in reverse with ``reversed(...)`` reads naturally.
"""

from __future__ import annotations

from dataclasses import dataclass


@dataclass(frozen=True)
class Instruction:
    # expression: left op right, where each side is "acc" or an int literal
    left: str
    op: str  # '+' or '-'
    right: str
    # condition: (op, value) or None, where op is '<' or '>'
    cond_op: str | None = None
    cond_value: int | None = None


def _parse_instruction(line: str) -> Instruction:
    statement = line
    cond_op = None
    cond_value = None
    if " if " in line:
        statement, cond_text = line.split(" if ", 1)
        parts = cond_text.strip().split()
        # "acc < 460" or "acc > 1055"
        cond_op = parts[1]
        cond_value = int(parts[2])
    tokens = statement.strip().split()
    # tokens: ['acc', '=', left, op, right]
    left, op, right = tokens[2], tokens[3], tokens[4]
    return Instruction(left=left, op=op, right=right, cond_op=cond_op, cond_value=cond_value)


def parse_program(text: str) -> list[Instruction]:
    return [_parse_instruction(line) for line in text.splitlines() if line.strip()]


def _value(token: str, acc: int) -> int:
    return acc if token == "acc" else int(token)


def _condition_holds(instr: Instruction, acc: int) -> bool:
    if instr.cond_op is None:
        return True
    assert instr.cond_value is not None
    if instr.cond_op == "<":
        return acc < instr.cond_value
    if instr.cond_op == ">":
        return acc > instr.cond_value
    raise ValueError(f"Unknown condition: {instr.cond_op}")


def run(program: list[Instruction], acc: int) -> int:
    """Execute the program from an initial accumulator value."""

    for instr in program:
        if not _condition_holds(instr, acc):
            continue
        left = _value(instr.left, acc)
        right = _value(instr.right, acc)
        if instr.op == "+":
            acc = left + right
        elif instr.op == "-":
            acc = left - right
        else:
            raise ValueError(f"Unknown op: {instr.op}")
    return acc


# --- Part 2: backward interval propagation ---

# A closed integer interval [lo, hi].
Interval = tuple[int, int]

# Sentinels for unbounded ends (big enough to dwarf any real value).
NEG_INF = -(10**30)
POS_INF = 10**30


def _cond_interval(instr: Instruction) -> Interval:
    assert instr.cond_op is not None and instr.cond_value is not None
    if instr.cond_op == "<":
        return (NEG_INF, instr.cond_value - 1)
    if instr.cond_op == ">":
        return (instr.cond_value + 1, POS_INF)
    raise ValueError(f"Unknown condition: {instr.cond_op}")


def _intersect(a: Interval, b: Interval) -> Interval | None:
    lo = max(a[0], b[0])
    hi = min(a[1], b[1])
    return (lo, hi) if lo <= hi else None


def _subtract_interval(cut: Interval, interval: Interval) -> list[Interval]:
    """Return parts of ``interval`` that are NOT in ``cut``."""

    lo, hi = interval
    cut_lo, cut_hi = cut
    if cut_lo > hi or cut_hi < lo:
        return [(lo, hi)]
    parts: list[Interval] = []
    if cut_lo > lo:
        parts.append((lo, min(hi, cut_lo - 1)))
    if cut_hi < hi:
        parts.append((max(lo, cut_hi + 1), hi))
    return parts


def _affine(instr: Instruction) -> tuple[int, int]:
    """Return (a, b) for f(x) = a*x + b representing the instruction effect."""

    def coeff(token: str) -> tuple[int, int]:
        if token == "acc":
            return (1, 0)
        return (0, int(token))

    la, lb = coeff(instr.left)
    ra, rb = coeff(instr.right)
    if instr.op == "+":
        return (la + ra, lb + rb)
    if instr.op == "-":
        return (la - ra, lb - rb)
    raise ValueError(f"Unknown op: {instr.op}")


def _preimage(interval: Interval, a: int, b: int) -> Interval:
    """Preimage of interval [lo,hi] under f(x)=a*x+b.

    For a == 1:  f(x)=x+b -> x in [lo-b, hi-b].
    For a == -1: f(x)=b-x -> x in [b-hi, b-lo].
    """

    lo, hi = interval
    if a == 1:
        return (lo - b, hi - b)
    if a == -1:
        return (b - hi, b - lo)
    # Should not occur for this puzzle's instruction set.
    raise ValueError(f"Unsupported affine coefficient a={a}")


def _merge(intervals: list[Interval]) -> list[Interval]:
    """Merge overlapping/adjacent intervals."""

    if not intervals:
        return []
    intervals = sorted(intervals)
    merged: list[Interval] = [intervals[0]]
    for lo, hi in intervals[1:]:
        last_lo, last_hi = merged[-1]
        if lo <= last_hi + 1:
            merged[-1] = (last_lo, max(last_hi, hi))
        else:
            merged.append((lo, hi))
    return merged


def count_preimages(program: list[Instruction], target: int) -> int:
    """Count starting acc values that produce ``target`` after the program.

    We walk instructions backwards. ``current`` is a disjoint set of intervals
    of acc values (before the next-processed instruction) that will land on
    ``target`` at the end.
    """

    current: list[Interval] = [(target, target)]
    for instr in reversed(program):
        nxt: list[Interval] = []
        a, b = _affine(instr)
        if instr.cond_op is None:
            # Unconditional: every x maps through f, so preimage of current.
            for interval in current:
                nxt.append(_preimage(interval, a, b))
        else:
            cond = _cond_interval(instr)
            for interval in current:
                # Case 1: condition holds -> acc was transformed by f.
                pre = _preimage(interval, a, b)
                hit = _intersect(pre, cond)
                if hit is not None:
                    nxt.append(hit)
                # Case 2: condition fails -> acc passed through unchanged.
                for part in _subtract_interval(cond, interval):
                    nxt.append(part)
        current = _merge(nxt)
    return sum(hi - lo + 1 for lo, hi in current)


def part1(text: str) -> int:
    return run(parse_program(text), 2026)


def part2(text: str) -> int:
    return count_preimages(parse_program(text), 2026)
