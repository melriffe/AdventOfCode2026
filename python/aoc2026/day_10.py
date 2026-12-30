"""Day 10: Icy Expanse.

Learning-oriented, idiomatic Python solution.

Puzzle
------
The input contains one or more rectangular regions separated by blank lines.
Each region is a grid with:
- ``@`` robots
- ``S`` shelters
- ``#`` walls
- ``.`` open ice

Part 1
  For each region, compute the minimum total movement cost to assign each robot
  to a distinct shelter (Manhattan-like grid movement around walls; cost is
  shortest path distance). The answer is the PRODUCT of these minima across
  regions.

Part 2
  A broadcast instruction moves *every* robot simultaneously one step in the
  same direction (up/down/left/right). Robots that would hit a wall or edge stay
  put. Find the minimum number of broadcast instructions so that every robot
  ends on some shelter (robots may share? goal checks each position is a
  shelter). The answer is the PRODUCT across regions.

This is a search problem:
- Part 1 reduces to assignment with shortest-path distances (BFS per robot,
  then backtracking/DFS to choose a minimum-cost matching because the regions
  are small).
- Part 2 is a state-space shortest path (A*). The state is the sorted tuple of
  all robot positions. Moves are the 4 directions applied to all robots at once.

Key Python ideas demonstrated
-----------------------------
- ``heapq`` provides a min-heap for A*'s priority queue.
- ``deque`` provides BFS queue.
- Tuples are hashable, so a tuple of positions can be used as a dict key / set
  member for visited states.
- Precomputing transition tables (where does index i go if we move north?)
  makes A* step generation cheap.
"""

from __future__ import annotations

from collections import deque
from dataclasses import dataclass
from heapq import heappop, heappush

# Directions as (name, delta_row, delta_col)
DIRS = [
    ("right", 0, 1),
    ("down", 1, 0),
    ("left", 0, -1),
    ("up", -1, 0),
]

INF = 10**9


