"Tests for Day 12: Unfathomable Workshop"

TestCase subclass: Day12Test [
    <category: 'AdventOfCode2026-Tests'>

    exampleData [
        <category: 'Fixtures'>
        ^'Room "T":

92tt9
2929t
TTt2T
ttt29
99t9t

##.##
##..#
..#..
#...#
##.##


Room "t":

t9tt9
9t2tt
t9t9t
tt22t
9tt29

##.##
##..#
..#..
#..##
##.##


Room "9":

92229
ttt9t
t2ttt
t9t29
9tt9t

##.##
###.#
..#..
#.###
##.##


Room "2":

92299
222t2
222t2
9t222
29229

##.##
#..##
..#..
##..#
##.##'
    ]

    testExampleNoExpansion [
        <category: 'Testing'>
        self
            assert: ((Day12 fromString: self exampleData) shortestPathFromWestToEastWithExpansions: 0) = 40
            description: 'Example with no recursive expansions should take 40 steps'
    ]

    testExampleEightExpansions [
        <category: 'Testing'>
        self
            assert: ((Day12 fromString: self exampleData) shortestPathFromWestToEastWithExpansions: 8) = 19472200
            description: 'Example with eight recursive expansions should take 19472200 steps'
    ]

    testExercisePartOne [
        <category: 'Testing'>
        | day |
        day := Day12 fromString: (AocInput contentsOfFile: 'data/day_12.data').
        self
            assert: (day shortestPathFromWestToEastWithExpansions: 8) = 969026638395306
            description: 'Exercise with eight recursive expansions should take 969026638395306 steps'
    ]
]
