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

    gridCoordinates [
        <category: 'Solving'>
        | origin originDistances side adjacent firstAxis secondAxis firstDistances secondDistances coordinates |
        origin := self corners anyOne.
        originDistances := self distancesFrom: origin.
        side := (originDistances values inject: 0 into: [:max :each | max max: each]) // 2.
        adjacent := self corners asOrderedCollection select: [:corner |
            (corner = origin)
                ifTrue: [false]
                ifFalse: [(originDistances at: corner) = side]].
        firstAxis := adjacent first.
        secondAxis := adjacent second.
        firstDistances := self distancesFrom: firstAxis.
        secondDistances := self distancesFrom: secondAxis.
        coordinates := Dictionary new.
        neighbors keys do: [:node |
            | x y |
            x := ((originDistances at: node) - (firstDistances at: node) + side) // 2.
            y := ((originDistances at: node) - (secondDistances at: node) + side) // 2.
            coordinates at: node put: (x @ y)].
        ^coordinates
    ]

    orientationMatrices [
        <category: 'Solving'>
        | directions matrices |
        directions := #((1 0) (-1 0) (0 1) (0 -1)).
        matrices := OrderedCollection new.
        directions do: [:rowX |
            directions do: [:rowY |
                (((rowX at: 1) * (rowY at: 1)) + ((rowX at: 2) * (rowY at: 2))) = 0
                    ifTrue: [matrices add: (Array with: rowX with: rowY)]]].
        ^matrices
    ]

    transform: aPoint by: matrix [
        <category: 'Solving'>
        | rowX rowY x y |
        rowX := matrix at: 1.
        rowY := matrix at: 2.
        x := aPoint x.
        y := aPoint y.
        ^(((rowX at: 1) * x) + ((rowX at: 2) * y))
            @ (((rowY at: 1) * x) + ((rowY at: 2) * y))
    ]

    offsetForAnchors: anchorMap matrix: matrix coordinates: coordinates [
        <category: 'Solving'>
        | origin |
        origin := anchorMap keys asOrderedCollection first.
        ^(anchorMap at: origin) - (self transform: (coordinates at: origin) by: matrix)
    ]

    anchors: anchorMap fitMatrix: matrix coordinates: coordinates [
        <category: 'Solving'>
        | offset |
        offset := self offsetForAnchors: anchorMap matrix: matrix coordinates: coordinates.
        ^anchorMap keys allSatisfy: [:id |
            ((self transform: (coordinates at: id) by: matrix) + offset) = (anchorMap at: id)]
    ]

    coordinatesOfLight: targetLight usingAnchors: anchorMap [
        <category: 'Solving'>
        | coordinates matrix offset |
        coordinates := self gridCoordinates.
        matrix := self orientationMatrices detect: [:candidate |
            self anchors: anchorMap fitMatrix: candidate coordinates: coordinates]
            ifNone: [nil].
        matrix isNil ifTrue: [^nil].
        offset := self offsetForAnchors: anchorMap matrix: matrix coordinates: coordinates.
        ^(self transform: (coordinates at: targetLight) by: matrix) + offset
    ]

    coordinatesOf2026 [
        <category: 'Solving'>
        ^self
            coordinatesOfLight: 2026
            usingAnchors: (Dictionary
                with: 1 -> (47 @ 30)
                with: 2 -> (29 @ 59)
                with: 3 -> (56 @ 35))
    ]
]
