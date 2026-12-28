"Day 6: Obscured Airfield"

Object subclass: Day06 [
    | neighbors |

    <category: 'AdventOfCode2026'>
    <comment: 'Find the light at the center of the square airfield lighting grid.'>

    Day06 class >> fromString: inputString [
        <category: 'Instance Creation'>
        ^self new setNeighborsFromString: inputString
    ]

    setNeighborsFromString: inputString [
        <category: 'Initializing'>
        neighbors := Dictionary new.
        inputString lines do: [:line |
            | ids |
            ids := (line tokenize: '[- ,]+') reject: [:token | token isEmpty].
            ids isEmpty ifFalse: [
                | from |
                from := ids first asInteger.
                ids allButFirst do: [:each | self connect: from to: each asInteger]]]
    ]

    connect: aNode to: anotherNode [
        <category: 'Initializing'>
        (neighbors at: aNode ifAbsentPut: [Set new]) add: anotherNode.
        (neighbors at: anotherNode ifAbsentPut: [Set new]) add: aNode
    ]

    corners [
        <category: 'Solving'>
        ^neighbors keys select: [:node | (neighbors at: node) size = 2]
    ]

    distancesFrom: startNode [
        <category: 'Solving'>
        | distances frontier |
        distances := Dictionary with: startNode -> 0.
        frontier := Set with: startNode.
        [frontier isEmpty] whileFalse: [
            | next |
            next := Set new.
            frontier do: [:node |
                (neighbors at: node) do: [:adjacent |
                    (distances includesKey: adjacent) ifFalse: [
                        distances at: adjacent put: (distances at: node) + 1.
                        next add: adjacent]]].
            frontier := next].
        ^distances
    ]

    maximumDistanceFromCorners: aNode among: cornerDistances [
        <category: 'Solving'>
        ^cornerDistances inject: 0 into: [:maximum :distances |
            maximum max: (distances at: aNode)]
    ]

    centerLight [
        <category: 'Solving'>
        | cornerDistances bestNode bestScore |
        cornerDistances := self corners collect: [:corner | self distancesFrom: corner].
        bestNode := nil.
        bestScore := nil.
        neighbors keys do: [:node |
            | score |
            score := self maximumDistanceFromCorners: node among: cornerDistances.
            (bestScore isNil or: [score < bestScore]) ifTrue: [
                bestScore := score.
                bestNode := node]].
        ^bestNode
    ]
]
