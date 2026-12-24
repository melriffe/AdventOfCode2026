"Day 3: Foggy Forest"

Object subclass: Day03 [
    | rows |

    <category: 'AdventOfCode2026'>
    <comment: 'Count grid-aligned squares whose four corners contain trees.'>

    Day03 class >> fromString: inputString [
        <category: 'Instance Creation'>
        ^self new setRowsFromString: inputString
    ]

    setRowsFromString: inputString [
        <category: 'Initializing'>
        rows := (inputString lines reject: [:each | each isEmpty])
            collect: [:line | self rowMask: line]
    ]

    rowMask: aLine [
        <category: 'Parsing'>
        | mask |
        mask := 0.
        aLine doWithIndex: [:char :index |
            char = $# ifTrue: [mask := mask bitOr: (1 bitShift: index - 1)]].
        ^mask
    ]

    squaresBetweenRow: mask1 andRow: mask2 side: side [
        <category: 'Solving'>
        | common columns |
        common := mask1 bitAnd: mask2.
        columns := common bitAnd: (common bitShift: side negated).
        ^self bitCount: columns
    ]

    bitCount: anInteger [
        <category: 'Solving'>
        | bits count |
        bits := anInteger.
        count := 0.
        [bits = 0] whileFalse: [
            bits := bits bitAnd: bits - 1.
            count := count + 1].
        ^count
    ]

    countSquares [
        <category: 'Solving'>
        | total |
        total := 0.
        1 to: rows size do: [:r1 |
            (r1 + 1) to: rows size do: [:r2 |
                total := total
                    + (self squaresBetweenRow: (rows at: r1)
                        andRow: (rows at: r2)
                        side: r2 - r1)]].
        ^total
    ]
]
