"Day 10: Icy Expanse"

Object subclass: Day10MinHeap [
    | items |

    <category: 'AdventOfCode2026'>
    <comment: 'A simple binary min-heap for A* search frontier entries.'>

    Day10MinHeap class >> new [
        <category: 'Instance Creation'>
        ^super new initialize
    ]

    initialize [
        <category: 'Initializing'>
        items := OrderedCollection new
    ]

    isEmpty [
        <category: 'Testing'>
        ^items isEmpty
    ]

    size [
        <category: 'Accessing'>
        ^items size
    ]

    insertState: state cost: cost priority: priority [
        <category: 'Adding'>
        items add: (Array with: state with: cost with: priority).
        self siftUp: items size
    ]

    removeMin [
        <category: 'Removing'>
        | min last |
        min := items at: 1.
        last := items removeLast.
        items isEmpty ifFalse: [
            items at: 1 put: last.
            self siftDown: 1].
        ^min
    ]

    siftUp: index [
        <category: 'Private'>
        | child |
        child := index.
        [child > 1] whileTrue: [
            | parent childEntry parentEntry |
            parent := child // 2.
            childEntry := items at: child.
            parentEntry := items at: parent.
            (childEntry at: 3) < (parentEntry at: 3)
                ifTrue: [
                    items at: child put: parentEntry.
                    items at: parent put: childEntry.
                    child := parent]
                ifFalse: [^self]]
    ]

    siftDown: index [
        <category: 'Private'>
        | parent heapSize |
        parent := index.
        heapSize := items size.
        [true] whileTrue: [
            | left right smallest leftPriority smallestPriority |
            left := parent * 2.
            right := left + 1.
            smallest := parent.
            left <= heapSize ifTrue: [
                leftPriority := (items at: left) at: 3.
                smallestPriority := (items at: smallest) at: 3.
                leftPriority < smallestPriority ifTrue: [smallest := left]].
            right <= heapSize ifTrue: [
                | rightPriority smallestPriority2 |
                rightPriority := (items at: right) at: 3.
                smallestPriority2 := (items at: smallest) at: 3.
                rightPriority < smallestPriority2 ifTrue: [smallest := right]].
            smallest = parent ifTrue: [^self].
            self swap: parent with: smallest.
            parent := smallest]
    ]

    swap: firstIndex with: secondIndex [
        <category: 'Private'>
        | temp |
        temp := items at: firstIndex.
        items at: firstIndex put: (items at: secondIndex).
        items at: secondIndex put: temp
    ]
]

