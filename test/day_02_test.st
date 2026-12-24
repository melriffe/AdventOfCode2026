"Day 2: Fulminating Farmland - Tests"

TestCase subclass: Day02Test [
    <category: 'AdventOfCode2026-Tests'>

    assertDistance: expected forProgram: aProgram [
        <category: 'Support'>
        self
            assert: (Day02 fromString: aProgram) totalDistance = expected
            description: 'Program ', aProgram, ' should travel ', expected printString
    ]

    assertMaximumDistance: expected forProgram: aProgram [
        <category: 'Support'>
        self
            assert: (Day02 fromString: aProgram) maximumDistance = expected
            description: 'Rearranged program ', aProgram, ' should travel ', expected printString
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

    testExamplePartTwoRybryb [
        <category: 'Testing'>
        self assertMaximumDistance: 32 forProgram: 'rybryb'
    ]

    testExamplePartTwoVrvbvg [
        <category: 'Testing'>
        self assertMaximumDistance: 33 forProgram: 'vrvbvg'
    ]

    testExamplePartTwoGroovyyoyo [
        <category: 'Testing'>
        self assertMaximumDistance: 55 forProgram: 'groovyyoyo'
    ]

    testExamplePartTwoRoygbv [
        <category: 'Testing'>
        self assertMaximumDistance: 103 forProgram: 'roygbvroygbvroygbv'
    ]

    testEmptyProgramMaximum [
        <category: 'Testing'>
        self assertMaximumDistance: 0 forProgram: ''
    ]

    testExercisePartTwo [
        <category: 'Testing'>
        | day |
        day := Day02 fromString: (AocInput contentsOfFile: 'data/day_02.data').
        self
            assert: day maximumDistance = 6247
            description: 'Exercise part 2 should be 6247'
    ]
]
