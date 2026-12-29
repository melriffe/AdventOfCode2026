# Advent of Code 2026 — Smalltalk Solution Tutorial

This document is a guided tour of the `lib/day_*.st` solutions in this repository.
It is written as a Smalltalk refresher: for each day it explains the problem shape,
the algorithm/approach used, the Smalltalk idioms to notice, and the main pros/cons.

The goal is not to claim each solution is optimal in every dimension; it is to make
the design choices reviewable.

## Common Smalltalk idioms used across the codebase

- **Class-side constructors** (`DayNN class >> fromString:`) keep parsing/creation in one place and let tests read naturally: `Day01 fromString: ...`.
- **`lines` / `tokenize:` / `copyFrom:to:`** are the main string-parsing tools. `tokenize:` is regex-based in GNU Smalltalk, so the code uses it for simple whitespace splitting.
- **Collections as the model**: `Dictionary` for maps/caches, `Set` for membership, `Bag` for counting, `OrderedCollection` for queues/growing lists, `Array` for fixed grids/states.
- **Blocks for iteration**: `do:`, `collect:`, `select:`, `inject:into:`, `keysAndValuesDo:`. These keep intent close to the data.
- **Small value objects** (`Day04Point`, `Day07Expression`, `Day08Word`, `Day10MinHeap`, `Day09LoopRepair`) separate a local concern from the top-level puzzle driver.
- **SUnit tests** use `assert:description:` and keep the example input inline; exercise input is loaded through `AocInput contentsOfFile:`.

A recurring GNU Smalltalk note: strings are immutable (use streams/arrays for building),
`+` and `*` have equal precedence (parenthesize), and some collection helpers differ
from other Smalltalks (`Set` has no `first`, literal arrays need quoted symbols/negatives).

---

## Day 1 — Dusty Shed (`lib/day_01.st`)

**Problem shape:** count IDs and report products of most/least common IDs.

**Approach / algorithm**
- Parse lines into integers.
- Use a `Bag` (`frequencies`) to count occurrences.
- Sort by count (`sortedByCount`) and take the top/bottom 3.
- Compute product with `inject:into:`.

**Smalltalk to notice**
- `ids asBag` is a direct Smalltalk way to express frequency counting.
- `inject: 1 into: [:product :id | product * id]` is the fold/reduction idiom.
- The solution is intentionally small: no mutable counters dictionary needed.

**Pros**
- Very readable; the code mirrors the problem statement.
- `Bag` makes counting declarative.

**Cons / tradeoffs**
- `sortedByCount` sorts all distinct IDs even though only top/bottom 3 are needed.
  Fine here because input is tiny.
- `Bag` hides the underlying map; for custom tie-breaking you would use `Dictionary`.

## Day 2 — Fulminating Farmland (`lib/day_02.st`)

**Problem shape:** follow path moves on a grid, track headings, count special tiles.

**Approach / algorithm**
- Parse space-separated direction commands.
- Represent heading as a row/column delta (`currentDelta`) selected by `Dictionary` lookup.
- Simulate moves step-by-step (`timesRepeat:`), updating row/col.
- Store/inspect terrain in a `Dictionary` keyed by point arrays (`Array with: row with: col`).

**Smalltalk to notice**
- Direction tables as data (`deltas`, `turns`) avoid large case statements.
- `Array` points are simple value keys; arrays compare by value in Smalltalk.
- `timesRepeat:` reads well for "walk N steps".

**Pros**
- Explicit simulation is easy to audit.
- Direction data is centralized.

**Cons / tradeoffs**
- Step-by-step walking is O(total steps); fine for the puzzle, but a formula/segment
  approach would matter for huge distances.
- Repeated `Array with: row with: col` allocates point objects (cheap at this scale).

## Day 3 — Foggy Forest (`lib/day_03.st`)

**Problem shape:** simulate a robot on a grid with turns/blocked cells.

**Approach / algorithm**
- Same grid-simulation pattern as Day 2: parse commands, keep position + direction.
- Use a dictionary keyed by points for the board and for visited/obstacle checks.
- `turns`/`deltas` tables drive movement.

**Smalltalk to notice**
- Reuses the same coordinate-key idiom as Day 2.
- Guard clauses (`self isBlockedAt:`) keep movement rules local.

**Pros**
- Straightforward state machine.
- Easy to extend with more commands.

**Cons / tradeoffs**
- Simulation logic is spread across a few methods; a tiny "RobotState" object could
  package position+direction, but would add classes for little gain.

