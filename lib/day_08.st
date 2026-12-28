"Day 8: Word Pass"

Object subclass: Day08 [
    | seed passwordStart passwordLength |

    <category: 'AdventOfCode2026'>
    <comment: 'Generate the pass password word by repeatedly reversing and appending slices of the seed.'>

    Day08 class >> fromString: inputString [
        <category: 'Instance Creation'>
        ^self new setParametersFromString: inputString
    ]

    setParametersFromString: inputString [
        <category: 'Initializing'>
        inputString lines do: [:line |
            | colon key value |
            colon := line indexOf: $: startingAt: 1.
            colon > 0 ifTrue: [
                key := line copyFrom: 1 to: colon - 1.
                value := (line copyFrom: colon + 1 to: line size)
                    reject: [:char | char isSeparator].
                key = 'Seed' ifTrue: [seed := value].
                key = 'Password start' ifTrue: [passwordStart := value asInteger].
                key = 'Password length' ifTrue: [passwordLength := value asInteger]]]
    ]

    extendUntil: desiredLength [
        <category: 'Solving'>
        | letters step |
        letters := OrderedCollection new.
        seed do: [:char | letters add: char].
        step := 1.
        [letters size >= desiredLength] whileFalse: [
            | finish |
            finish := step * 2 - 1.
            finish to: step by: -1 do: [:index |
                letters add: (letters at: index)].
            step := step + 1].
        ^letters
    ]

    password [
        <category: 'Solving'>
        | letters lastIndex |
        lastIndex := passwordStart + passwordLength - 1.
        letters := self extendUntil: lastIndex.
        ^String streamContents: [:stream |
            passwordStart to: lastIndex do: [:index |
                stream nextPut: (letters at: index)]]
    ]

    lengthAt: step [
        <category: 'Solving'>
        ^seed size + (step * (step + 1) // 2)
    ]

    stepFor: index [
        <category: 'Solving'>
        | estimate |
        estimate := (((1 + (8 * (index - seed size))) sqrt) truncated - 1) // 2.
        [(self lengthAt: estimate) < index] whileTrue: [estimate := estimate + 1].
        [estimate > 0 and: [(self lengthAt: estimate - 1) >= index]]
            whileTrue: [estimate := estimate - 1].
        ^estimate
    ]

    characterAt: index [
        <category: 'Solving'>
        | position step |
        position := index.
        [position > seed size] whileTrue: [
            step := self stepFor: position.
            position := (2 * step) - (position - (self lengthAt: step - 1))].
        ^seed at: position
    ]

    passwordAt: start length: aLength [
        <category: 'Solving'>
        ^String streamContents: [:stream |
            start to: start + aLength - 1 do: [:index |
                stream nextPut: (self characterAt: index)]]
    ]

    secondPassword [
        <category: 'Solving'>
        ^self
            passwordAt: passwordStart + 100000000000000
            length: passwordLength
    ]
]
