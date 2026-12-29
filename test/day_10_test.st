"Tests for Day 10: Icy Expanse"

TestCase subclass: Day10Test [
    <category: 'AdventOfCode2026-Tests'>

    exampleData [
        <category: 'Fixtures'>
        ^'###################
#@#...#@....#@....#
#.#.#.#.###.#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#....S#...#S#...#S#
###################

#########################
#@..#.#@....#@..#.#@....#
#.###.#.#####.#.#.#####.#
#.....#.#...#.#.#.#.#...#
#####.#.#.###.###.#.#.###
#....S#....S#....S#....S#
#########################

#########################
#@..#...#@....#.#@......#
#.#.#.#.#.#####.#.#.#####
#.#...#.#.#.....#.#.....#
#.#######.#.###.#.#####.#
#...#...#.#...#.#.#...#.#
#.#.#.###.###.#.#.###.#.#
#.#....S#.....#S#...#..S#
#########################'
    ]

    testExamplePartOne [
        <category: 'Testing'>
        self
            assert: (Day10 fromString: self exampleData) partOneProduct = 48384
            description: 'Example product should be 48384'
    ]

    testExamplePartTwo [
        <category: 'Testing'>
        self
            assert: (Day10 fromString: self exampleData) partTwoProduct = 11424
            description: 'Example broadcast product should be 11424'
    ]

    testExercisePartOne [
        <category: 'Testing'>
        self
            assert: (Day10 fromString: (AocInput contentsOfFile: 'data/day_10.data')) partOneProduct = 47145369600
            description: 'Exercise product should be 47145369600'
    ]
]