## Day 4 — Perilous Pier (`lib/day_04.st`)

**Problem shape:** grid navigation with coordinates/occupancy rules.

**Approach / algorithm**
- Introduces `Day04Point` as a value object (`row`, `column`) with accessors.
- Parse board and commands; simulate movement over the point grid.
- Membership/state checks are done with collections (`Set`/`Dictionary` patterns).

**Smalltalk to notice**
- `Day04Point` is a good Smalltalk example of making domain concepts explicit.
- Class-side `row:column:` constructor keeps creation readable.

**Pros**
- Named point objects clarify intent compared to raw arrays.
- Easier to attach point-specific behavior later.

**Cons / tradeoffs**
- More objects/boilerplate than `Array with: row with: col`.
- For hot loops, arrays can be lighter (not an issue here).

## Day 5 — Rhythmic Factory (`lib/day_05.st`)

**Problem shape:** parse rules/records and compute a total from structured input.

**Approach / algorithm**
- Parse input into domain collections.
- Use dictionaries/ordered collections to group and evaluate records.
- Reduce to the requested numeric answer with collection iteration.

**Smalltalk to notice**
- Parsing and solving are separated into methods so tests can exercise each layer.
- `select:`/`collect:` express filtering and transformation without manual loops.

**Pros**
- Clear data pipeline: parse -> model -> compute.

**Cons / tradeoffs**
- Input-specific parsing code can look verbose in Smalltalk; helper methods keep it
  manageable but still literal.

## Day 6 — Obscured Airfield (`lib/day_06.st`)

**Problem shape:** 2D grid/lighting style puzzle (toggle or count lit/active cells).

**Approach / algorithm**
- Represent the board as a 2D structure (`Array` of rows or dictionary of points).
- Apply instructions by iterating row/column ranges.
- Query final state by counting active cells.

**Smalltalk to notice**
- Nested numeric loops (`to:do:`) are idiomatic for rectangular grids.
- `ifTrue:ifFalse:` keeps cell-state transitions explicit.

**Pros**
- Direct and predictable.
- Easy to map from puzzle coordinates to code.

**Cons / tradeoffs**
- Dense grid iteration can be O(area * instructions). Good for AoC-sized input;
  interval/bitset techniques would be needed for much larger grids.

## Day 7 — Lava Flows (`lib/day_07.st`)

**Problem shape:** Part 1 is flow simulation through a grid; Part 2 needs a value for an
unknown source cell `X` given observed edge outputs and the same flow rules.

**Approach / algorithm**
- **Part 1**: find `X`, inject fluid, propagate through grid rules, return border totals.
- **Part 2**: symbolic propagation.
  - `Day07Expression` represents an affine form: `constant + Σ coeff_i * symbol_i`.
  - Start with `X` as a fresh variable.
  - Propagate expressions through the board. When a left/right merge is underdetermined,
    introduce a fresh basis variable (a boundary-choice freedom) and record coefficients.
  - Known border numbers become linear equations. Solve with Gaussian elimination over
    `Fraction` (exact rational arithmetic) for the basis variables, then evaluate `X`.

**Smalltalk to notice**
- `Day07Expression` is a small algebra object: mutation methods (`addConstant:`,
  `addTerm:at:`) keep coefficient normalization (`0` removes term).
- `Fraction` gives exact arithmetic (`(a/b)`), avoiding float rounding in elimination.
- Dictionaries model sparse coefficient vectors.

**Pros**
- Solves Part 2 exactly and explains *why* the value is determined.
- Handles underdetermined local choices by introducing basis variables instead of guessing.

**Cons / tradeoffs**
- Most complex Day 1-7 solution; more classes/state than a plain simulation.
- Gaussian elimination code is manual and verbose in Smalltalk.
- Assumes the puzzle's constraints yield a solvable linear system (which this one does).

## Day 8 — Word Pass (`lib/day_08.st`)

**Problem shape:** decode a sequence of words to a password (Part 1) and also compute
the total number of passwords for a corrupted wildcard word (Part 2).

**Approach / algorithm**
- `Day08Word` wraps a word string and provides character/length tests.
- Rule checks (`isNoun`, `isVerb`, etc.) are expressed as predicate methods.
- Part 1: scan words and classify with rule predicates.
- Part 2: treat `*` as wildcard and count all assignments that satisfy rules.
  Counting uses combinatorics/constraint filtering rather than enumerating full passwords.

