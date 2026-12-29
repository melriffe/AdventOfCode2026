# Advent Of Code 2026

Puzzles and solutions for [Advent Of Code 2026](https://adventofcode.com/2026),
written in [GNU Smalltalk](https://www.gnu.org/software/smalltalk/) as a way to
relearn and refresh Smalltalk.

## Structure

* `lib/` — puzzle implementations, one `.st` file per day (`day_01.st`, ...)
* `test/` — [SUnit](https://www.gnu.org/software/smalltalk/manual/html_node/SUnit.html) tests, one file per day (`day_01_test.st`, ...)
* `data/` — puzzle-specific exercise input files (`day_01.data`, ...), intentionally gitignored
* `bin/` — SUnit bootstrap and test runner

Each puzzle has an **Example** (from the URL supplied for that day) and an
**Exercise** (run against the personal data file placed in `data/`). Example
inputs live inline in the SUnit tests; exercise inputs stay local in `data/`.

## Setup

GNU Smalltalk (`gst`) is the only requirement. To verify all solutions:

```
make test
```

Test files are loaded in sorted order after the implementation files, so a
test can refer to any class defined in `lib/`.

## Days

* [Day 1: Dusty Shed](https://adventofcode.com/2026/day/1) ⭐️⭐️
* [Day 2: Fulminating Farmland](https://adventofcode.com/2026/day/2) ⭐️⭐️
* [Day 3: Foggy Forest](https://adventofcode.com/2026/day/3) ⭐️⭐️
* [Day 4: Perilous Pier](https://adventofcode.com/2026/day/4) ⭐️⭐️
* [Day 5: Rhythmic Factory](https://adventofcode.com/2026/day/5) ⭐️⭐️
* [Day 6: Obscured Airfield](https://adventofcode.com/2026/day/6) ⭐️⭐️
* [Day 7: Lava Flows](https://adventofcode.com/2026/day/7) ⭐️⭐️
* [Day 8: Word Pass](https://adventofcode.com/2026/day/8) ⭐️⭐️
* [Day 9: Peaceful Parlor](https://adventofcode.com/2026/day/9) ⭐️⭐️
* [Day 10: Icy Expanse](https://adventofcode.com/2026/day/10) ⭐️⭐️
* [Day 11: Sprawling Warehouse](https://adventofcode.com/2026/day/11) ⭐️⭐️
* [Day 12: Unfathomable Workshop](https://adventofcode.com/2026/day/12) ⭐️⭐️
* Day 11:
* Day 12:
* Day 13:
* Day 14:
* Day 15:
* Day 16:
* Day 17:
* Day 18:
* Day 19:
* Day 20:
* Day 21:
* Day 22:
* Day 23:
* Day 24:
* Day 25:

## Changelog

Generated with [git-cliff](https://git-cliff.org/) from conventional commits:

```
git-cliff -o CHANGELOG.md
```
