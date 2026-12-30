"""Day 9: Peaceful Parlor.

Learning-oriented, idiomatic Python solution.

Puzzle
------
A board shows a tangled mess of traces (``| - F 7 L J``), empty cells ``.``,
and fixed cells ``#``. Part 1: deduce the shape of each ``.`` cell from its
neighbors (constraint propagation) and compute the board's total "print time".
Part 2: some boards are ambiguous; choose shapes for remaining ``.`` cells so
that all traces form ONE single closed loop, then compute the print time.

This is the most logic-heavy puzzle so far: Part 2 is a constraint-satisfaction
problem solved with propagation + backtracking search (with a union-find
"no premature loop" pruning), mirroring the Smalltalk reference.

Key Python ideas demonstrated
-----------------------------
- Dicts/sets model direction connectivity rules.
- A small backtracking solver with propagation is expressed as methods on a
  class because it carries mutable state (domains, union-find).
- Bitmasks represent domains (sets of possible shapes) compactly.
"""

from __future__ import annotations

from dataclasses import dataclass

DIRECTIONS = {
    "up": (-1, 0),
    "down": (1, 0),
    "left": (0, -1),
    "right": (0, 1),
}
OPPOSITE = {"up": "down", "down": "up", "left": "right", "right": "left"}
# Which directions each shape connects.
CONNECTIONS: dict[str, tuple[str, str]] = {
    "|": ("up", "down"),
    "-": ("left", "right"),
    "F": ("down", "right"),
    "7": ("down", "left"),
    "L": ("up", "right"),
    "J": ("up", "left"),
}
# Reverse lookup: a frozenset of two directions -> shape.
SHAPES = {frozenset(v): k for k, v in CONNECTIONS.items()}
SHAPE_CHARS = ["|", "-", "F", "7", "L", "J"]
PRINT_TIMES = {"|": 2, "-": 3, "F": 5, "7": 7, "L": 11, "J": 13}


def _bit_for_shape(shape: str) -> int:
    return 1 << SHAPE_CHARS.index(shape)


# Direction -> bitmask of shapes that connect in that direction.
DIRECTION_MASKS: dict[str, int] = {}
for _shape in SHAPE_CHARS:
    for _d in CONNECTIONS[_shape]:
        DIRECTION_MASKS[_d] = DIRECTION_MASKS.get(_d, 0) | _bit_for_shape(_shape)


def _popcount(mask: int) -> int:
    return mask.bit_count()


def _is_decided(mask: int) -> bool:
    # A power of two (single bit set) means exactly one shape remains.
    return mask != 0 and (mask & (mask - 1)) == 0


def _bit_index(mask: int) -> int:
    for i, shape in enumerate(SHAPE_CHARS):
        if mask & (1 << i):
            return i
    return -1


@dataclass
class Board:
    grid: list[list[str]]

    @property
    def rows(self) -> int:
        return len(self.grid)

    @property
    def cols(self) -> int:
        return len(self.grid[0]) if self.grid else 0

    def tile(self, r: int, c: int) -> str:
        return self.grid[r][c]

    def set_tile(self, r: int, c: int, value: str) -> None:
        self.grid[r][c] = value


def parse_board(text: str) -> Board:
    grid = [list(line) for line in text.splitlines() if line.strip()]
    return Board(grid)


def _neighbor_state(board: Board, r: int, c: int, direction: str) -> bool | str | None:
    """Return True/False if neighbor forces connection, 'unknown' if '.', None if out/#."""

    dr, dc = DIRECTIONS[direction]
    nr, nc = r + dr, c + dc
    if not (0 <= nr < board.rows and 0 <= nc < board.cols):
        return None
    tile = board.tile(nr, nc)
    if tile == "#":
        return None
    if tile == ".":
        return "unknown"
    required = OPPOSITE[direction]
    return required in CONNECTIONS[tile]


def deduce(board: Board) -> None:
    """Deterministically fill '.' cells forced by neighbor constraints.

    Repeats until a full pass makes no changes.
    """

    changed = True
    while changed:
        changed = False
        for r in range(board.rows):
            for c in range(board.cols):
                if board.tile(r, c) != ".":
                    continue
                required: list[str] = []
                possible: list[str] = []
                for direction in DIRECTIONS:
                    state = _neighbor_state(board, r, c, direction)
                    if state == "unknown":
                        possible.append(direction)
                    elif state is True:
                        required.append(direction)
                        possible.append(direction)
                shape = None
                if len(required) == 2:
                    shape = SHAPES.get(frozenset(required))
                if shape is None and len(possible) == 2:
                    shape = SHAPES.get(frozenset(possible))
                if shape is not None:
                    board.set_tile(r, c, shape)
                    changed = True


