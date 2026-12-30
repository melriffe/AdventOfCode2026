"""Day 7: Lava Flows.

Learning-oriented, idiomatic Python solution.

Puzzle
------
We are given instructions locating named points in 2D (x, y):
- ``A is at 10606,13707``      -> absolute position
- ``B is +17,-161 from A``     -> B = A + delta
- ``D is between E and B``     -> D is the midpoint: 2D = E + B

Some points can be determined from the constraints (including SHOVEL and X).

- Part 1: coordinates of SHOVEL.
- Part 2: coordinates of X.

Approach
--------
This is a small system of linear equations. Each coordinate (x and y handled
separately) is an affine expression:  constant + sum(coeff * variable).

We store each known/resolved variable as an affine expression over a (shrinking)
set of basis variables. When we see an equation, we substitute knowns and then
solve for one remaining variable (preferring a +/-1 coefficient to keep numbers
nice), eliminating it from all other expressions.

This mirrors the Smalltalk reference but uses Python dicts and
``fractions.Fraction`` for exact rational arithmetic.

Key Python ideas demonstrated
-----------------------------
- ``fractions.Fraction`` gives exact rational numbers (no float rounding).
- Dataclasses / small classes can model domain concepts; here a lightweight
  ``Affine`` class keeps the algebra readable.
- Dict comprehension / iteration makes substitution straightforward.
"""

from __future__ import annotations

from dataclasses import dataclass, field
from fractions import Fraction


@dataclass
class Affine:
    """An affine expression: constant + sum(coeff[name] * name).

    ``coeffs`` maps variable name -> Fraction coefficient. Zero coefficients are
    removed to keep expressions small.
    """

    constant: Fraction = Fraction(0)
    coeffs: dict[str, Fraction] = field(default_factory=dict)

    @staticmethod
    def const(value: int | Fraction) -> "Affine":
        return Affine(Fraction(value), {})

    @staticmethod
    def var(name: str) -> "Affine":
        return Affine(Fraction(0), {name: Fraction(1)})

    def is_determined(self) -> bool:
        return len(self.coeffs) == 0

    def coeff(self, name: str) -> Fraction:
        return self.coeffs.get(name, Fraction(0))

    def add_const(self, value: Fraction) -> None:
        self.constant += value

    def add_term(self, name: str, value: Fraction) -> None:
        new = self.coeff(name) + value
        if new == 0:
            self.coeffs.pop(name, None)
        else:
            self.coeffs[name] = new

    def scaled(self, factor: Fraction) -> "Affine":
        return Affine(
            self.constant * factor,
            {name: coeff * factor for name, coeff in self.coeffs.items()},
        )

    def plus(self, other: "Affine") -> "Affine":
        result = self.scaled(Fraction(1))
        result.add_const(other.constant)
        for name, coeff in other.coeffs.items():
            result.add_term(name, coeff)
        return result

    def substituted(self, name: str, replacement: "Affine") -> "Affine":
        """Replace ``name`` with ``replacement``."""

        factor = self.coeff(name)
        if factor == 0:
            return self
        result = replacement.scaled(factor)
        for n, coeff in self.coeffs.items():
            if n != name:
                result.add_term(n, coeff)
        result.add_const(self.constant)
        return result

    def solve_for(self, name: str, target: Fraction) -> "Affine":
        """Given self == target, return an expression for ``name``.

        Requires coeff(name) != 0.
        """

        coeff = self.coeff(name)
        result = Affine.const((target - self.constant) / coeff)
        for n, c in self.coeffs.items():
            if n != name:
                result.add_term(n, (-c) / coeff)
        return result


