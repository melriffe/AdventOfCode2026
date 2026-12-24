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
]