def total_print_time(board: Board) -> int:
    total = 0
    for r in range(board.rows):
        for c in range(board.cols):
            tile = board.tile(r, c)
            if tile in PRINT_TIMES:
                # position factor: 1 + (row-1) + 1000*(col-1), 1-based in puzzle
                factor = 1 + r + 1000 * c
                total += PRINT_TIMES[tile] * factor
    return total


def board_string(board: Board) -> str:
    return "\n".join("".join(row) for row in board.grid)


class LoopRepair:
    """Backtracking solver for Part 2: make all traces one single closed loop."""

    def __init__(self, board: Board) -> None:
        self.board = board
        deduce(self.board)
        self._init_cells()

    def _init_cells(self) -> None:
        # Collect non-'#' cells as the variables.
        self.cell_rows: list[int] = []
        self.cell_cols: list[int] = []
        index_of: dict[tuple[int, int], int] = {}
        for r in range(self.board.rows):
            for c in range(self.board.cols):
                if self.board.tile(r, c) == "#":
                    continue
                index_of[(r, c)] = len(self.cell_rows)
                self.cell_rows.append(r)
                self.cell_cols.append(c)
        self.n = len(self.cell_rows)
        # neighbors: list of dict direction -> neighbor index
        self.neighbors: list[dict[str, int]] = []
        for i in range(self.n):
            r, c = self.cell_rows[i], self.cell_cols[i]
            nbrs: dict[str, int] = {}
            for direction, (dr, dc) in DIRECTIONS.items():
                j = index_of.get((r + dr, c + dc))
                if j is not None:
                    nbrs[direction] = j
            self.neighbors.append(nbrs)
        # domains as bitmasks
        self.domains: list[int] = [0] * self.n
        for i in range(self.n):
            mask = 0
            for s_idx, shape in enumerate(SHAPE_CHARS):
                # a shape is allowed only if every direction it needs exists
                if all(d in self.neighbors[i] for d in CONNECTIONS[shape]):
                    mask |= 1 << s_idx
            tile = self.board.tile(self.cell_rows[i], self.cell_cols[i])
            if tile != ".":
                mask = _bit_for_shape(tile)
            self.domains[i] = mask
        self.undecided = sum(1 for m in self.domains if not _is_decided(m))
        # union-find for loop detection
        self.uf = list(range(self.n))

    def _find(self, x: int) -> int:
        while self.uf[x] != x:
            self.uf[x] = self.uf[self.uf[x]]
            x = self.uf[x]
        return x

    def _union(self, a: int, b: int) -> bool:
        ra, rb = self._find(a), self._find(b)
        if ra == rb:
            return False
        if ra < rb:
            self.uf[ra] = rb
        else:
            self.uf[rb] = ra
        return True

    def _decided(self, mask: int) -> bool:
        return _is_decided(mask)

    def _decrement_undecided(self, old: int, new: int) -> None:
        if (not self._decided(old)) and self._decided(new):
            self.undecided -= 1

    def _propagate(self, seeds: list[int]) -> list[int] | None:
        """Constraint propagation. Returns touched cells, or None on contradiction."""

        queue = list(seeds)
        queued = [False] * self.n
        touched: list[int] = []
        touched_set: set[int] = set()
        for i in seeds:
            if i not in touched_set:
                touched_set.add(i)
                touched.append(i)
            if not queued[i]:
                queued[i] = True
        # process queue (index-based to avoid O(n) pop(0))
        head = 0
        # also keep queued flags; but we may append
        while head < len(queue):
            cell = queue[head]
            head += 1
            queued[cell] = False
            mask = self.domains[cell]
            if mask == 0:
                return None
            for direction, other in self.neighbors[cell].items():
                reverse = OPPOSITE[direction]
                dir_mask = DIRECTION_MASKS[direction]
                opp_mask = DIRECTION_MASKS[reverse]
                other_mask = self.domains[other]
                new_mask = mask
                # if other cannot connect back, cell cannot connect out
                if (other_mask & opp_mask) == 0:
                    new_mask &= ~dir_mask
                # if other must connect back, cell must connect out
                if (other_mask & opp_mask) == other_mask and other_mask != 0:
                    new_mask &= dir_mask
                if new_mask == 0:
                    return None
                new_other = other_mask
                if (mask & dir_mask) == 0:
                    new_other &= ~opp_mask
                if (mask & dir_mask) == mask and mask != 0:
                    new_other &= opp_mask
                if new_other == 0:
                    return None
                if new_mask != mask:
                    self._decrement_undecided(mask, new_mask)
                    self.domains[cell] = new_mask
                    mask = new_mask
                    if cell not in touched_set:
                        touched_set.add(cell)
                        touched.append(cell)
                    if not queued[cell]:
                        queued[cell] = True
                        queue.append(cell)
                if new_other != other_mask:
                    self._decrement_undecided(other_mask, new_other)
                    self.domains[other] = new_other
                    if other not in touched_set:
                        touched_set.add(other)
                        touched.append(other)
                    if not queued[other]:
                        queued[other] = True
                        queue.append(other)
        return touched

    def _add_edges_for_cell(self, index: int) -> bool:
        """Union decided cell with its connected neighbors (no premature loops)."""

        mask = self.domains[index]
        if not self._decided(mask):
            return True
        shape = SHAPE_CHARS[_bit_index(mask)]
        for direction in CONNECTIONS[shape]:
            other = self.neighbors[index][direction]
            if other < index:
                if not self._union(index, other):
                    return False
        return True

    def _choose_variable(self) -> int:
        best = -1
        best_size = 7
        for i in range(self.n):
            mask = self.domains[i]
            if self._decided(mask):
                continue
            size = _popcount(mask)
            if size < best_size:
                best = i
                best_size = size
                if best_size == 2:
                    return best
        return best

    def _is_single_loop(self) -> bool:
        current = 0
        previous = -1
        count = 0
        while True:
            count += 1
            if count > self.n:
                return False
            shape = SHAPE_CHARS[_bit_index(self.domains[current])]
            next_dir = None
            for direction in CONNECTIONS[shape]:
                nxt = self.neighbors[current][direction]
                if nxt != previous:
                    next_dir = direction
                    break
            if next_dir is None:
                return False
            nxt = self.neighbors[current][next_dir]
            if nxt == 0:
                return count == self.n
            previous, current = current, nxt

    def _search(self) -> bool:
        chosen = self._choose_variable()
        if chosen == -1:
            return self._is_single_loop()
        mask = self.domains[chosen]
        for bit in range(len(SHAPE_CHARS)):
            if not (mask & (1 << bit)):
                continue
            saved_domains = self.domains[:]
            saved_uf = self.uf[:]
            saved_undecided = self.undecided
            self.domains[chosen] = 1 << bit
            self.undecided -= 1
            touched = self._propagate([chosen])
            if touched is not None:
                ok = self.undecided == 0 or all(self._add_edges_for_cell(i) for i in touched)
                if ok and self._search():
                    return True
            self.domains = saved_domains
            self.uf = saved_uf
            self.undecided = saved_undecided
        return False

    def solve_print_time(self) -> int:
        touched = self._propagate(list(range(self.n)))
        if touched is None:
            raise ValueError("No valid single-loop repair")
        if self.undecided == 0:
            if not self._is_single_loop():
                raise ValueError("No valid single-loop repair")
            return self._total()
        if not all(self._add_edges_for_cell(i) for i in touched):
            raise ValueError("Premature loop in mainboard")
        if not self._search():
            raise ValueError("No valid single-loop repair")
        return self._total()

    def _total(self) -> int:
        total = 0
        for i in range(self.n):
            shape = SHAPE_CHARS[_bit_index(self.domains[i])]
            r = self.cell_rows[i]
            c = self.cell_cols[i]
            factor = 1 + r + 1000 * c
            total += PRINT_TIMES[shape] * factor
        return total


def part1(text: str) -> int:
    board = parse_board(text)
    deduce(board)
    return total_print_time(board)


def part2(text: str) -> int:
    board = parse_board(text)
    return LoopRepair(board).solve_print_time()
