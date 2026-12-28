"Day 5: Rhythmic Factory - Tests"

TestCase subclass: Day05Test [
    <category: 'AdventOfCode2026-Tests'>

    exampleData [
        <category: 'Support'>
        ^'[9] [*9] [/2] [1->9] [oct] [bksp]'
    ]

    exerciseData [
        <category: 'Support'>
        ^AocInput contentsOfFile: 'data/day_05.data'
    ]

    testExampleReachableValues [
        <category: 'Testing'>
        | microwave reachable expected |
        microwave := Day05 fromString: self exampleData.
        reachable := microwave reachableValues.
        expected := #(0 1 2 4 5 8 9 11 13 36 40 49 81 89 99 119 121 143 729 819 891 999).
        self
            assert: reachable size = expected size
            description: 'Example should reach 22 distinct values'.
        expected do: [:number |
            self
                assert: (reachable includes: number)
                description: 'Example should reach ', number printString].
        self
            assert: microwave sumOfReachableValues = 4268
            description: 'Example sum should be 4268'
    ]

    testExercisePartOne [
        <category: 'Testing'>
        self
            assert: (Day05 fromString: self exerciseData) sumOfReachableValues = 23055
            description: 'Exercise part 1 should be 23055'
    ]

    testAppendButton [
        <category: 'Testing'>
        self
            assert: ((Day05 fromString: '[3]') reachableValues includes: 33)
            description: 'Pressing [3] twice from 0 should give 33'
    ]

    testMultiplyButton [
        <category: 'Testing'>
        | reachable |
        reachable := (Day05 fromString: '[123] [*11]') reachableValues.
        self
            assert: (reachable includes: 1353)
            description: 'Pressing [*11] after [123] should give 1353'
    ]

    testDivideButton [
        <category: 'Testing'>
        | reachable |
        reachable := (Day05 fromString: '[118] [/7]') reachableValues.
        self
            assert: (reachable includes: 16)
            description: '118 / 7 rounded down should be 16'.
        self
            assert: (reachable includes: 2)
            description: 'Pressing [/7] again should give 2'
    ]

    testReplaceButton [
        <category: 'Testing'>
        | reachable |
        reachable := (Day05 fromString: '[101] [1->8]') reachableValues.
        self
            assert: (reachable includes: 808)
            description: '[1->8] on 101 should give 808'
    ]

    testReplaceZeroButton [
        <category: 'Testing'>
        | reachable |
        reachable := (Day05 fromString: '[0->8]') reachableValues.
        self
            assert: (reachable includes: 8)
            description: '[0->8] on 0 should give 8'
    ]

    testOctalButton [
        <category: 'Testing'>
        | reachable |
        reachable := (Day05 fromString: '[123] [oct]') reachableValues.
        self
            assert: (reachable includes: 173)
            description: '[oct] on 123 should give 173'.
        self
            assert: (reachable includes: 255)
            description: 'Pressing [oct] again should give 255'
    ]

    testBackspaceButton [
        <category: 'Testing'>
        | reachable |
        reachable := (Day05 fromString: '[26] [bksp]') reachableValues.
        self
            assert: (reachable includes: 2)
            description: '[bksp] on 26 should give 2'.
        self
            assert: (reachable includes: 0)
            description: 'Pressing [bksp] again should give 0'
    ]
]
