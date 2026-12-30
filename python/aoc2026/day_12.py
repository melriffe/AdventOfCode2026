"""Day 12: Unfathomable Workshop.

Learning-oriented, idiomatic Python solution.

Puzzle
------
The input describes several named "rooms". Each room is given twice as a 19x19
(or N x N) grid: a "recursive" map whose cells contain room names (letters/digits)
meaning "this cell is itself that room at one level deeper", and a "plain" map
showing open cells (``.``) and walls (``#``). Rooms connect to neighbors through
openings on their north/south/west/east edges.

We want the shortest path from the west entrance of room ``T`` to its east
entrance when the map is recursively expanded ``N`` times.

This is a path-shortening problem on a recursively defined graph. Instead of
materializing the huge expanded map, we compute, for each room at each recursion
level, the shortest-path distance between every pair of its four edge ports
(N,S,W,E). At level 0 a room is its plain grid (BFS). At level k a room is a grid
of subrooms at level k-1: we build a small graph whose nodes are subroom-ports
and edges are (a) within-subroom port-to-port distances from level k-1 and (b)
cost-1 moves between adjacent subrooms that share an open border, then
shortest-path (Dijkstra) between the room's own boundary ports.

The sample and the puzzle use 8 expansions for the full answer.

Key Python ideas demonstrated
-----------------------------
- Memoization (a dict cache) avoids recomputing (room, level) distances.
- ``heapq`` for Dijkstra's algorithm on the small boundary graph.
- Dataclasses/tuples keep parsed structures explicit.
"""

from __future__ import annotations

from collections import deque
from dataclasses import dataclass
from heapq import heappop, heappush

DIRECTIONS = ("N", "S", "W", "E")
OPPOSITE = {"N": "S", "S": "N", "W": "E", "E": "W"}
DELTA = {"N": (-1, 0), "S": (1, 0), "W": (0, -1), "E": (0, 1)}
INF = 10**15


@dataclass
class Room:
    name: str
    recursive: list[str]
    plain: list[str]


def parse_rooms(text: str) -> dict[str, Room]:
    lines = [line.rstrip("\n") for line in text.splitlines() if line.strip()]
    # Determine room size from the first non-"Room" line.
    room_size = 0
    for line in lines:
        if not line.startswith('Room "'):
            room_size = len(line)
            break
    if room_size == 0:
        room_size = 19

    rooms: dict[str, Room] = {}
    i = 0
    while i < len(lines):
        line = lines[i]
        if line.startswith('Room "'):
            name = line[6]  # character after Room "
            i += 1
            rec = [lines[i + k] for k in range(room_size)]
            i += room_size
            plain = [lines[i + k] for k in range(room_size)]
            i += room_size
            rooms[name] = Room(name=name, recursive=rec, plain=plain)
        else:
            i += 1
    return rooms


def _opening(plain: list[str], direction: str) -> tuple[int, int] | None:
    """Return (row, col) of the '.' opening on the given edge, or None."""

    size = len(plain)
    if direction == "N":
        for c in range(size):
            if plain[0][c] == ".":
                return (0, c)
    elif direction == "S":
        for c in range(size):
            if plain[size - 1][c] == ".":
                return (size - 1, c)
    elif direction == "W":
        for r in range(size):
            if plain[r][0] == ".":
                return (r, 0)
    elif direction == "E":
        for r in range(size):
            if plain[r][size - 1] == ".":
                return (r, size - 1)
    return None


def _mundane_distances(plain: list[str]) -> dict[tuple[str, str], int | None]:
    """Shortest-path distances between edge openings on a plain room grid (BFS)."""

    size = len(plain)
    result: dict[tuple[str, str], int | None] = {}
    # Precompute BFS from each direction's opening.
    dist_maps: dict[str, list[list[int]]] = {}
    for d in DIRECTIONS:
        start = _opening(plain, d)
        dist = [[-1] * size for _ in range(size)]
        if start is not None:
            q: deque[tuple[int, int]] = deque([start])
            dist[start[0]][start[1]] = 0
            while q:
                r, c = q.popleft()
                nd = dist[r][c] + 1
                for dr, dc in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                    nr, nc = r + dr, c + dc
                    if 0 <= nr < size and 0 <= nc < size and plain[nr][nc] == "." and dist[nr][nc] < 0:
                        dist[nr][nc] = nd
                        q.append((nr, nc))
        dist_maps[d] = dist

    for a in DIRECTIONS:
        for b in DIRECTIONS:
            goal = _opening(plain, b)
            val: int | None = None
            if goal is not None and _opening(plain, a) is not None:
                d = dist_maps[a][goal[0]][goal[1]]
                if d >= 0:
                    val = d
            result[(a, b)] = val
    return result


