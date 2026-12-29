"Day 12: Unfathomable Workshop"

Object subclass: Day12 [
    | rooms |

    <category: 'AdventOfCode2026'>
    <comment: 'Compute shortest path through recursively expanded workshop rooms.'>

    Day12 class >> fromString: inputString [
        <category: 'Instance Creation'>
        ^self new setRoomsFromString: inputString
    ]

    setRoomsFromString: inputString [
        <category: 'Initializing'>
        | lines index roomSize |
        rooms := Dictionary new.
        lines := inputString lines reject: [:line |
            (line reject: [:ch | ch = Character space or: [ch = Character tab or: [ch = Character cr or: [ch = Character lf]]]]) isEmpty].
        roomSize := 0.
        lines do: [:line |
            (((line size >= 7) and: [(line copyFrom: 1 to: 6) = 'Room "']) not and: [roomSize = 0])
                ifTrue: [roomSize := line size]].
        roomSize = 0 ifTrue: [roomSize := 19].
        index := 1.
        [index <= lines size] whileTrue: [
            | line |
            line := lines at: index.
            ((line size >= 7) and: [(line copyFrom: 1 to: 6) = 'Room "'])
                ifTrue: [
                    | name rec plain |
                    name := (line at: 7) asString.
                    index := index + 1.
                    rec := Array new: roomSize.
                    1 to: roomSize do: [:i | rec at: i put: (lines at: index + i - 1)].
                    index := index + roomSize.
                    plain := Array new: roomSize.
                    1 to: roomSize do: [:i | plain at: i put: (lines at: index + i - 1)].
                    index := index + roomSize.
                    rooms at: name put: (Array with: rec with: plain)]
                ifFalse: [index := index + 1]]
    ]

    directions [
        <category: 'Constants'>
        ^#('N' 'S' 'W' 'E')
    ]

    oppositeOf: direction [
        <category: 'Constants'>
        direction = 'N' ifTrue: [^'S'].
        direction = 'S' ifTrue: [^'N'].
        direction = 'W' ifTrue: [^'E'].
        direction = 'E' ifTrue: [^'W'].
        ^direction
    ]

    deltaFor: direction [
        <category: 'Constants'>
        direction = 'N' ifTrue: [^Array with: -1 with: 0].
        direction = 'S' ifTrue: [^Array with: 1 with: 0].
        direction = 'W' ifTrue: [^Array with: 0 with: -1].
        direction = 'E' ifTrue: [^Array with: 0 with: 1].
        ^Array with: 0 with: 0
    ]

    openingFor: plain direction: direction [
        <category: 'Parsing'>
        | size |
        size := plain size.
        direction = 'N' ifTrue: [
            1 to: size do: [:col | ((plain at: 1) at: col) = $. ifTrue: [^Array with: 1 with: col]]].
        direction = 'S' ifTrue: [
            1 to: size do: [:col | ((plain at: size) at: col) = $. ifTrue: [^Array with: size with: col]]].
        direction = 'W' ifTrue: [
            1 to: size do: [:row | ((plain at: row) at: 1) = $. ifTrue: [^Array with: row with: 1]]].
        direction = 'E' ifTrue: [
            1 to: size do: [:row | ((plain at: row) at: size) = $. ifTrue: [^Array with: row with: size]]].
        ^nil
    ]

    mundaneDistancesFor: plain [
        <category: 'Solving'>
        | size result |
        size := plain size.
        result := Dictionary new.
        self directions do: [:fromDir |
            | start dist queue |
            start := self openingFor: plain direction: fromDir.
            dist := Array new: size * size withAll: -1.
            queue := OrderedCollection new.
            start ifNotNil: [
                | startIndex |
                startIndex := (((start at: 1) - 1) * size) + (start at: 2).
                dist at: startIndex put: 0.
                queue add: startIndex.
                [queue isEmpty] whileFalse: [
                    | current row col nextDist |
                    current := queue removeFirst.
                    row := ((current - 1) // size) + 1.
                    col := ((current - 1) \\ size) + 1.
                    nextDist := (dist at: current) + 1.
                    #(#(-1 0) #(1 0) #(0 -1) #(0 1)) do: [:delta |
                        | nr nc nidx |
                        nr := row + (delta at: 1).
                        nc := col + (delta at: 2).
                        ((nr between: 1 and: size) and: [(nc between: 1 and: size)]) ifTrue: [
                            ((plain at: nr) at: nc) = $. ifTrue: [
                                nidx := ((nr - 1) * size) + nc.
                                (dist at: nidx) < 0 ifTrue: [
                                    dist at: nidx put: nextDist.
                                    queue add: nidx]]]]]].
            self directions do: [:toDir |
                | goal val |
                goal := self openingFor: plain direction: toDir.
                val := nil.
                (start notNil and: [goal notNil]) ifTrue: [
                    | gidx |
                    gidx := (((goal at: 1) - 1) * size) + (goal at: 2).
                    (dist at: gidx) >= 0 ifTrue: [val := dist at: gidx]].
                result at: (Array with: fromDir with: toDir) put: val]].
        ^result
    ]

    infiniteDistance [
        <category: 'Constants'>
        ^1000000000000000
    ]

    roomPortDistancesFor: name level: level memo: memo [
        <category: 'Solving'>
        | key rec size subDists adj nodes nodeIndex |
        key := name , ':' , level printString.
        (memo includesKey: key) ifTrue: [^memo at: key].
        rec := (rooms at: name) at: 1.
        size := rec size.
        subDists := Dictionary new.
        1 to: size do: [:r |
            1 to: size do: [:c |
                | subName d |
                subName := ((rec at: r) at: c) asString.
                d := level = 0
                    ifTrue: [self mundaneDistancesFor: ((rooms at: subName) at: 2)]
                    ifFalse: [self roomPortDistancesFor: subName level: level - 1 memo: memo].
                subDists at: (Array with: r with: c) put: d]].
        adj := Dictionary new.
        1 to: size do: [:r |
            1 to: size do: [:c |
                | d ports |
                d := subDists at: (Array with: r with: c).
                ports := self directions select: [:dir | (d at: (Array with: dir with: dir)) notNil].
                1 to: ports size do: [:i |
                    i + 1 to: ports size do: [:j |
                        | a b w |
                        a := ports at: i.
                        b := ports at: j.
                        w := d at: (Array with: a with: b).
                        w ifNotNil: [
                            self addEdgeFrom: (Array with: r with: c with: a)
                                to: (Array with: r with: c with: b)
                                weight: w
                                in: adj]]]]].
        1 to: size do: [:r |
            1 to: size - 1 do: [:c |
                self addEdgeFrom: (Array with: r with: c with: 'E')
                    to: (Array with: r with: c + 1 with: 'W')
                    weight: 1
                    in: adj]].
        1 to: size - 1 do: [:r |
            1 to: size do: [:c |
                self addEdgeFrom: (Array with: r with: c with: 'S')
                    to: (Array with: r + 1 with: c with: 'N')
                    weight: 1
                    in: adj]].
        "collect boundary nodes"
        nodes := OrderedCollection new.
        1 to: size do: [:r |
            1 to: size do: [:c |
                self directions do: [:dir |
                    | node |
                    node := Array with: r with: c with: dir.
                    (adj includesKey: node) ifTrue: [nodes add: node]]]].
        nodeIndex := Dictionary new.
        1 to: nodes size do: [:i | nodeIndex at: (nodes at: i) put: i].
        ^self computeBoundaryDistancesFor: name level: level size: size adj: adj subDists: subDists memo: memo
    ]

    addEdgeFrom: u to: v weight: w in: adj [
        <category: 'Solving'>
        (adj includesKey: u) ifFalse: [adj at: u put: OrderedCollection new].
        (adj includesKey: v) ifFalse: [adj at: v put: OrderedCollection new].
        (adj at: u) add: (Array with: v with: w).
        (adj at: v) add: (Array with: u with: w)
    ]

    computeBoundaryDistancesFor: name level: level size: size adj: adj subDists: subDists memo: memo [
        <category: 'Solving'>
        | result mid candidates bnodes key |
        result := Dictionary new.
        self directions do: [:a |
            self directions do: [:b |
                result at: (Array with: a with: b) put: (a = b ifTrue: [0] ifFalse: [nil])]].
        mid := (size + 1) // 2.
        candidates := Array
            with: (Array with: 'N' with: (Array with: 1 with: mid with: 'N'))
            with: (Array with: 'S' with: (Array with: size with: mid with: 'S'))
            with: (Array with: 'W' with: (Array with: mid with: 1 with: 'W'))
            with: (Array with: 'E' with: (Array with: mid with: size with: 'E')).
        bnodes := OrderedCollection new.
        candidates do: [:pair |
            | side node r c d |
            side := pair at: 1.
            node := pair at: 2.
            r := node at: 1.
            c := node at: 2.
            d := subDists at: (Array with: r with: c).
            (d at: (Array with: side with: side)) notNil
                ifTrue: [bnodes add: (Array with: side with: node)]].
        bnodes do: [:sourcePair |
            | sourceSide sourceNode distMap |
            sourceSide := sourcePair at: 1.
            sourceNode := sourcePair at: 2.
            distMap := self shortestPathsFrom: sourceNode in: adj.
            bnodes do: [:targetPair |
                | targetSide targetNode value |
                targetSide := targetPair at: 1.
                targetNode := targetPair at: 2.
                value := distMap at: targetNode ifAbsent: [nil].
                value ifNotNil: [
                    | existing |
                    existing := result at: (Array with: sourceSide with: targetSide).
                    (existing isNil or: [value < existing])
                        ifTrue: [result at: (Array with: sourceSide with: targetSide) put: value]]]].
        key := name , ':' , level printString.
        memo at: key put: result.
        ^result
    ]

    shortestPathsFrom: source in: adj [
        <category: 'Solving'>
        | dist heap heapDist |
        dist := Dictionary new.
        heap := OrderedCollection with: source.
        heapDist := OrderedCollection with: 0.
        dist at: source put: 0.
        [heap isEmpty] whileFalse: [
            | bestIndex node d |
            bestIndex := 1.
            2 to: heap size do: [:i |
                (heapDist at: i) < (heapDist at: bestIndex) ifTrue: [bestIndex := i]].
            node := heap at: bestIndex.
            d := heapDist at: bestIndex.
            heap removeAtIndex: bestIndex.
            heapDist removeAtIndex: bestIndex.
            d = (dist at: node ifAbsent: [-1]) ifTrue: [
                (adj at: node ifAbsent: [#()]) do: [:edge |
                    | next nd |
                    next := edge at: 1.
                    nd := d + (edge at: 2).
                    nd < (dist at: next ifAbsent: [self infiniteDistance]) ifTrue: [
                        dist at: next put: nd.
                        heap add: next.
                        heapDist add: nd]]]].
        ^dist
    ]

    shortestPathFromWestToEastWithExpansions: expansions [
        <category: 'Solving'>
        | memo d |
        memo := Dictionary new.
        d := self roomPortDistancesFor: 'T' level: expansions memo: memo.
        ^d at: (Array with: 'W' with: 'E')
    ]
]