class LavaMap:
    """Parses instructions and resolves coordinates."""

    def __init__(self, text: str) -> None:
        self.equations: list[tuple[dict[str, int], int, int]] = []
        for line in text.splitlines():
            self._add_line(line)

    def _add_line(self, line: str) -> None:
        tokens = line.split()
        if len(tokens) < 4:
            return
        name = tokens[0]
        # "A is at x,y"
        if tokens[2] == "at":
            x, y = _parse_point(tokens[3])
            self.equations.append(({name: 1}, x, y))
            return
        # "B is +dx,+dy from A"
        if tokens[3] == "from":
            dx, dy = _parse_point(tokens[2])
            other = tokens[4]
            self.equations.append(({name: 1, other: -1}, dx, dy))
            return
        # "D is between E and B"  => 2D - E - B = 0
        if tokens[2] == "between":
            a = tokens[3]
            b = tokens[5]
            self.equations.append(({name: 2, a: -1, b: -1}, 0, 0))

    def _solve_coordinate(self, coord_index: int) -> dict[str, Affine]:
        """Solve one axis (0=x, 1=y) returning name -> Affine."""

        env: dict[str, Affine] = {}

        def expr_for(name: str) -> Affine:
            return env.get(name, Affine.var(name))

        for coeffs, x_target, y_target in self.equations:
            target = Fraction(x_target if coord_index == 0 else y_target)
            total = Affine.const(0)
            for name, coeff in coeffs.items():
                total = total.plus(expr_for(name).scaled(Fraction(coeff)))
            # substitute/eliminate
            if total.is_determined():
                if total.constant != target:
                    raise ValueError("Inconsistent location instructions")
                continue
            pivot = _choose_pivot(total)
            replacement = total.solve_for(pivot, target)
            # update all existing expressions
            for name in list(env.keys()):
                env[name] = env[name].substituted(pivot, replacement)
            # also substitute pivot in itself-referential cases not needed,
            # but ensure expressions using pivot get replaced; new vars not in env
            # are represented implicitly as variables, so we only rewrite env.
            # However total may reference vars not in env: that's fine because
            # env holds resolved ones; unresolved ones are implicit.
            # We must also replace pivot inside env entries that were implicit?
            # They weren't in env, so nothing to do. Store pivot's resolution.
            # But we also need to substitute pivot into any other equation-derived
            # expressions later via expr_for reading env. So record pivot.
            env[pivot] = replacement
            # And rewrite replacement's dependencies? replacement may contain vars
            # that are themselves resolved in env already; normalize by substituting
            # known env vars into it.
            env[pivot] = _normalize(env[pivot], env, exclude=pivot)
            # Also normalize others against newly added pivot.
            for name in list(env.keys()):
                if name != pivot:
                    env[name] = env[name].substituted(pivot, env[pivot])
                    env[name] = _normalize(env[name], env, exclude=name)
        # final normalization pass
        changed = True
        while changed:
            changed = False
            for name in list(env.keys()):
                new_expr = _normalize(env[name], env, exclude=name)
                if new_expr.coeffs != env[name].coeffs or new_expr.constant != env[name].constant:
                    env[name] = new_expr
                    changed = True
        return env

    def coordinates_of(self, name: str) -> tuple[int, int] | None:
        x_env = self._solve_coordinate(0)
        y_env = self._solve_coordinate(1)
        x_expr = x_env.get(name, Affine.var(name))
        y_expr = y_env.get(name, Affine.var(name))
        # fully normalize against env
        x_expr = _normalize(x_expr, x_env, exclude=name)
        y_expr = _normalize(y_expr, y_env, exclude=name)
        if not x_expr.is_determined() or not y_expr.is_determined():
            return None
        # Convert Fraction to int (should be integral)
        return (int(x_expr.constant), int(y_expr.constant))


def _normalize(expr: Affine, env: dict[str, Affine], exclude: str | None = None) -> Affine:
    """Substitute any resolved variables from env into expr."""

    result = expr
    # iterate over a snapshot since we may rebuild
    for name in list(result.coeffs.keys()):
        if name == exclude:
            continue
        if name in env and name != exclude:
            replacement = env[name]
            # avoid infinite self-substitution
            if replacement.is_determined() or name not in replacement.coeffs:
                result = result.substituted(name, replacement)
    return result


def _choose_pivot(expr: Affine) -> str:
    """Pick a variable to eliminate, preferring coefficient +/-1."""

    for name, coeff in expr.coeffs.items():
        if abs(coeff) == 1:
            return name
    # deterministic fallback
    return next(iter(expr.coeffs))


def _parse_point(text: str) -> tuple[int, int]:
    # "10606,13707" or "+17,-161"
    a, b = text.split(",")
    return (int(a), int(b))


def part1(text: str) -> tuple[int, int]:
    coords = LavaMap(text).coordinates_of("SHOVEL")
    if coords is None:
        raise ValueError("SHOVEL location could not be determined")
    return coords


def part2(text: str) -> tuple[int, int]:
    coords = LavaMap(text).coordinates_of("X")
    if coords is None:
        raise ValueError("X location could not be determined")
    return coords
