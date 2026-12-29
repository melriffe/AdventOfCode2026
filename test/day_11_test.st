"Tests for Day 11: Sprawling Warehouse"

TestCase subclass: Day11Test [
    <category: 'AdventOfCode2026-Tests'>

    exampleData [
        <category: 'Fixtures'>
        ^'acc = acc + 48 if acc < 460
acc = 1538 - acc
acc = 2109 - acc if acc > 1055
acc = acc + 513
acc = acc + -8 if acc > 1554
acc = 3937 - acc
acc = 4773 - acc if acc > 2385
acc = acc + 1 if acc > 2380
acc = 4765 - acc if acc < 2382
acc = acc + -1 if acc < 2384
acc = 4769 - acc if acc < 2385
acc = acc + -359'
    ]

    testExamplePartOne [
        <category: 'Testing'>
        self
            assert: ((Day11 fromString: self exampleData) runFrom: 2026) = 3545
            description: 'Example should produce location 3545 for item 2026'
    ]

    testExamplePartTwo [
        <category: 'Testing'>
        self
            assert: ((Day11 fromString: self exampleData) countPreimagesOf: 2026) = 40
            description: 'Example should have 40 location IDs producing item 2026'
    ]

    testExercisePartOne [
        <category: 'Testing'>
        | day |
        day := Day11 fromString: (AocInput contentsOfFile: 'data/day_11.data').
        self
            assert: (day runFrom: 2026) = 5227723
            description: 'Exercise should produce location 5227723 for item 2026'
    ]

    testExercisePartTwo [
        <category: 'Testing'>
        | day |
        day := Day11 fromString: (AocInput contentsOfFile: 'data/day_11.data').
        self
            assert: (day countPreimagesOf: 2026) = 165854596323440
            description: 'Exercise should have 165854596323440 location IDs producing item 2026'
    ]
]
