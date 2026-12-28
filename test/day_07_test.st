"Day 7: Lava Flows - Tests"

TestCase subclass: Day07Test [
    <category: 'AdventOfCode2026-Tests'>

    exampleData [
        <category: 'Support'>
        ^'A is at 10606,13707
B is +17,-161 from A
C is -91,+60 from D
E is at 10379,13888
G is +0,-0 from H
SHOVEL is between F and C
F is at 9960,13817
D is between E and B'
    ]

    exerciseData [
        <category: 'Support'>
        ^AocInput contentsOfFile: 'data/day_07.data'
    ]

    testExampleIntermediateLocations [
        <category: 'Testing'>
        | day |
        day := Day07 fromString: self exampleData.
        self
            assert: (day coordinatesOf: 'B') = (10623 @ 13546)
            description: 'B should be at 10623,13546'.
        self
            assert: (day coordinatesOf: 'D') = (10501 @ 13717)
            description: 'D should be at 10501,13717'.
        self
            assert: (day coordinatesOf: 'C') = (10410 @ 13777)
            description: 'C should be at 10410,13777'
    ]

    testExampleShovel [
        <category: 'Testing'>
        self
            assert: (Day07 fromString: self exampleData) shovelCoordinates = (10185 @ 13797)
            description: 'Example SHOVEL should be at 10185,13797'
    ]

    testExercisePartOne [
        <category: 'Testing'>
        self
            assert: (Day07 fromString: self exerciseData) shovelCoordinates = (14770 @ 18422)
            description: 'Exercise SHOVEL should be at 14770,18422'
    ]

    testExercisePartTwo [
        <category: 'Testing'>
        self
            assert: (Day07 fromString: self exerciseData) xCoordinates = (10783 @ 16349)
            description: 'Exercise X should be at 10783,16349'
    ]
]
