"Day 9: Peaceful Parlor"

Object subclass: Day09 [
    | grid rows columns |

    <category: 'AdventOfCode2026'>
    <comment: 'Deduce damaged trace shapes on a mainboard and compute its print time.'>

    Day09 class >> fromString: inputString [
        <category: 'Instance Creation'>
        ^self new setGridFromString: inputString
    ]

    Day09 class >> directions [
        <category: 'Constants'>
        ^#(#('up' -1 0) #('down' 1 0) #('left' 0 -1) #('right' 0 1))
    ]

    Day09 class >> opposites [
        <category: 'Constants'>
        | table |
        table := Dictionary new.
        table at: 'up' put: 'down'.
        table at: 'down' put: 'up'.
        table at: 'left' put: 'right'.
        table at: 'right' put: 'left'.
        ^table
    ]

    Day09 class >> connections [
        <category: 'Constants'>
        | table |
        table := Dictionary new.
        table at: $| put: #('up' 'down').
        table at: $- put: #('left' 'right').
        table at: $F put: #('down' 'right').
        table at: $7 put: #('down' 'left').
        table at: $L put: #('up' 'right').
        table at: $J put: #('up' 'left').
        ^table
    ]

    Day09 class >> shapes [
        <category: 'Constants'>
        | table |
        table := Dictionary new.
        self connections keysAndValuesDo: [:tile :dirs |
            table at: (Set withAll: dirs) put: tile].
        ^table
    ]

    Day09 class >> printTimes [
        <category: 'Constants'>
        | table |
        table := Dictionary new.
        table at: $| put: 2.
        table at: $- put: 3.
        table at: $F put: 5.
        table at: $7 put: 7.
        table at: $L put: 11.
        table at: $J put: 13.
        ^table
    ]

    Day09 class >> shapeCharacters [
        <category: 'Constants'>
        ^#($| $- $F $7 $L $J)
    ]

    Day09 class >> directionMasks [
        <category: 'Constants'>
        | masks bit |
        masks := Dictionary new.
        1 to: self shapeCharacters size do: [:index |
            | shape |
            shape := self shapeCharacters at: index.
            bit := 2 raisedTo: (index - 1).
            (self connections at: shape) do: [:direction |
                masks at: direction
                    put: ((masks at: direction ifAbsent: [0]) bitOr: bit)]].
        ^masks
    ]

    setGridFromString: inputString [
        <category: 'Initializing'>
        grid := OrderedCollection new.
        inputString lines do: [:line |
            line isEmpty ifFalse: [grid add: line asArray]].
        rows := grid size.
        columns := rows > 0 ifTrue: [(grid at: 1) size] ifFalse: [0]
    ]

    tileAtRow: row column: column [
        <category: 'Accessing'>
        ^(grid at: row) at: column
    ]

    neighborStateAtRow: row column: column direction: direction [
        <category: 'Deduction'>
        | neighborRow neighborColumn tile required |
        neighborRow := row + (direction at: 2).
        neighborColumn := column + (direction at: 3).
        (neighborRow between: 1 and: rows) ifFalse: [^nil].
        (neighborColumn between: 1 and: columns) ifFalse: [^nil].
        tile := self tileAtRow: neighborRow column: neighborColumn.
        tile = $# ifTrue: [^nil].
        tile = $. ifTrue: [^#unknown].
        required := self class opposites at: (direction at: 1).
        ^(self class connections at: tile) includes: required
    ]

    shapeForDirections: directionCollection [
        <category: 'Deduction'>
        ^self class shapes at: (Set withAll: directionCollection) ifAbsent: [nil]
    ]

    deduceAtRow: row column: column [
        <category: 'Deduction'>
        | required possible shape |
        required := OrderedCollection new.
        possible := OrderedCollection new.
        self class directions do: [:direction |
            | state |
            state := self neighborStateAtRow: row column: column direction: direction.
            state = #unknown ifTrue: [possible add: (direction at: 1)].
            state = true ifTrue: [
                required add: (direction at: 1).
                possible add: (direction at: 1)]].
        shape := required size = 2
            ifTrue: [self shapeForDirections: required]
            ifFalse: [nil].
        shape isNil ifTrue: [
            shape := possible size = 2
                ifTrue: [self shapeForDirections: possible]
                ifFalse: [nil]].
        shape ifNotNil: [
            (grid at: row) at: column put: shape.
            ^true].
        ^false
    ]

    deduce [
        <category: 'Solving'>
        | changed |
        [
            changed := false.
            1 to: rows do: [:row |
                1 to: columns do: [:column |
                    (self tileAtRow: row column: column) = $. ifTrue: [
                        (self deduceAtRow: row column: column)
                            ifTrue: [changed := true]]]].
            changed
        ] whileTrue
    ]

    positionFactorAtRow: row column: column [
        <category: 'Solving'>
        ^1 + (row - 1) + (1000 * (column - 1))
    ]

    totalPrintTime [
        <category: 'Solving'>
        | total |
        total := 0.
        1 to: rows do: [:row |
            1 to: columns do: [:column |
                | time |
                time := self class printTimes at: (self tileAtRow: row column: column)
                    ifAbsent: [0].
                total := total + (time * (self positionFactorAtRow: row column: column))]].
        ^total
    ]

    boardString [
        <category: 'Accessing'>
        ^String streamContents: [:stream |
            1 to: rows do: [:row |
                row > 1 ifTrue: [stream nextPut: Character nl].
                (grid at: row) do: [:tile | stream nextPut: tile]]]
    ]

    rowCount [
        <category: 'Accessing'>
        ^rows
    ]

    columnCount [
        <category: 'Accessing'>
        ^columns
    ]

    fullRepairPrintTime [
        <category: 'Solving'>
        ^(Day09LoopRepair forBoard: self) solvePrintTime
    ]
]

Object subclass: Day09LoopRepair [
    | board cellCount cellRows cellCols neighbors domains unionParent popCounts
      undecidedCount shapeCharacters directionMasks opposites |

    <category: 'AdventOfCode2026'>
    <comment: 'Complete damaged traces so that all traces form one closed loop.'>

    Day09LoopRepair class >> forBoard: aDay09 [
        <category: 'Instance Creation'>
        ^self new setBoard: aDay09
    ]

    setBoard: aDay09 [
        <category: 'Initializing'>
        board := aDay09.
        shapeCharacters := Day09 shapeCharacters.
        directionMasks := Day09 directionMasks.
        opposites := Day09 opposites.
        self initializeCells
    ]

    initializeCells [
        <category: 'Initializing'>
        | rowCount columnCount cellMap cellIndexCollection columnIndexCollection |
        board deduce.
        rowCount := board rowCount.
        columnCount := board columnCount.
        cellMap := Array new: rowCount.
        1 to: rowCount do: [:row |
            cellMap at: row put: (Array new: columnCount withAll: 0)].
        cellIndexCollection := OrderedCollection new.
        columnIndexCollection := OrderedCollection new.
        1 to: rowCount do: [:row |
            1 to: columnCount do: [:column |
                (board tileAtRow: row column: column) = $# ifFalse: [
                    cellIndexCollection add: row.
                    columnIndexCollection add: column.
                    (cellMap at: row) at: column put: cellIndexCollection size]]].
        cellCount := cellIndexCollection size.
        cellRows := cellIndexCollection asArray.
        cellCols := columnIndexCollection asArray.
        neighbors := Array new: cellCount.
        1 to: cellCount do: [:index |
            | map row column |
            map := Dictionary new.
            row := cellRows at: index.
            column := cellCols at: index.
            Day09 directions do: [:direction |
                | neighborRow neighborColumn neighborIndex |
                neighborRow := row + (direction at: 2).
                neighborColumn := column + (direction at: 3).
                ((neighborRow between: 1 and: rowCount)
                    and: [(neighborColumn between: 1 and: columnCount)])
                    ifTrue: [
                        neighborIndex := (cellMap at: neighborRow) at: neighborColumn.
                        neighborIndex > 0
                            ifTrue: [map at: (direction at: 1) put: neighborIndex]]].
            neighbors at: index put: map].
        self initializeDomains
    ]

    initializeDomains [
        <category: 'Initializing'>
        popCounts := Array new: 64.
        0 to: 63 do: [:mask |
            | count |
            count := 0.
            1 to: shapeCharacters size do: [:bit |
                (mask bitAt: bit) = 1 ifTrue: [count := count + 1]].
            popCounts at: mask + 1 put: count].
        domains := Array new: cellCount.
        1 to: cellCount do: [:index |
            | mask tile shape |
            mask := 0.
            1 to: shapeCharacters size do: [:bit |
                | shapeCharacter |
                shapeCharacter := shapeCharacters at: bit.
                ((Day09 connections at: shapeCharacter)
                    allSatisfy: [:direction | (neighbors at: index) includesKey: direction])
                    ifTrue: [mask := mask bitOr: (2 raisedTo: (bit - 1))]].
            tile := board tileAtRow: (cellRows at: index) column: (cellCols at: index).
            shape := tile = $.
                ifTrue: [mask]
                ifFalse: [2 raisedTo: ((shapeCharacters indexOf: tile) - 1)].
            domains at: index put: shape].
        undecidedCount := 0.
        1 to: cellCount do: [:index |
            (self isDecided: (domains at: index)) ifFalse: [
                undecidedCount := undecidedCount + 1]].
        unionParent := Array new: cellCount.
        1 to: cellCount do: [:index | unionParent at: index put: index]
    ]

    isDecided: mask [
        <category: 'Testing'>
        ^(mask bitAnd: (mask - 1)) = 0
    ]

    decrementUndecidedFrom: oldMask to: newMask [
        <category: 'Mutating'>
        ((self isDecided: oldMask) not and: [self isDecided: newMask])
            ifTrue: [undecidedCount := undecidedCount - 1]
    ]

    propagateFrom: seedCollection [
        <category: 'Solving'>
        | queue queued touched touchedSet |
        queue := OrderedCollection new.
        queued := Array new: cellCount.
        touched := OrderedCollection new.
        touchedSet := Set new.
        1 to: cellCount do: [:index | queued at: index put: false].
        seedCollection do: [:index |
            (touchedSet includes: index) ifFalse: [
                touchedSet add: index.
                touched add: index].
            (queued at: index) ifFalse: [
                queued at: index put: true.
                queue add: index]].
        [queue isEmpty] whileFalse: [
            | cell mask |
            cell := queue removeFirst.
            queued at: cell put: false.
            mask := domains at: cell.
            mask = 0 ifTrue: [^nil].
            (neighbors at: cell) keysAndValuesDo: [:direction :other |
                | reverse dirMask oppositeMask otherMask newMask newOther |
                reverse := opposites at: direction.
                dirMask := directionMasks at: direction.
                oppositeMask := directionMasks at: reverse.
                otherMask := domains at: other.
                newMask := mask.
                ((otherMask bitAnd: oppositeMask) = 0)
                    ifTrue: [newMask := newMask bitAnd: dirMask bitInvert].
                ((otherMask bitAnd: oppositeMask) = otherMask)
                    ifTrue: [newMask := newMask bitAnd: dirMask].
                newMask = 0 ifTrue: [^nil].
                newOther := otherMask.
                ((mask bitAnd: dirMask) = 0)
                    ifTrue: [newOther := newOther bitAnd: oppositeMask bitInvert].
                ((mask bitAnd: dirMask) = mask)
                    ifTrue: [newOther := newOther bitAnd: oppositeMask].
                newOther = 0 ifTrue: [^nil].
                newMask ~= mask ifTrue: [
                    self decrementUndecidedFrom: mask to: newMask.
                    domains at: cell put: newMask.
                    mask := newMask.
                    (touchedSet includes: cell) ifFalse: [
                        touchedSet add: cell.
                        touched add: cell].
                    (queued at: cell) ifFalse: [
                        queued at: cell put: true.
                        queue add: cell]].
                newOther ~= otherMask ifTrue: [
                    self decrementUndecidedFrom: otherMask to: newOther.
                    domains at: other put: newOther.
                    (touchedSet includes: other) ifFalse: [
                        touchedSet add: other.
                        touched add: other].
                    (queued at: other) ifFalse: [
                        queued at: other put: true.
                        queue add: other]]]].
        ^touched
    ]

    findRoot: index [
        <category: 'Solving'>
        | root current next |
        root := index.
        [(unionParent at: root) ~= root] whileTrue: [root := unionParent at: root].
        current := index.
        [current ~= root] whileTrue: [
            next := unionParent at: current.
            unionParent at: current put: root.
            current := next].
        ^root
    ]

    connect: first to: second [
        <category: 'Solving'>
        | rootFirst rootSecond |
        rootFirst := self findRoot: first.
        rootSecond := self findRoot: second.
        rootFirst = rootSecond ifTrue: [^false].
        rootFirst < rootSecond
            ifTrue: [unionParent at: rootFirst put: rootSecond]
            ifFalse: [unionParent at: rootSecond put: rootFirst].
        ^true
    ]

    bitIndexOf: mask [
        <category: 'Solving'>
        1 to: shapeCharacters size do: [:bit |
            (mask bitAt: bit) = 1 ifTrue: [^bit]].
        ^0
    ]

    addEdgesForCell: index [
        <category: 'Solving'>
        | mask shape |
        mask := domains at: index.
        (self isDecided: mask) ifFalse: [^true].
        shape := shapeCharacters at: (self bitIndexOf: mask).
        ^(Day09 connections at: shape) allSatisfy: [:direction |
            | other |
            other := (neighbors at: index) at: direction.
            other < index
                ifTrue: [self connect: index to: other]
                ifFalse: [true]]
    ]

    chooseVariable [
        <category: 'Solving'>
        | index best bestSize |
        index := 1.
        best := 0.
        bestSize := 7.
        [index <= cellCount] whileTrue: [
            | mask size |
            mask := domains at: index.
            (self isDecided: mask) ifFalse: [
                size := popCounts at: mask + 1.
                size < bestSize ifTrue: [
                    best := index.
                    bestSize := size.
                    bestSize = 2 ifTrue: [^best]]].
            index := index + 1].
        ^best
    ]

    isSingleLoop [
        <category: 'Testing'>
        | current previous count shape nextDirection next |
        current := 1.
        previous := 0.
        count := 0.
        [true] whileTrue: [
            count := count + 1.
            count > cellCount ifTrue: [^false].
            shape := shapeCharacters at: (self bitIndexOf: (domains at: current)).
            nextDirection := ((Day09 connections at: shape)
                detect: [:direction | ((neighbors at: current) at: direction) ~= previous]
                ifNone: [^false]).
            next := (neighbors at: current) at: nextDirection.
            next = 1 ifTrue: [^count = cellCount].
            previous := current.
            current := next]
    ]

    searchLoop [
        <category: 'Solving'>
        | chosen |
        chosen := self chooseVariable.
        chosen = 0 ifTrue: [^self isSingleLoop].
        1 to: shapeCharacters size do: [:bit |
            | mask |
            mask := domains at: chosen.
            (mask bitAt: bit) = 1 ifTrue: [
                | savedDomains savedParent savedUndecided touched ok |
                savedDomains := domains copy.
                savedParent := unionParent copy.
                savedUndecided := undecidedCount.
                domains at: chosen put: (2 raisedTo: (bit - 1)).
                undecidedCount := undecidedCount - 1.
                touched := self propagateFrom: (Array with: chosen).
                touched ifNotNil: [
                    ok := undecidedCount = 0
                        or: [touched allSatisfy: [:index | self addEdgesForCell: index]].
                    ok ifTrue: [(self searchLoop) ifTrue: [^true]]].
                domains := savedDomains.
                unionParent := savedParent.
                undecidedCount := savedUndecided]].
        ^false
    ]

    totalPrintTime [
        <category: 'Solving'>
        | total |
        total := 0.
        1 to: cellCount do: [:index |
            | shape |
            shape := shapeCharacters at: (self bitIndexOf: (domains at: index)).
            total := total + ((Day09 printTimes at: shape)
                * (1 + ((cellRows at: index) - 1)
                   + (1000 * ((cellCols at: index) - 1))))].
        ^total
    ]

    solvePrintTime [
        <category: 'Solving'>
        | touched |
        touched := self propagateFrom: (1 to: cellCount) asArray.
        touched ifNil: [self error: 'No valid single-loop repair'].
        undecidedCount = 0
            ifTrue: [
                (self isSingleLoop) ifFalse: [self error: 'No valid single-loop repair'].
                ^self totalPrintTime].
        (touched allSatisfy: [:index | self addEdgesForCell: index])
            ifFalse: [self error: 'Premature loop in mainboard'].
        (self searchLoop) ifFalse: [self error: 'No valid single-loop repair'].
        ^self totalPrintTime
    ]
]
