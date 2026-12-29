"Day 11: Sprawling Warehouse"

Object subclass: Day11 [
    | instructions |

    <category: 'AdventOfCode2026'>
    <comment: 'Run the warehouse logistics assembly program.'>

    Day11 class >> fromString: inputString [
        <category: 'Instance Creation'>
        ^self new setInstructionsFromString: inputString
    ]

    setInstructionsFromString: inputString [
        <category: 'Initializing'>
        instructions := (inputString lines reject: [:line | line isEmpty]) asArray
    ]

    parseInteger: token [
        <category: 'Parsing'>
        | value |
        value := token asInteger.
        (value = 0 and: [token ~= '0' and: [(token endsWith: '0') not]])
            ifTrue: [
                "Handle leading + like +513 or -8 already handled by asInteger in most cases"
                (token notEmpty and: [token first = $+])
                    ifTrue: [^token copyFrom: 2 to: token size asInteger]].
        ^value
    ]

    valueFromToken: token accumulator: acc [
        <category: 'Evaluating'>
        token = 'acc' ifTrue: [^acc].
        ^token asInteger
    ]

    conditionHoldsFor: line accumulator: acc [
        <category: 'Evaluating'>
        | parts op value |
        (line indexOfSubCollection: ' if ' startingAt: 1) > 0 ifFalse: [^true].
        parts := ((line copyFrom: (line indexOfSubCollection: ' if ' startingAt: 1) + 4 to: line size)
            tokenize: ' ').
        op := parts at: 2.
        value := (parts at: 3) asInteger.
        op = '<' ifTrue: [^acc < value].
        op = '>' ifTrue: [^acc > value].
        self error: 'Unknown condition: ' , line.
        ^false
    ]

    executeLine: line accumulator: acc [
        <category: 'Evaluating'>
        | statement tokens left right op result |
        (self conditionHoldsFor: line accumulator: acc) ifFalse: [^acc].
        statement := (line indexOfSubCollection: ' if ' startingAt: 1) > 0
            ifTrue: [line copyFrom: 1 to: (line indexOfSubCollection: ' if ' startingAt: 1) - 1]
            ifFalse: [line].
        tokens := statement tokenize: ' '.
        "tokens like #(acc = acc + 48) or #(acc = 3937 - acc)"
        left := tokens at: 3.
        op := tokens at: 4.
        right := tokens at: 5.
        op = '+' ifTrue: [
            result := (self valueFromToken: left accumulator: acc)
                + (self valueFromToken: right accumulator: acc).
            ^result].
        op = '-' ifTrue: [
            result := (self valueFromToken: left accumulator: acc)
                - (self valueFromToken: right accumulator: acc).
            ^result].
        self error: 'Unknown op: ' , statement.
        ^acc
    ]

    runFrom: initialAcc [
        <category: 'Solving'>
        | acc |
        acc := initialAcc.
        instructions do: [:line | acc := self executeLine: line accumulator: acc].
        ^acc
    ]

    parseProgram [
        <category: 'Parsing'>
        ^instructions collect: [:line | self parseInstruction: line]
    ]

    parseInstruction: line [
        <category: 'Parsing'>
        | statement tokens left op right cond |
        cond := nil.
        (line indexOfSubCollection: ' if ' startingAt: 1) > 0
            ifTrue: [
                | condText condParts condOp condValue split |
                split := line indexOfSubCollection: ' if ' startingAt: 1.
                statement := line copyFrom: 1 to: split - 1.
                condText := line copyFrom: split + 4 to: line size.
                condParts := condText tokenize: ' '.
                condOp := condParts at: 2.
                condValue := (condParts at: 3) asInteger.
                cond := Array with: condOp with: condValue]
            ifFalse: [statement := line].
        tokens := statement tokenize: ' '.
        left := tokens at: 3.
        op := tokens at: 4.
        right := tokens at: 5.
        ^Array with: left with: op with: right with: cond
    ]

    affineForInstruction: instruction [
        <category: 'Solving'>
        | left op right leftA leftB rightA rightB |
        left := instruction at: 1.
        op := instruction at: 2.
        right := instruction at: 3.
        left = 'acc'
            ifTrue: [leftA := 1. leftB := 0]
            ifFalse: [leftA := 0. leftB := left asInteger].
        right = 'acc'
            ifTrue: [rightA := 1. rightB := 0]
            ifFalse: [rightA := 0. rightB := right asInteger].
        op = '+'
            ifTrue: [^Array with: (leftA + rightA) with: (leftB + rightB)].
        op = '-'
            ifTrue: [^Array with: (leftA - rightA) with: (leftB - rightB)].
        self error: 'Unknown op: ' , op.
        ^Array with: 1 with: 0
    ]

    intersectInterval: first with: second [
        <category: 'Solving'>
        | left right |
        left := (first at: 1) max: (second at: 1).
        right := (first at: 2) min: (second at: 2).
        left <= right ifTrue: [^Array with: left with: right].
        ^nil
    ]

    subtractInterval: cut from: interval [
        <category: 'Solving'>
        | left right cutLeft cutRight result |
        left := interval at: 1.
        right := interval at: 2.
        cutLeft := cut at: 1.
        cutRight := cut at: 2.
        result := OrderedCollection new.
        (cutLeft > right or: [cutRight < left]) ifTrue: [
            result add: (Array with: left with: right).
            ^result].
        cutLeft > left ifTrue: [result add: (Array with: left with: ((right min: (cutLeft - 1))))].
        cutRight < right ifTrue: [result add: (Array with: ((left max: (cutRight + 1))) with: right)].
        ^result
    ]

    conditionInterval: cond [
        <category: 'Solving'>
        | op value |
        op := cond at: 1.
        value := cond at: 2.
        op = '<' ifTrue: [^Array with: (self veryNegative) with: (value - 1)].
        op = '>' ifTrue: [^Array with: (value + 1) with: self veryPositive].
        self error: 'Unknown condition op: ' , op.
        ^nil
    ]

    veryNegative [
        <category: 'Constants'>
        ^-1000000000000000000000000000000
    ]

    veryPositive [
        <category: 'Constants'>
        ^1000000000000000000000000000000
    ]

    preimageOf: interval a: a b: b [
        <category: 'Solving'>
        | left right |
        left := interval at: 1.
        right := interval at: 2.
        a = 1 ifTrue: [^Array with: (left - b) with: (right - b)].
        ^Array with: (b - right) with: (b - left)
    ]

    addInterval: interval to: collection [
        <category: 'Solving'>
        (interval at: 1) <= (interval at: 2) ifTrue: [collection add: interval]
    ]

    mergeIntervals: intervals [
        <category: 'Solving'>
        | sorted merged |
        intervals isEmpty ifTrue: [^OrderedCollection new].
        sorted := intervals asSortedCollection: [:a :b |
            (a at: 1) = (b at: 1)
                ifTrue: [(a at: 2) < (b at: 2)]
                ifFalse: [(a at: 1) < (b at: 1)]].
        merged := OrderedCollection new.
        sorted do: [:interval |
            (merged isEmpty or: [(interval at: 1) > ((merged last at: 2) + 1)])
                ifTrue: [merged add: (Array with: (interval at: 1) with: (interval at: 2))]
                ifFalse: [
                    (merged last at: 2) < (interval at: 2)
                        ifTrue: [merged at: merged size put: (Array with: (merged last at: 1) with: (interval at: 2))]]].
        ^merged
    ]

    countPreimagesOf: target [
        <category: 'Solving'>
        | current program |
        current := OrderedCollection with: (Array with: target with: target).
        program := self parseProgram.
        program reverseDo: [:instruction |
            | next affine a b cond |
            next := OrderedCollection new.
            affine := self affineForInstruction: instruction.
            a := affine at: 1.
            b := affine at: 2.
            cond := instruction at: 4.
            current do: [:interval |
                cond isNil
                    ifTrue: [self addInterval: (self preimageOf: interval a: a b: b) to: next]
                    ifFalse: [
                        | condInterval pre hit |
                        condInterval := self conditionInterval: cond.
                        pre := self preimageOf: interval a: a b: b.
                        hit := self intersectInterval: pre with: condInterval.
                        hit ifNotNil: [self addInterval: hit to: next].
                        (self subtractInterval: condInterval from: interval) do: [:part |
                            self addInterval: part to: next]]].
            current := self mergeIntervals: next].
        ^current inject: 0 into: [:sum :interval | sum + ((interval at: 2) - (interval at: 1) + 1)]
    ]
]
