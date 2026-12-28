"Day 7: Lava Flows"

Object subclass: Day07 [
    | rules resolved |

    <category: 'AdventOfCode2026'>
    <comment: 'Resolve location instructions to find the coordinates of the SHOVEL.'>

    Day07 class >> fromString: inputString [
        <category: 'Instance Creation'>
        ^self new setRulesFromString: inputString
    ]

    setRulesFromString: inputString [
        <category: 'Initializing'>
        rules := Dictionary new.
        resolved := Dictionary new.
        inputString lines do: [:line | self addRuleFromLine: line]
    ]

    addRuleFromLine: line [
        <category: 'Parsing'>
        | tokens name rule |
        tokens := line tokenize: ' '.
        tokens size < 4 ifTrue: [^self].
        name := tokens at: 1.
        rule := self parseRuleFrom: tokens.
        rule ifNotNil: [rules at: name put: rule]
    ]

    parseRuleFrom: tokens [
        <category: 'Parsing'>
        (tokens at: 3) = 'at'
            ifTrue: [^Array with: #at with: (self parsePoint: (tokens at: 4))].
        (tokens at: 4) = 'from'
            ifTrue: [^Array
                with: #offset
                with: (self parsePoint: (tokens at: 3))
                with: (tokens at: 5)].
        (tokens at: 3) = 'between'
            ifTrue: [^Array
                with: #between
                with: (tokens at: 4)
                with: (tokens at: 6)].
        ^nil
    ]

    parsePoint: aString [
        <category: 'Parsing'>
        | parts |
        parts := aString tokenize: ','.
        ^Point x: (self parseInteger: parts first) y: (self parseInteger: parts second)
    ]

    parseInteger: aString [
        <category: 'Parsing'>
        ^(((aString at: 1) = $+)
            ifTrue: [aString copyFrom: 2 to: aString size]
            ifFalse: [aString]) asInteger
    ]

    coordinatesOf: name [
        <category: 'Solving'>
        ^resolved at: name ifAbsentPut: [
            | rule |
            rule := rules at: name ifAbsent: [nil].
            rule isNil ifTrue: [nil] ifFalse: [self evaluateRule: rule]]
    ]

    evaluateRule: rule [
        <category: 'Solving'>
        | kind |
        kind := rule at: 1.
        kind = #at
            ifTrue: [^rule at: 2].
        kind = #offset ifTrue: [
            | base delta |
            base := self coordinatesOf: (rule at: 3).
            base isNil ifTrue: [^nil].
            delta := rule at: 2.
            ^(base x + delta x) @ (base y + delta y)].
        kind = #between ifTrue: [
            | left right |
            left := self coordinatesOf: (rule at: 2).
            right := self coordinatesOf: (rule at: 3).
            (left isNil or: [right isNil]) ifTrue: [^nil].
            ^((left x + right x) // 2) @ ((left y + right y) // 2)].
        ^nil
    ]

    shovelCoordinates [
        <category: 'Solving'>
        ^self coordinatesOf: 'SHOVEL'
    ]
]
