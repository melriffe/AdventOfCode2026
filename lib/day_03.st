"Day 3: Foggy Forest"

Object subclass: Day03 [
    | rows trees |

    <category: 'AdventOfCode2026'>
    <comment: 'Count grid-aligned and rotated squares whose four corners contain trees.'>

    Day03 class >> fromString: inputString [
        <category: 'Instance Creation'>
        ^self new setRowsFromString: inputString
    ]

    setRowsFromString: inputString [
        <category: 'Initializing'>
        rows := OrderedCollection new.
        trees := Set new.
        (inputString lines reject: [:each | each isEmpty]) doWithIndex: [:line :row |
            | mask |
            mask := 0.
            line doWithIndex: [:char :col |
                char = $# ifTrue: [
                    mask := mask bitOr: (1 bitShift: col - 1).
                    trees add: (col - 1) @ (row - 1)]].
            rows add: mask]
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

    countAllSquares [
        "Each square is counted once from its topmost-leftmost corner p and
         the downward side p->q, with the perpendicular chosen so that p
         remains the topmost-leftmost corner."

        <category: 'Solving'>
        | total |
        total := 0.
        trees do: [:p |
            trees do: [:q |
                | dr dc wr wc |
                dr := q y - p y.
                dc := q x - p x.
                (dr > 0 and: [dc >= 0]) ifTrue: [
                    dc = 0
                        ifTrue: [wr := 0. wc := dr]
                        ifFalse: [wr := dc. wc := dr negated].
                    ((trees includes: ((p x + wc) @ (p y + wr)))
                        and: [trees includes: ((q x + wc) @ (q y + wr))])
                        ifTrue: [total := total + 1]]]].
        ^total
    ]
]
