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

    mostCommonIds: aCount [
        <category: 'Solving'>
        | counts |
        counts := self frequencies.
        ^(counts keys sorted: [:a :b |
            (counts at: a) = (counts at: b)
                ifTrue: [a <= b]
                ifFalse: [(counts at: a) > (counts at: b)]]) first: aCount
    ]

    productOfTopThree [
        <category: 'Solving'>
        ^(self mostCommonIds: 3) inject: 1 into: [:product :id | product * id]
    ]
]