class Workshop:
    def __init__(self, rooms: dict[str, Room]) -> None:
        self.rooms = rooms
        self._memo: dict[tuple[str, int], dict[tuple[str, str], int | None]] = {}

    def room_port_distances(self, name: str, level: int) -> dict[tuple[str, str], int | None]:
        """Distances between edge ports of ``name`` at recursion ``level``.

        level == 0 means the room is treated as its plain grid.
        level > 0 means each cell of the recursive grid expands to a subroom at
        level-1.
        """

        key = (name, level)
        if key in self._memo:
            return self._memo[key]

        room = self.rooms[name]
        rec = room.recursive
        size = len(rec)

        # subDists[(r,c)] = port distance table for the subroom in that cell.
        sub_dists: dict[tuple[int, int], dict[tuple[str, str], int | None]] = {}
        for r in range(size):
            for c in range(size):
                sub_name = rec[r][c]
                if level == 0:
                    d = _mundane_distances(self.rooms[sub_name].plain)
                else:
                    d = self.room_port_distances(sub_name, level - 1)
                sub_dists[(r, c)] = d

        # Build adjacency: nodes are (r, c, direction) meaning that port of cell.
        adj: dict[tuple[int, int, str], list[tuple[tuple[int, int, str], int]]] = {}

        def add_edge(u: tuple[int, int, str], v: tuple[int, int, str], w: int) -> None:
            adj.setdefault(u, []).append((v, w))
            adj.setdefault(v, []).append((u, w))

        # Intra-cell edges: connect ports of the same subroom using sub_dists.
        for r in range(size):
            for c in range(size):
                d = sub_dists[(r, c)]
                # A port exists if it can connect to itself (opening exists) in
                # the sense used by reference: (dir,dir) is 0 when opening exists.
                ports = [d for d in DIRECTIONS if sub_dists[(r, c)].get((d, d)) is not None]
                # More directly: check opening existence via distance table.
                present = [p for p in DIRECTIONS if d.get((p, p)) is not None]
                for i in range(len(present)):
                    for j in range(i + 1, len(present)):
                        a, b = present[i], present[j]
                        w = d.get((a, b))
                        if w is not None:
                            add_edge((r, c, a), (r, c, b), w)

        # Inter-cell edges: adjacent cells connect E<->W and S<->N with cost 1.
        for r in range(size):
            for c in range(size - 1):
                add_edge((r, c, "E"), (r, c + 1, "W"), 1)
        for r in range(size - 1):
            for c in range(size):
                add_edge((r, c, "S"), (r + 1, c, "N"), 1)

        # Boundary nodes: the openings on the outer edge of THIS room.
        # The reference uses the middle opening position (size+1)//2 in 1-based.
        mid = (size - 1) // 2  # 0-based middle
        candidates = [
            ("N", (0, mid, "N")),
            ("S", (size - 1, mid, "S")),
            ("W", (mid, 0, "W")),
            ("E", (mid, size - 1, "E")),
        ]
        bnodes: list[tuple[str, tuple[int, int, str]]] = []
        for side, node in candidates:
            r, c, _d = node
            d = sub_dists[(r, c)]
            if d.get((side, side)) is not None:
                bnodes.append((side, node))

        # Compute shortest paths between boundary nodes within this graph.
        result: dict[tuple[str, str], int | None] = {}
        for a in DIRECTIONS:
            for b in DIRECTIONS:
                result[(a, b)] = 0 if a == b else None

        for source_side, source_node in bnodes:
            dist_map = _dijkstra(source_node, adj)
            for target_side, target_node in bnodes:
                val = dist_map.get(target_node)
                if val is not None:
                    existing = result[(source_side, target_side)]
                    if existing is None or val < existing:
                        result[(source_side, target_side)] = val

        self._memo[key] = result
        return result

    def shortest_path_west_to_east(self, name: str, expansions: int) -> int:
        d = self.room_port_distances(name, expansions)
        ans = d.get(("W", "E"))
        if ans is None:
            raise ValueError("No path found")
        return ans


def _dijkstra(
    source: tuple[int, int, str],
    adj: dict[tuple[int, int, str], list[tuple[tuple[int, int, str], int]]],
) -> dict[tuple[int, int, str], int]:
    dist: dict[tuple[int, int, str], int] = {source: 0}
    heap: list[tuple[int, tuple[int, int, str]]] = [(0, source)]
    while heap:
        cost, node = heappop(heap)
        if cost != dist.get(node):
            continue
        for nxt, w in adj.get(node, []):
            nd = cost + w
            if nd < dist.get(nxt, INF):
                dist[nxt] = nd
                heappush(heap, (nd, nxt))
    return dist


def part1(text: str, expansions: int = 8) -> int:
    rooms = parse_rooms(text)
    return Workshop(rooms).shortest_path_west_to_east("T", expansions)
