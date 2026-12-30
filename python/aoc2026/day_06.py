"""Day 6: Obscured Airfield.

Learning-oriented, idiomatic Python solution.

Puzzle
------
Lights on an airfield form a square grid connected by cables (a graph). Each
line of the input lists a light followed by its neighbors (e.g. ``7-8`` or
``6-9,8``). The graph is an undirected grid.

- Part 1: find the "center" light — the light that minimizes the maximum graph
  distance to any of the four corner lights. (Corners are nodes with degree 2.)
- Part 2: map graph nodes to (x, y) coordinates using the grid structure, then
  determine which real-world coordinates correspond to light 2026 given three
  anchor lights with known coordinates.

Key Python ideas demonstrated
-----------------------------
- An adjacency list as ``dict[int, set[int]]`` is the natural Python graph
  representation.
- ``collections.deque`` provides an efficient FIFO queue for BFS (breadth-first
  search), which computes shortest-path distances in an unweighted graph.
- Tuples like ``(x, y)`` represent coordinates; simple arithmetic recovers grid
  positions from BFS distances to two axis corners.
- Trying all 8 axis orientations (the dihedral group of the square) is a small,
  explicit way to resolve rotation/reflection ambiguity.
"""

from __future__ import annotations

from collections import deque


Graph = dict[int, set[int]]
Point = tuple[int, int]


def parse_graph(text: str) -> Graph:
    """Parse the adjacency list into an undirected graph."""

    graph: Graph = {}
    for raw_line in text.splitlines():
        # Tokens are the integers separated by '-', ',', or whitespace.
        tokens: list[str] = []
        current: list[str] = []
        for ch in raw_line:
            if ch.isdigit() or (ch == "-" and not current):
                # keep '-' only as a sign; here IDs are positive, but be safe
                current.append(ch)
            elif ch.isdigit():
                current.append(ch)
            else:
                if current:
                    tokens.append("".join(current))
                    current = []
        if current:
            tokens.append("".join(current))
        # A simpler/robust split: replace separators with spaces.
        cleaned = raw_line.replace("-", " ").replace(",", " ")
        parts = [p for p in cleaned.split() if p]
        if not parts:
            continue
        node = int(parts[0])
        graph.setdefault(node, set())
        for p in parts[1:]:
            neighbor = int(p)
            graph.setdefault(node, set()).add(neighbor)
            graph.setdefault(neighbor, set()).add(node)
    return graph


def corners(graph: Graph) -> list[int]:
    """Corner lights have exactly two neighbors."""

    return [node for node, nbrs in graph.items() if len(nbrs) == 2]


def distances_from(graph: Graph, start: int) -> dict[int, int]:
    """BFS distances from ``start`` to every reachable node."""

    dist: dict[int, int] = {start: 0}
    queue: deque[int] = deque([start])
    while queue:
        node = queue.popleft()
        for nbr in graph[node]:
            if nbr not in dist:
                dist[nbr] = dist[node] + 1
                queue.append(nbr)
    return dist


def center_light(graph: Graph) -> int:
    """The node minimizing the maximum distance to any corner (Part 1)."""

    corner_dists = [distances_from(graph, c) for c in corners(graph)]
    best_node = None
    best_score = None
    for node in graph:
        # "How far is the farthest corner from this node?"
        score = max(d[node] for d in corner_dists)
        if best_score is None or score < best_score:
            best_score = score
            best_node = node
    assert best_node is not None
    return best_node


def grid_coordinates(graph: Graph) -> dict[int, Point]:
    """Assign each node a local (x, y) grid coordinate.

    Pick one corner as origin (0,0). Its two adjacent corners define the two grid
    axes. For an axis-aligned square grid, the Manhattan/BFS distance gives:
        x = (d(origin, n) - d(axisXCorner, n) + side) / 2
        y = (d(origin, n) - d(axisYCorner, n) + side) / 2
    where ``side`` is the grid side length (distance between adjacent corners).
    """

    corner_list = corners(graph)
    origin = corner_list[0]
    origin_dist = distances_from(graph, origin)
    # side length is half the max distance from a corner (opposite corner)
    side = max(origin_dist.values()) // 2
    # the two corners adjacent to origin are at distance == side from origin
    adjacent = [c for c in corner_list if c != origin and origin_dist[c] == side]
    axis_x_corner, axis_y_corner = adjacent[0], adjacent[1]
    dist_x = distances_from(graph, axis_x_corner)
    dist_y = distances_from(graph, axis_y_corner)

    coords: dict[int, Point] = {}
    for node in graph:
        x = (origin_dist[node] - dist_x[node] + side) // 2
        y = (origin_dist[node] - dist_y[node] + side) // 2
        coords[node] = (x, y)
    return coords


def _orientations() -> list[tuple[tuple[int, int], tuple[int, int]]]:
    """The 8 integer rotation/reflection matrices of the square grid.

    Each matrix is ((a,b),(c,d)) mapping (x,y) -> (a*x + b*y, c*x + d*y) with
    rows orthonormal in { -1,0,1 }.
    """

    mats = []
    for a, b in [(1, 0), (-1, 0), (0, 1), (0, -1)]:
        for c, d in [(1, 0), (-1, 0), (0, 1), (0, -1)]:
            # rows must be orthogonal (dot product 0) -> valid rotation/reflection
            if a * c + b * d == 0:
                mats.append(((a, b), (c, d)))
    return mats


def _apply(mat: tuple[tuple[int, int], tuple[int, int]], p: Point) -> Point:
    (a, b), (c, d) = mat
    return (a * p[0] + b * p[1], c * p[0] + d * p[1])


def coordinates_of_light(graph: Graph, target: int, anchors: dict[int, Point]) -> Point:
    """Find real coordinates of ``target`` given anchor light coordinates.

    We compute local grid coordinates, then search the 8 orientations for one
    that maps every anchor's local coord to its known real coord. Applying that
    same transform to the target gives its real coordinate.
    """

    local = grid_coordinates(graph)
    # Use one anchor to derive the translation for a candidate orientation.
    anchor_items = list(anchors.items())
    origin_id, origin_real = anchor_items[0]
    for mat in _orientations():
        mapped_origin = _apply(mat, local[origin_id])
        # translation = real - mapped
        tx = origin_real[0] - mapped_origin[0]
        ty = origin_real[1] - mapped_origin[1]

        def transform(node: int, mat=mat, tx=tx, ty=ty) -> Point:
            mx, my = _apply(mat, local[node])
            return (mx + tx, my + ty)

        if all(transform(nid) == real for nid, real in anchor_items):
            return transform(target)
    raise ValueError("No orientation matches the given anchors")


def part1(text: str) -> int:
    return center_light(parse_graph(text))


def part2(text: str) -> Point:
    """Return (x, y) of light 2026 using the puzzle's three anchors."""

    graph = parse_graph(text)
    anchors = {1: (47, 30), 2: (29, 59), 3: (56, 35)}
    return coordinates_of_light(graph, 2026, anchors)