Object subclass: Day10Region [
    | rows columns cells robots shelters |

    <category: 'AdventOfCode2026'>
    <comment: 'One robot region: find the cheapest assignment of robots to shelters.'>

    Day10Region class >> fromString: text [
        <category: 'Instance Creation'>
        ^self new setFromString: text
    ]

    setFromString: text [
        <category: 'Initializing'>
        | lines |
        lines := text lines reject: [:line | line isEmpty].
        rows := lines size.
        columns := rows > 0 ifTrue: [(lines at: 1) size] ifFalse: [0].
        cells := Array new: rows * columns withAll: $#.
        robots := OrderedCollection new.
        shelters := OrderedCollection new.
        1 to: rows do: [:row |
            | line |
            line := lines at: row.
            1 to: line size do: [:column |
                | index tile |
                index := ((row - 1) * columns) + column.
                tile := line at: column.
                cells at: index put: tile.
                tile = $@ ifTrue: [robots add: index].
                tile = $S ifTrue: [shelters add: index]]].
        robots := robots asArray.
        shelters := shelters asArray
    ]

    passableAt: index [
        <category: 'Testing'>
        ^(cells at: index) ~= $#
    ]

    neighborIndicesOf: index [
        <category: 'Accessing'>
        | row column result |
        row := ((index - 1) // columns) + 1.
        column := ((index - 1) \\ columns) + 1.
        result := OrderedCollection new.
        row > 1 ifTrue: [result add: index - columns].
        row < rows ifTrue: [result add: index + columns].
        column > 1 ifTrue: [result add: index - 1].
        column < columns ifTrue: [result add: index + 1].
        ^result select: [:neighbor | self passableAt: neighbor]
    ]

    distancesFrom: startIndex [
        <category: 'Solving'>
        | distances queue |
        distances := Array new: rows * columns.
        queue := OrderedCollection new.
        distances at: startIndex put: 0.
        queue add: startIndex.
        [queue isEmpty] whileFalse: [
            | current nextDistance |
            current := queue removeFirst.
            nextDistance := (distances at: current) + 1.
            (self neighborIndicesOf: current) do: [:neighbor |
                (distances at: neighbor) ifNil: [
                    distances at: neighbor put: nextDistance.
                    queue add: neighbor]]].
        ^distances
    ]

    unreachableCost [
        <category: 'Constants'>
        ^1000000000
    ]

    costMatrix [
        <category: 'Solving'>
        | matrix robotIndex |
        matrix := Array new: robots size.
        1 to: robots size do: [:row |
            | distances costs |
            distances := self distancesFrom: (robots at: row).
            costs := Array new: shelters size.
            1 to: shelters size do: [:column |
                costs at: column put: ((distances at: (shelters at: column)) ifNil: [self unreachableCost])].
            matrix at: row put: costs].
        ^matrix
    ]

    assignmentCost: costs [
        <category: 'Solving'>
        | n m used best |
        n := costs size.
        n = 0 ifTrue: [^0].
        m := (costs at: 1) size.
        used := Array new: m withAll: false.
        best := self unreachableCost * 2.
        best := self bestAssignmentCost: costs
            robot: 1
            count: n
            columns: m
            used: used
            current: 0
            best: best.
        ^best
    ]

    bestAssignmentCost: costs robot: robotIndex count: robotCount columns: columnCount used: used current: current best: best [
        <category: 'Solving'>
        | result |
        current >= best ifTrue: [^best].
        robotIndex > robotCount ifTrue: [^current].
        result := best.
        1 to: columnCount do: [:column |
            (used at: column) ifFalse: [
                | next |
                next := current + ((costs at: robotIndex) at: column).
                next < result ifTrue: [
                    used at: column put: true.
                    result := self bestAssignmentCost: costs
                        robot: robotIndex + 1
                        count: robotCount
                        columns: columnCount
                        used: used
                        current: next
                        best: result.
                    used at: column put: false]]].
        ^result
    ]

    minimumInstructions [
        <category: 'Solving'>
        | cost |
        robots size > shelters size ifTrue: [self error: 'More robots than shelters'].
        cost := self assignmentCost: self costMatrix.
        cost >= self unreachableCost ifTrue: [self error: 'No reachable shelter assignment'].
        ^cost
    ]

    buildTransitions [
        <category: 'Solving'>
        | transitions directions |
        transitions := Array new: 4.
        directions := self directions.
        1 to: directions size do: [:directionIndex |
            | direction table deltaRow deltaColumn |
            direction := directions at: directionIndex.
            deltaRow := direction at: 2.
            deltaColumn := direction at: 3.
            table := Array new: rows * columns.
            1 to: rows * columns do: [:index |
                | row column nextRow nextColumn nextIndex candidate |
                row := ((index - 1) // columns) + 1.
                column := ((index - 1) \\ columns) + 1.
                nextRow := row + deltaRow.
                nextColumn := column + deltaColumn.
                nextIndex := index.
                ((nextRow between: 1 and: rows) and: [(nextColumn between: 1 and: columns)])
                    ifTrue: [
                        candidate := ((nextRow - 1) * columns) + nextColumn.
                        (self passableAt: candidate) ifTrue: [nextIndex := candidate]].
                table at: index put: nextIndex].
            transitions at: directionIndex put: table].
        ^transitions
    ]

    nearestShelterDistances [
        <category: 'Solving'>
        | distances queue |
        distances := Array new: rows * columns withAll: self unreachableCost.
        queue := OrderedCollection new.
        shelters do: [:shelter |
            distances at: shelter put: 0.
            queue add: shelter].
        [queue isEmpty] whileFalse: [
            | current nextDistance |
            current := queue removeFirst.
            nextDistance := (distances at: current) + 1.
            (self neighborIndicesOf: current) do: [:neighbor |
                (nextDistance < (distances at: neighbor)) ifTrue: [
                    distances at: neighbor put: nextDistance.
                    queue add: neighbor]]].
        ^distances
    ]

    heuristicFor: state distances: nearestDistances [
        <category: 'Solving'>
        | best |
        best := 0.
        state do: [:position |
            | distance |
            distance := nearestDistances at: position.
            distance > best ifTrue: [best := distance]].
        ^best
    ]

    isGoalState: state [
        <category: 'Testing'>
        ^state allSatisfy: [:position | (cells at: position) = $S]
    ]

    nextStateFrom: state using: transition [
        <category: 'Solving'>
        | next |
        next := Array new: state size.
        1 to: state size do: [:index |
            next at: index put: (transition at: (state at: index))].
        ^next asSortedCollection asArray
    ]

    minimumBroadcastInstructions [
        <category: 'Solving'>
        | transitions nearestDistances start heap bestCosts |
        start := robots asSortedCollection asArray.
        (self isGoalState: start) ifTrue: [^0].
        transitions := self buildTransitions.
        nearestDistances := self nearestShelterDistances.
        heap := Day10MinHeap new.
        bestCosts := Dictionary new.
        bestCosts at: start put: 0.
        heap insertState: start
            cost: 0
            priority: (self heuristicFor: start distances: nearestDistances).
        [heap isEmpty] whileFalse: [
            | entry state cost |
            entry := heap removeMin.
            state := entry at: 1.
            cost := entry at: 2.
            cost = (bestCosts at: state ifAbsent: [-1]) ifTrue: [
                transitions do: [:transition |
                    | next nextCost |
                    next := self nextStateFrom: state using: transition.
                    nextCost := cost + 1.
                    (self isGoalState: next) ifTrue: [^nextCost].
                    nextCost < (bestCosts at: next ifAbsent: [self unreachableCost * 2]) ifTrue: [
                        bestCosts at: next put: nextCost.
                        heap insertState: next
                            cost: nextCost
                            priority: nextCost + (self heuristicFor: next distances: nearestDistances)]]]].
        self error: 'No broadcast solution'
    ]

    directions [
        <category: 'Constants'>
        ^#(#('right' 0 1) #('down' 1 0) #('left' 0 -1) #('up' -1 0))
    ]
]

Object subclass: Day10 [
    | regions |

    <category: 'AdventOfCode2026'>
    <comment: 'Product of the minimum instruction counts across all regions.'>

    Day10 class >> fromString: inputString [
        <category: 'Instance Creation'>
        ^self new setRegionsFromString: inputString
    ]

    setRegionsFromString: inputString [
        <category: 'Initializing'>
        | blocks current |
        regions := OrderedCollection new.
        current := OrderedCollection new.
        inputString lines do: [:line |
            line isEmpty
                ifTrue: [
                    current isEmpty ifFalse: [
                        regions add: (Day10Region fromString: (self joinLines: current)).
                        current := OrderedCollection new]]
                ifFalse: [current add: line]].
        current isEmpty ifFalse: [
            regions add: (Day10Region fromString: (self joinLines: current))]
    ]

    joinLines: lines [
        <category: 'Parsing'>
        ^String streamContents: [:stream |
            1 to: lines size do: [:index |
                index > 1 ifTrue: [stream nextPut: Character nl].
                stream nextPutAll: (lines at: index)]]
    ]

    partOneProduct [
        <category: 'Solving'>
        ^regions inject: 1 into: [:product :region | product * region minimumInstructions]
    ]

    partTwoProduct [
        <category: 'Solving'>
        ^regions inject: 1 into: [:product :region | product * region minimumBroadcastInstructions]
    ]
]
