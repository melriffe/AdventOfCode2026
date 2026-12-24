"Day 1: Dusty Shed - Tests"

TestCase subclass: Day01Test [
    <category: 'AdventOfCode2026-Tests'>

    exampleData [
        <category: 'Support'>
        ^'57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76'
    ]

    exerciseData [
        <category: 'Support'>
        ^AocInput contentsOfFile: 'data/day_01.data'
    ]

    testExamplePartOne [
        <category: 'Testing'>
        | day |
        day := Day01 fromString: self exampleData.
        self
            assert: day productOfTopThree = 186276
            description: 'Example part 1 should be 186276'
    ]

    testExercisePartOne [
        <category: 'Testing'>
        | day |
        day := Day01 fromString: self exerciseData.
        self
            assert: day productOfTopThree = 239018234
            description: 'Exercise part 1 should be 239018234'
    ]
]