@dataclass
class Region:
    rows: int
    cols: int
    cells: list[str]  # flat row-major, values '#', '.', '@', 'S'
    robots: list[int]  # flat indices
    shelters: list[int]  # flat indices

    @staticmethod
    def parse(text: str) -> "Region":
        lines = [line for line in text.splitlines() if line]
        rows = len(lines)
        cols = len(lines[0]) if rows else 0
        cells = ["#"] * (rows * cols)
        robots: list[int] = []
        shelters: list[int] = []
        for r, line in enumerate(lines):
            for c, ch in enumerate(line):
                idx = r * cols + c
                cells[idx] = ch
                if ch == "@":
                    robots.append(idx)
                elif ch == "S":
                    shelters.append(idx)
        return Region(rows, cols, cells, robots, shelters)

    def index(self, r: int, c: int) -> int:
        return r * self.cols + c

    def row_col(self, idx: int) -> tuple[int, int]:
        return divmod(idx, self.cols)

    def passable(self, idx: int) -> bool:
        return self.cells[idx] != "#"

    def neighbors(self, idx: int) -> list[int]:
        r, c = self.row_col(idx)
        result: list[int] = []
        if r > 0:
            n = idx - self.cols
            if self.passable(n):
                result.append(n)
        if r < self.rows - 1:
            n = idx + self.cols
            if self.passable(n):
                result.append(n)
        if c > 0:
            n = idx - 1
            if self.passable(n):
                result.append(n)
        if c < self.cols - 1:
            n = idx + 1
            if self.passable(n):
                result.append(n)
        return result

    def distances_from(self, start: int) -> list[int | None]:
        """BFS distances from start to every cell (None = unreachable)."""

        dist: list[int | None] = [None] * (self.rows * self.cols)
        dist[start] = 0
        q: deque[int] = deque([start])
        while q:
            cur = q.popleft()
            nd = dist[cur] + 1  # type: ignore[operator]
            for nb in self.neighbors(cur):
                if dist[nb] is None:
                    dist[nb] = nd
                    q.append(nb)
        return dist

    # --- Part 1 ---

    def cost_matrix(self) -> list[list[int]]:
        """cost[robot_i][shelter_j] = shortest path distance or INF."""

        matrix: list[list[int]] = []
        for robot in self.robots:
            dist = self.distances_from(robot)
            row: list[int] = []
            for shelter in self.shelters:
                d = dist[shelter]
                row.append(d if d is not None else INF)
            matrix.append(row)
        return matrix

    def minimum_instructions(self) -> int:
        """Minimum total distance to assign each robot a distinct shelter."""

        if len(self.robots) > len(self.shelters):
            raise ValueError("More robots than shelters")
        costs = self.cost_matrix()
        n = len(costs)
        if n == 0:
            return 0
        m = len(costs[0])
        used = [False] * m

        def best(robot: int, current: int, bound: int) -> int:
            # Simple branch-and-bound DFS over assignments.
            if current >= bound:
                return bound
            if robot == n:
                return current
            result = bound
            for col in range(m):
                if not used[col]:
                    nxt = current + costs[robot][col]
                    if nxt < result:
                        used[col] = True
                        result = best(robot + 1, nxt, result)
                        used[col] = False
            return result

        ans = best(0, 0, INF * 2)
        if ans >= INF:
            raise ValueError("No reachable shelter assignment")
        return ans

    # --- Part 2 ---

    def build_transitions(self) -> list[list[int]]:
        """For each direction, a table mapping cell index -> resulting index."""

        tables: list[list[int]] = []
        for _name, dr, dc in DIRS:
            table = list(range(self.rows * self.cols))
            for r in range(self.rows):
                for c in range(self.cols):
                    idx = self.index(r, c)
                    nr, nc = r + dr, c + dc
                    if 0 <= nr < self.rows and 0 <= nc < self.cols:
                        nidx = self.index(nr, nc)
                        if self.passable(nidx):
                            table[idx] = nidx
            tables.append(table)
        return tables

    def nearest_shelter_distances(self) -> list[int]:
        """Distance from every cell to the nearest shelter (multi-source BFS)."""

        dist = [INF] * (self.rows * self.cols)
        q: deque[int] = deque()
        for s in self.shelters:
            dist[s] = 0
            q.append(s)
        while q:
            cur = q.popleft()
            nd = dist[cur] + 1
            for nb in self.neighbors(cur):
                if nd < dist[nb]:
                    dist[nb] = nd
                    q.append(nb)
        return dist

    def minimum_broadcast_instructions(self) -> int:
        """A* search over simultaneous robot moves."""

        start = tuple(sorted(self.robots))
        if all(self.cells[pos] == "S" for pos in start):
            return 0
        transitions = self.build_transitions()
        nearest = self.nearest_shelter_distances()

        def heuristic(state: tuple[int, ...]) -> int:
            # max distance any robot still needs to reach some shelter
            return max(nearest[pos] for pos in state)

        # heap items: (priority, cost, state)
        heap: list[tuple[int, int, tuple[int, ...]]] = []
        start_h = heuristic(start)
        heappush(heap, (start_h, 0, start))
        best: dict[tuple[int, ...], int] = {start: 0}

        while heap:
            _prio, cost, state = heappop(heap)
            if cost != best.get(state):
                continue  # stale queue entry
            for table in transitions:
                nxt = tuple(sorted(table[pos] for pos in state))
                ncost = cost + 1
                if all(self.cells[pos] == "S" for pos in nxt):
                    return ncost
                if ncost < best.get(nxt, INF * 2):
                    best[nxt] = ncost
                    heappush(heap, (ncost + heuristic(nxt), ncost, nxt))

        raise ValueError("No broadcast solution")


def parse_regions(text: str) -> list[Region]:
    regions: list[Region] = []
    current: list[str] = []
    for line in text.splitlines():
        if line.strip() == "":
            if current:
                regions.append(Region.parse("\n".join(current)))
                current = []
        else:
            current.append(line.rstrip("\n"))
    if current:
        regions.append(Region.parse("\n".join(current)))
    # handle case where there were no blank-line separators but input is one block
    if not regions and text.strip():
        regions.append(Region.parse(text))
    return regions


def part1(text: str) -> int:
    regions = parse_regions(text)
    product = 1
    for region in regions:
        product *= region.minimum_instructions()
    return product


def part2(text: str) -> int:
    regions = parse_regions(text)
    product = 1
    for region in regions:
        product *= region.minimum_broadcast_instructions()
    return product