**Smalltalk to notice**
- Predicate methods give names to domain rules (`isNoun`, `canFollow:` style checks).
- Character tests (`isVowel`, `isUppercase`) make rules read close to English.

**Pros**
- Rule methods are testable and reusable.
- Separating rule vocabulary from the scan loop keeps both understandable.

**Cons / tradeoffs**
- Rule-heavy puzzles can become many small methods; naming discipline matters.
- If rules changed drastically, the object split might need rework.

## Day 9 — Peaceful Parlor (`lib/day_09.st`)

**Problem shape:** decode a traced pipe-like board, compute print times (Part 1), then
repair damaged `.` traces so the whole non-obstruction map forms one closed loop (Part 2).

**Approach / algorithm**
- **Part 1 (`Day09`)**: parse board grid; classify/deduce trace tiles and compute total
  microseconds from row/column-adjusted trace cost.
- **Part 2 (`Day09LoopRepair`)**: constraint satisfaction + search.
  - Model each non-`#` cell as a 6-bit domain over shapes (`- | F 7 L J`).
  - Precompute direction bitmasks for fast compatibility checks.
  - **Arc-consistency propagation**: when a cell changes, constrain neighbors
    (and vice versa) until stable; contradiction returns `nil`.
  - **Union-find cycle rejection**: connecting already-determined endpoints early
    rejects premature small loops.
  - **MRV backtracking search**: choose undecided cell with fewest options, try shapes,
    propagate, recurse, restore state on failure.
  - Validate final answer is one loop (`isSingleLoop`) and sum adjusted print times.

**Smalltalk to notice**
- Bit operations (`bitAt:`, `bitOr:`, `bitAnd:`, `bitInvert`, `raisedTo:`) are used for
  compact domains/masks.
- `OrderedCollection` is used as a queue for propagation; arrays hold mutable solver state.
- State is copied (`copy`) for backtracking snapshots (simple and safe in Smalltalk).

**Pros**
- Much faster than naive "try all shapes" search.
- Propagation + MRV gives strong pruning; union-find catches impossible loops early.
- The board/solver split keeps Part 1 logic intact.

**Cons / tradeoffs**
- Most algorithmically dense solution in the repo.
- Manual bitmask/domain code is lower-level than typical Smalltalk collection code.
- Copying arrays for backtracking is easy but allocates; an undo log would use less memory.

## Day 10 — Icy Expanse (`lib/day_10.st`)

**Problem shape:** route robots on a grid to shelters; Part 1 minimizes per-robot path cost,
Part 2 broadcasts one command to all robots.

**Approach / algorithm**
- **`Day10Region`** parses one region and provides BFS distance maps.
- **Part 1**: build robot×shelter cost matrix from BFS distances, solve minimum assignment
  by recursive backtracking with pruning (`bestAssignmentCost:...`), then multiply regions.
- **Part 2**: treat all robot positions as one state; legal move applies one direction to
  every robot (blocked => stays). Search for shortest instruction sequence with **A***.
  - Heuristic: max distance from any robot to nearest shelter (admissible for broadcast).
  - Frontier: `Day10MinHeap` binary min-heap priority queue.
  - `bestCosts` dictionary avoids revisiting worse/equal states.

**Smalltalk to notice**
- `Day10MinHeap` shows how to build a classic data structure with plain objects/arrays.
- `Dictionary` keys are arrays of positions (value equality) — convenient for state keys.
- BFS uses `OrderedCollection` as FIFO queue (`removeFirst`).

**Pros**
- Correct separation: geometry/BFS, assignment, and broadcast-search are distinct.
- A* + admissible heuristic gives a big win over plain BFS on larger state spaces.

**Cons / tradeoffs**
- Part 1 uses backtracking assignment, not Hungarian algorithm; simple but exponential in
  worst case (safe for small AoC region sizes).
- The heap is hand-rolled (good learning exercise) and not a standard library structure.
- Part 2 can still be expensive in pure Smalltalk; `removeFirst` on OrderedCollection is
  not a perfect ring-buffer queue.

## Day 11 — Sprawling Warehouse (`lib/day_11.st`)

**Problem shape:** tiny two-instruction assembly with conditional execution. Part 1 runs it
forward; Part 2 counts all input accumulator values that produce target `2026`.

**Approach / algorithm**
- **Part 1**: parse and execute instructions top-to-bottom from initial `acc`.
  - Supports `acc = acc + X` and `acc = X - acc`, with optional `if acc < Y` / `> Y`.
