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
        ^ids asBag
    ]

    idsSortedByFrequency [
        <category: 'Solving'>
        ^(self frequencies sortedByCount) collect: [:each | each value]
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
