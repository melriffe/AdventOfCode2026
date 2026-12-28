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

    testExercisePartOne [
        <category: 'Testing'>
        self
            assert: (Day08 fromString: self exerciseData) password = 'nhkbmvwmdwkbmdnh'
            description: 'Exercise password should be nhkbmvwmdwkbmdnh'
    ]
]
