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
]
