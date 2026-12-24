"Day 3: Foggy Forest - Tests"

TestCase subclass: Day03Test [
    <category: 'AdventOfCode2026-Tests'>

    assertSquares: expected forMap: aMap [
        <category: 'Support'>
        self
            assert: (Day03 fromString: aMap) countSquares = expected
            description: 'Map should contain ', expected printString, ' grid-aligned squares'
    ]

    assertAllSquares: expected forMap: aMap [
        <category: 'Support'>
        self
            assert: (Day03 fromString: aMap) countAllSquares = expected
            description: 'Map should contain ', expected printString, ' squares at any rotation'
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

    testExamplePartTwoAligned [
        <category: 'Testing'>
        self assertAllSquares: 1 forMap: '#...#
.....
.....
.....
#...#'
    ]

    testExamplePartTwoTilted [
        <category: 'Testing'>
        self assertAllSquares: 1 forMap: '.#...
....#
.....
#....
...#.'
    ]

    testExamplePartTwoDiamond [
        <category: 'Testing'>
        self assertAllSquares: 1 forMap: '..#..
.....
#...#
.....
..#..'
    ]

    testExamplePartTwoLargeTilted [
        <category: 'Testing'>
        self assertAllSquares: 1 forMap: '....#..
.......
#......
.......
......#
.......
..#....'
    ]

    testExamplePartTwoSixGrid [
        <category: 'Testing'>
        self assertAllSquares: 6 forMap: '#..#..#
.......
.......
#..#..#
.......
.......
#..#..#'
    ]

    testExamplePartTwoSixRotated [
        <category: 'Testing'>
        self assertAllSquares: 6 forMap: '..#....
....#..
.#....#
...#...
#....#.
..#....
....#..'
    ]

    testExamplePartTwoFiveMixed [
        <category: 'Testing'>
        self assertAllSquares: 5 forMap: '#.###
.##.#
##.##
.#.#.
.##.#'
    ]

    testExamplePartTwoFull [
        <category: 'Testing'>
        self assertAllSquares: 196 forMap: '#######
#######
#######
#######
#######
#######
#######'
    ]

    testEmptyMapAllRotations [
        <category: 'Testing'>
        self assertAllSquares: 0 forMap: ''
    ]

    testExercisePartTwo [
        <category: 'Testing'>
        | day |
        day := Day03 fromString: (AocInput contentsOfFile: 'data/day_03.data').
        self
            assert: day countAllSquares = 821
            description: 'Exercise part 2 should be 821'
    ]
]
