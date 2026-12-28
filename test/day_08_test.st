"Day 8: Word Pass - Tests"

TestCase subclass: Day08Test [
    <category: 'AdventOfCode2026-Tests'>

    exampleData [
        <category: 'Support'>
        ^'Seed: abcde
Password start: 60
Password length: 8'
    ]

    exerciseData [
        <category: 'Support'>
        ^AocInput contentsOfFile: 'data/day_08.data'
    ]

    testExampleExtensionSteps [
        <category: 'Testing'>
        | day |
        day := Day08 fromString: self exampleData.
        self
            assert: (day extendUntil: 6) asString = 'abcdea'
            description: 'After step 1 the string should be abcdea'.
        self
            assert: (day extendUntil: 8) asString = 'abcdeacb'
            description: 'After step 2 the string should be abcdeacb'.
        self
            assert: (day extendUntil: 11) asString = 'abcdeacbedc'
            description: 'After step 3 the string should be abcdeacbedc'
    ]

    testExamplePassword [
        <category: 'Testing'>
        self
            assert: (Day08 fromString: self exampleData) password = 'dceacbed'
            description: 'Example password should be dceacbed'
    ]

    testExamplePartTwo [
        <category: 'Testing'>
        self
            assert: (Day08 fromString: self exampleData) secondPassword = 'edebcaac'
            description: 'Example part 2 password should be edebcaac'
    ]

    testExercisePartOne [
        <category: 'Testing'>
        | day |
        day := Day08 fromString: self exerciseData.
        self
            assert: day password = 'nhkbmvwmdwkbmdnh'
            description: 'Exercise password should be nhkbmvwmdwkbmdnh'.
        self
            assert: (day passwordAt: 1240 length: 16) = 'nhkbmvwmdwkbmdnh'
            description: 'Direct character lookup should agree with full extension'
    ]

    testExercisePartTwo [
        <category: 'Testing'>
        self
            assert: (Day08 fromString: self exerciseData) secondPassword = 'bdmvwnhkkwdnhkbm'
            description: 'Exercise part 2 password should be bdmvwnhkkwdnhkbm'
    ]
]
