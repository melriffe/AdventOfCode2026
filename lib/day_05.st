"Day 5: Rhythmic Factory"

Object subclass: Day05 [
    | buttons |

    <category: 'AdventOfCode2026'>
    <comment: 'Find every number reachable on a fancy microwave in at most three button presses.'>

    Day05 class >> fromString: inputString [
        <category: 'Instance Creation'>
        ^self new setButtonsFromString: inputString
    ]

    setButtonsFromString: inputString [
        <category: 'Initializing'>
        | token |
        buttons := OrderedCollection new.
        token := nil.
        inputString do: [:char |
            char = $[
                ifTrue: [token := '' writeStream]
                ifFalse: [
                    char = $]
                        ifTrue: [
                            token ifNotNil: [
                                buttons add: (self actionFor: token contents)].
                            token := nil]
                        ifFalse: [
                            token ifNotNil: [token nextPut: char]]]]
    ]

    actionFor: token [
        <category: 'Parsing'>
        | first |
        first := token at: 1.
        first = $*
            ifTrue: [^[:value | value * (token copyFrom: 2 to: token size) asInteger]].
        first = $/
            ifTrue: [^[:value | value // (token copyFrom: 2 to: token size) asInteger]].
        token = 'oct'
            ifTrue: [^[:value | (String streamContents: [:stream | value printOn: stream base: 8]) asInteger]].
        token = 'bksp'
            ifTrue: [^[:value | self backspace: value]].
        (token size >= 3 and: [((token at: 2) = $-) and: [(token at: 3) = $>]])
            ifTrue: [^self replaceActionFor: token].
        ^[:value | self append: token to: value]
    ]

    replaceActionFor: token [
        <category: 'Parsing'>
        | arrow from to |
        arrow := token indexOf: $> startingAt: 3.
        from := token copyFrom: 1 to: arrow - 2.
        to := token copyFrom: arrow + 1 to: token size.
        ^[:value | (value printString copyReplaceAll: from with: to) asInteger]
    ]

    append: token to: value [
        <category: 'Solving'>
        ^value = 0
            ifTrue: [token asInteger]
            ifFalse: [(value printString , token) asInteger]
    ]

    backspace: value [
        <category: 'Solving'>
        | digits |
        digits := value printString.
        ^digits size = 1
            ifTrue: [0]
            ifFalse: [(digits copyFrom: 1 to: digits size - 1) asInteger]
    ]

    reachableValues [
        <category: 'Solving'>
        | reached frontier |
        reached := Set with: 0.
        frontier := Set with: 0.
        3 timesRepeat: [
            frontier := self expand: frontier excluding: reached maximum: nil].
        ^reached
    ]

    allReachableValues [
        <category: 'Solving'>
        | reached frontier |
        reached := Set with: 0.
        frontier := Set with: 0.
        [frontier isEmpty] whileFalse: [
            frontier := self expand: frontier excluding: reached maximum: 9999].
        ^reached
    ]

    expand: frontier excluding: reached maximum: maxValue [
        <category: 'Solving'>
        | next |
        next := Set new.
        frontier do: [:value |
            buttons do: [:action |
                | result |
                result := action value: value.
                ((maxValue isNil or: [result <= maxValue])
                    and: [(reached includes: result) not])
                    ifTrue: [next add: result]]].
        reached addAll: next.
        ^next
    ]

    sumOfReachableValues [
        <category: 'Solving'>
        ^self reachableValues inject: 0 into: [:sum :value | sum + value]
    ]

    sumOfAllReachableValues [
        <category: 'Solving'>
        ^self allReachableValues inject: 0 into: [:sum :value | sum + value]
    ]
]