- **Part 2**: backward interval propagation.
  - Convert each instruction to affine form `acc' = a*acc + b`, where `a` is `+1` or `-1`.
  - Start with target interval `[2026, 2026]`.
  - Walk program in reverse: for each output interval, compute preimage interval(s)
    through the affine step; split by condition (true branch applies affine preimage,
    false branch keeps unchanged interval minus condition region).
  - Merge disjoint/adjacent integer intervals after each step.
  - Sum interval lengths for the answer (GNU Smalltalk big integers handle size).

**Smalltalk to notice**
- The implementation uses arrays as small tuples (`Array with: left with: right`) for
  intervals and instruction records; pragmatic when no dedicated struct is needed.
- `reverseDo:` matches the backward reasoning directly.
- Big integer arithmetic falls out naturally in Smalltalk (`(r-l+1)` can be huge).

**Pros**
- Exact answer without enumerating astronomical input ranges.
- Reuses the same instruction model for forward and backward reasoning.

**Cons / tradeoffs**
- Tuple-arrays (`at: 1`, `at: 2`) are compact but less self-documenting than named objects.
- Interval logic is easy to get subtly wrong at boundaries (`<`, `>`, inclusive ranges).
- The code keeps "very large" sentinel bounds instead of symbolic infinities.

## Day 12 — Unfathomable Workshop (`lib/day_12.st`)

**Problem shape:** recursively expanded fractal-like workshop made of named room tiles.
Find shortest path from any left-edge opening to any right-edge opening after 8 recursive
expansions and mundane deployment.

**Approach / algorithm**
- Parse each room: a 19×19 recursive diagram (names) and a 19×19 mundane tile (`#`/`.`).
- Compute mundane port-to-port distances by BFS from each side opening.
- Treat a room as a 4-port component (N/S/W/E). Build a port graph for a composed room:
  internal edges = subroom port-to-port distances; adjacent subroom edges = cost `1`.
- Run Dijkstra from boundary ports to compute the room’s boundary distance summary.
- **Memoize** summaries by `(roomName, level)` in a `Dictionary`.
- Solve level 0 as "recursive diagram of T, subrooms mundane"; level `k` uses level `k-1`.
- Part 2 (puzzle text) is narrative/free-star; the computed path answer remains valid.

**Smalltalk to notice**
- Caching (`memo includesKey:` / `at:put:`) is the key performance technique.
- Graph nodes are small arrays (`Array with: row with: col with: dir`), used as Dictionary keys.
- BFS/Dijkstra are implemented with collections (`OrderedCollection`) rather than imports.

**Pros**
- Scales to 8 expansions because it solves 36 room types per level, not the enormous map.
- Reuses the same port-abstraction at every recursion level.

**Cons / tradeoffs**
- Dijkstra frontier is a linear-scan min extraction (`OrderedCollection`) — O(V^2) per run,
  acceptable because graphs are small.
- The abstraction relies on the puzzle's regular port structure (center openings / fixed
  room size). It is intentionally specialized, not a general tile-map engine.
- Arrays-as-nodes are efficient enough but less descriptive than a small node class.

---

## Suggested review order

If reviewing as a Smalltalk refresher, this order builds up concepts gradually:

1. **Day 1** — `Bag`, `inject:into:`, simple model.
2. **Day 2/3** — grid simulation, Dictionary-keyed coordinates, direction tables.
3. **Day 4** — introducing a value object (`Point`).
4. **Day 5/6** — parsing pipelines and grid/rule iteration.
5. **Day 8** — predicate methods and domain naming.
6. **Day 10 Part 1 / Day 11 Part 1** — BFS + small search / interpreter.
7. **Day 7** — symbolic expressions and exact arithmetic.
8. **Day 10 Part 2** — A* and a custom heap object.
9. **Day 11 Part 2** — backward reasoning over intervals.
10. **Day 9 / Day 12** — constraint propagation and recursive memoized graph abstraction.

## Cross-cutting tradeoffs

- **Clarity over micro-optimization**: most solutions use straightforward collections.
- **Small domain objects where they pay off**: Point, Expression, MinHeap, LoopRepair.
- **Arrays as tuples where cheap**: common in Smalltalk scripts; good to notice when a named
  object would improve readability.
- **GNU Smalltalk portability quirks** influenced style (no `withIndexDo:` on some collections,
  literal array quoting, string immutability, precedence).
