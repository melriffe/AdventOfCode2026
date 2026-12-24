"Day 3: Foggy Forest - Tests"

TestCase subclass: Day03Test [
    <category: 'AdventOfCode2026-Tests'>

    assertSquares: expected forMap: aMap [
        <category: 'Support'>
        self
            assert: (Day03 fromString: aMap) countSquares = expected
            description: 'Map should contain ', expected printString, ' squares'
    ]

    testExampleSingleSquareCorners [
        <category: 'Testing'>
        self assertSquares: 1 forMap: '#...#
.....
.....
.....
#...#'
    ]

    testExampleSingleSquareOffset [
        <category: 'Testing'>
        self assertSquares: 1 forMap: '.#..#
.....
.....
.#..#
.....'
    ]

    testExampleSingleSquareInterior [
        <category: 'Testing'>
        self assertSquares: 1 forMap: '.....
.....
.##..
.##..
.....'
    ]

    testExampleSingleSquareDense [
        <category: 'Testing'>
        self assertSquares: 1 forMap: '#.###
.##.#
##.##
.#.#.
.##.#'
    ]

    testExampleTwoSquaresFrame [
        <category: 'Testing'>
        self assertSquares: 2 forMap: '#..#
.##.
.##.
#..#'
    ]

    testExampleTwoSquaresStaggered [
        <category: 'Testing'>
        self assertSquares: 2 forMap: '#...#
.....
..#.#
.....
#.#.#'
    ]

    testExampleTwoSquaresWide [
        <category: 'Testing'>
        self assertSquares: 2 forMap: '#...#..
.......
..#...#
.......
#...#..
.......
..#...#'
    ]

    testExampleTwoSquaresCluster [
        <category: 'Testing'>
        self assertSquares: 2 forMap: '.##..
.##.#
.....
#.##.
..##.'
    ]

    testExampleFiveSquares [
        <category: 'Testing'>
        self assertSquares: 5 forMap: '#.#.#
.....
#.#.#
.....
#.#.#'
    ]

    testExampleThirtySquares [
        <category: 'Testing'>
        self assertSquares: 30 forMap: '#####
#####
#####
#####
#####'
    ]

    testEmptyMap [
        <category: 'Testing'>
        self assertSquares: 0 forMap: ''
    ]

    testExercisePartOne [
        <category: 'Testing'>
        | day |
        day := Day03 fromString: (AocInput contentsOfFile: 'data/day_03.data').
        self
            assert: day countSquares = 270
            description: 'Exercise part 1 should be 270'
    ]
]
