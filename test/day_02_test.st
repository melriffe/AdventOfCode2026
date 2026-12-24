"Day 2: Fulminating Farmland - Tests"

TestCase subclass: Day02Test [
    <category: 'AdventOfCode2026-Tests'>

    assertDistance: expected forProgram: aProgram [
        <category: 'Support'>
        self
            assert: (Day02 fromString: aProgram) totalDistance = expected
            description: 'Program ', aProgram, ' should travel ', expected printString
    ]

    testExampleObbvb [
        <category: 'Testing'>
        self assertDistance: 16 forProgram: 'obbvb'
    ]

    testExampleRoygbv [
        <category: 'Testing'>
        self assertDistance: 11 forProgram: 'roygbv'
    ]

    testExampleVbgyor [
        <category: 'Testing'>
        self assertDistance: 30 forProgram: 'vbgyor'
    ]

    testExampleVvvvvv [
        <category: 'Testing'>
        self assertDistance: 35 forProgram: 'vvvvvv'
    ]

    testEmptyProgram [
        <category: 'Testing'>
        self assertDistance: 0 forProgram: ''
    ]

    testUnknownColor [
        <category: 'Testing'>
        self
            should: [(Day02 fromString: 'x') totalDistance]
            raise: Error
    ]

    testExercisePartOne [
        <category: 'Testing'>
        | day |
        day := Day02 fromString: (AocInput contentsOfFile: 'data/day_02.data').
        self
            assert: day totalDistance = 3756
            description: 'Exercise part 1 should be 3756'
    ]
]
