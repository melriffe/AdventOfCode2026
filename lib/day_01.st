"Day 1: Dusty Shed"

Object subclass: Day01 [
    | ids |

    <category: 'AdventOfCode2026'>
    <comment: 'Analyze the container ID inventory.'>

    Day01 class >> fromString: inputString [
        <category: 'Instance Creation'>
        ^self new setIdsFromString: inputString
    ]

    setIdsFromString: inputString [
        <category: 'Initializing'>
        ids := (inputString lines reject: [:each | each isEmpty])
            collect: [:each | each asInteger]
    ]

    frequencies [
        <category: 'Accessing'>
        | counts |
        counts := Dictionary new.
        ids do: [:id | counts at: id put: (counts at: id ifAbsent: [0]) + 1].
        ^counts
    ]

    idsSortedByFrequency [
        <category: 'Solving'>
        | counts |
        counts := self frequencies.
        ^counts keys sorted: [:a :b |
            (counts at: a) = (counts at: b)
                ifTrue: [a <= b]
                ifFalse: [(counts at: a) > (counts at: b)]]
    ]

    mostCommonIds: aCount [
        <category: 'Solving'>
        ^self idsSortedByFrequency first: aCount
    ]

    leastCommonIds: aCount [
        <category: 'Solving'>
        ^self idsSortedByFrequency last: aCount
    ]

    productOf: idCollection [
        <category: 'Solving'>
        ^idCollection inject: 1 into: [:product :id | product * id]
    ]

    productOfTopThree [
        <category: 'Solving'>
        ^self productOf: (self mostCommonIds: 3)
    ]

    productOfBottomThree [
        <category: 'Solving'>
        ^self productOf: (self leastCommonIds: 3)
    ]
]
