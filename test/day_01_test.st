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

    testExamplePartOne [
        <category: 'Testing'>
        | day |
        day := Day01 fromString: self exampleData.
        self
            assert: day productOfTopThree = 186276
            description: 'Example part 1 should be 186276'
    ]
]
