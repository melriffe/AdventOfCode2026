"Day 6: Obscured Airfield - Tests"

TestCase subclass: Day06Test [
    <category: 'AdventOfCode2026-Tests'>

    exampleData [
        <category: 'Support'>
        ^'7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3'
    ]

    exerciseData [
        <category: 'Support'>
        ^AocInput contentsOfFile: 'data/day_06.data'
    ]

    testExampleCorners [
        <category: 'Testing'>
        self
            assert: ((Day06 fromString: self exampleData) corners asSet = #(2 4 7 3) asSet)
            description: 'Example grid corners should be 2, 3, 4, and 7'
    ]

    testExampleDistances [
        <category: 'Testing'>
        | airfield |
        airfield := Day06 fromString: self exampleData.
        self
            assert: ((airfield distancesFrom: 2) at: 8) = 3
            description: 'Distance from 2 to 8 should be 3'.
        self
            assert: ((airfield distancesFrom: 2) at: 7) = 2
            description: 'Distance from corner 2 to adjacent corner 7 should be 2'.
        self
            assert: ((airfield distancesFrom: 2) at: 3) = 4
            description: 'Distance from opposite corners 2 and 3 should be 4'
    ]

    testExampleCenter [
        <category: 'Testing'>
        self
            assert: (Day06 fromString: self exampleData) centerLight = 6
            description: 'Example center light should be 6'
    ]

    testExamplePartTwo [
        <category: 'Testing'>
        | airfield anchors |
        airfield := Day06 fromString: self exampleData.
        anchors := Dictionary
            with: 1 -> (11 @ 20)
            with: 2 -> (10 @ 22)
            with: 3 -> (12 @ 20).
        self
            assert: (airfield coordinatesOfLight: 7 usingAnchors: anchors) = (12 @ 22)
            description: 'Example light 7 should be at 12,22'
    ]

    testExercisePartOne [
        <category: 'Testing'>
        self
            assert: (Day06 fromString: self exerciseData) centerLight = 1625
            description: 'Exercise part 1 should be 1625'
    ]

    testExercisePartTwo [
        <category: 'Testing'>
        self
            assert: (Day06 fromString: self exerciseData) coordinatesOf2026 = (27 @ 54)
            description: 'Exercise light 2026 should be at 27,54'
    ]
]
