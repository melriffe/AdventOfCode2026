"Day 2: Fulminating Farmland"

Object subclass: Day02 [
    | program |

    <category: 'AdventOfCode2026'>
    <comment: 'Compute the distance traveled by the waypoint-following robot.'>

    Day02 class >> fromString: inputString [
        <category: 'Instance Creation'>
        ^self new setProgramFromString: inputString
    ]

    setProgramFromString: inputString [
        <category: 'Initializing'>
        program := inputString reject: [:each | each isSeparator]
    ]

    colors [
        <category: 'Accessing'>
        ^'roygbv'
    ]

    stepFrom: currentIndex to: targetIndex [
        <category: 'Solving'>
        | step |
        step := (targetIndex - currentIndex) \\ self colors size.
        ^step = 0
            ifTrue: [self colors size]
            ifFalse: [step]
    ]

    totalDistance [
        <category: 'Solving'>
        | colors position distance |
        colors := self colors.
        position := 1.
        distance := 0.
        program do: [:instruction |
            | target |
            target := colors indexOf: instruction.
            target = 0 ifTrue: [self error: 'Unknown waypoint color: ', instruction asString].
            distance := distance + (self stepFrom: position to: target).
            position := target].
        ^distance
    ]

    bestStepFrom: currentIndex among: remaining [
        <category: 'Solving'>
        | bestColor bestStep |
        bestColor := nil.
        bestStep := 0.
        self colors doWithIndex: [:color :index |
            (remaining occurrencesOf: color) > 0 ifTrue: [
                | step |
                step := self stepFrom: currentIndex to: index.
                step > bestStep ifTrue: [
                    bestStep := step.
                    bestColor := color]]].
        ^bestColor -> bestStep
    ]

    maximumDistance [
        <category: 'Solving'>
        | remaining position distance best |
        remaining := program asBag.
        position := 1.
        distance := 0.
        [remaining isEmpty] whileFalse: [
            best := self bestStepFrom: position among: remaining.
            remaining remove: best key.
            distance := distance + best value.
            position := self colors indexOf: best key].
        ^distance
    ]
]
