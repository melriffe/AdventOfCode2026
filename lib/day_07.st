"Day 7: Lava Flows"

Object subclass: Day07Expression [
    | constant terms |

    <category: 'AdventOfCode2026'>
    <comment: 'An affine expression: constant + sum of coefficient * basis variable.'>

    Day07Expression class >> constant: aNumber [
        <category: 'Instance Creation'>
        ^self new setConstant: aNumber
    ]

    Day07Expression class >> variable: aName [
        <category: 'Instance Creation'>
        | expression |
        expression := self constant: 0.
        expression addTerm: 1 at: aName.
        ^expression
    ]

    setConstant: aNumber [
        <category: 'Initializing'>
        constant := aNumber.
        terms := Dictionary new
    ]

    constant [
        <category: 'Accessing'>
        ^constant
    ]

    terms [
        <category: 'Accessing'>
        ^terms
    ]

    isDetermined [
        <category: 'Testing'>
        ^terms isEmpty
    ]

    coefficientOf: aBasis [
        <category: 'Accessing'>
        ^terms at: aBasis ifAbsent: [0]
    ]

    addConstant: aNumber [
        <category: 'Mutating'>
        constant := constant + aNumber
    ]

    addTerm: aCoefficient at: aBasis [
        <category: 'Mutating'>
        | updated |
        updated := (self coefficientOf: aBasis) + aCoefficient.
        updated = 0
            ifTrue: [terms removeKey: aBasis ifAbsent: [nil]]
            ifFalse: [terms at: aBasis put: updated]
    ]

    withCoefficient: aNumber [
        <category: 'Arithmetic'>
        | result |
        result := self class constant: constant * aNumber.
        terms keysAndValuesDo: [:basis :coeff |
            result addTerm: coeff * aNumber at: basis].
        ^result
    ]

    plus: another [
        <category: 'Arithmetic'>
        | result |
        result := self withCoefficient: 1.
        result addConstant: another constant.
        another terms keysAndValuesDo: [:basis :coeff |
            result addTerm: coeff at: basis].
        ^result
    ]

    substituted: aBasis with: replacement [
        <category: 'Arithmetic'>
        | factor result |
        factor := self coefficientOf: aBasis.
        factor = 0 ifTrue: [^self].
        result := replacement withCoefficient: factor.
        terms keysAndValuesDo: [:basis :coeff |
            basis = aBasis ifFalse: [result addTerm: coeff at: basis]].
        result addConstant: constant.
        ^result
    ]

    solutionFor: aBasis target: aTarget [
        <category: 'Arithmetic'>
        | coeff result |
        coeff := self coefficientOf: aBasis.
        result := self class constant: (aTarget - constant) / coeff.
        terms keysAndValuesDo: [:basis :c |
            basis = aBasis ifFalse: [result addTerm: (0 - c) / coeff at: basis]].
        ^result
    ]
]

Object subclass: Day07 [
    | equations |

    <category: 'AdventOfCode2026'>
    <comment: 'Resolve location instructions as a system of linear equations in 2D.'>

    Day07 class >> fromString: inputString [
        <category: 'Instance Creation'>
        ^self new setEquationsFromString: inputString
    ]

    setEquationsFromString: inputString [
        <category: 'Initializing'>
        equations := OrderedCollection new.
        inputString lines do: [:line | self addEquationFromLine: line]
    ]

    addEquationFromLine: line [
        <category: 'Parsing'>
        | tokens name coefficients |
        tokens := line tokenize: ' '.
        tokens size < 4 ifTrue: [^self].
        name := tokens at: 1.
        coefficients := Dictionary new.
        (tokens at: 3) = 'at' ifTrue: [
            | point |
            point := self parsePoint: (tokens at: 4).
            self addCoefficient: 1 for: name in: coefficients.
            equations add: (Array with: coefficients with: (point x) with: (point y))].
        (tokens at: 4) = 'from' ifTrue: [
            | delta |
            delta := self parsePoint: (tokens at: 3).
            self addCoefficient: 1 for: name in: coefficients.
            self addCoefficient: -1 for: (tokens at: 5) in: coefficients.
            equations add: (Array with: coefficients with: (delta x) with: (delta y))].
        (tokens at: 3) = 'between' ifTrue: [
            self addCoefficient: 2 for: name in: coefficients.
            self addCoefficient: -1 for: (tokens at: 4) in: coefficients.
            self addCoefficient: -1 for: (tokens at: 6) in: coefficients.
            equations add: (Array with: coefficients with: 0 with: 0)]
    ]

    addCoefficient: aNumber for: aName in: coefficients [
        <category: 'Parsing'>
        coefficients
            at: aName
            put: (aNumber + (coefficients at: aName ifAbsent: [0]))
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

    expressionFor: aName in: expressions [
        <category: 'Solving'>
        ^expressions at: aName ifAbsent: [Day07Expression variable: aName]
    ]

    choosePivotIn: expression [
        <category: 'Solving'>
        | keys |
        keys := expression terms keys.
        keys isEmpty ifTrue: [^nil].
        ^keys detect: [:basis | (expression coefficientOf: basis) abs = 1]
            ifNone: [keys anyOne]
    ]

    substitute: expression target: target in: expressions [
        <category: 'Solving'>
        | pivot replacement |
        pivot := self choosePivotIn: expression.
        pivot isNil ifTrue: [
            expression constant = target
                ifFalse: [self error: 'Inconsistent location instructions'].
            ^self].
        replacement := expression solutionFor: pivot target: target.
        expressions keys do: [:name |
            expressions
                at: name
                put: ((expressions at: name) substituted: pivot with: replacement)].
        expressions at: pivot put: replacement
    ]

    solveCoordinate: coordinateIndex [
        <category: 'Solving'>
        | expressions |
        expressions := Dictionary new.
        equations do: [:equation |
            | total coefficients |
            total := Day07Expression constant: 0.
            coefficients := equation at: 1.
            coefficients keysAndValuesDo: [:name :coeff |
                total := total plus: ((self expressionFor: name in: expressions)
                    withCoefficient: coeff)].
            self substitute: total
                target: (equation at: coordinateIndex + 1)
                in: expressions].
        ^expressions
    ]

    coordinatesOf: aName [
        <category: 'Solving'>
        | xExpressions yExpressions xExpr yExpr |
        xExpressions := self solveCoordinate: 1.
        yExpressions := self solveCoordinate: 2.
        xExpr := self expressionFor: aName in: xExpressions.
        yExpr := self expressionFor: aName in: yExpressions.
        (xExpr isDetermined and: [yExpr isDetermined])
            ifFalse: [^nil].
        ^Point x: xExpr constant y: yExpr constant
    ]

    shovelCoordinates [
        <category: 'Solving'>
        ^self coordinatesOf: 'SHOVEL'
    ]

    xCoordinates [
        <category: 'Solving'>
        ^self coordinatesOf: 'X'
    ]
]
