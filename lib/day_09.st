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
]
