"Day 9: Peaceful Parlor - Tests"

TestCase subclass: Day09Test [
    <category: 'AdventOfCode2026-Tests'>

    exampleData [
        <category: 'Support'>
        ^'...#..
......
F...F.
L..7..
......
...#..'
    ]

    exerciseData [
        <category: 'Support'>
        ^AocInput contentsOfFile: 'data/day_09.data'
    ]

    testExample [
        <category: 'Testing'>
        | day |
        day := Day09 fromString: self exampleData.
        day deduce.
        self
            assert: day boardString = 'F-7#F7
L.....
F..JF.
L..7..
F.....
L-J#LJ'
            description: 'Example board should be deduced as expected'.
        self
            assert: day totalPrintTime = 290521
            description: 'Example print time should be 290521'
    ]

    testTinyBoard [
        <category: 'Testing'>
        | day |
        day := Day09 fromString: 'F-7
|#|
L-J'.
        day deduce.
        self
            assert: day totalPrintTime = 50104
            description: 'Tiny board print time should be 50104'
    ]

    testLargeExample [
        <category: 'Testing'>
        | day |
        day := Day09 fromString: '..........
.|.F..|...
..|....-..
...L.F-..J
L...#...-.
.....-...|
..7#L..|..
|.........
..||..-.-.
..........'.
        day deduce.
        self
            assert: day boardString = 'F7F-.....7
|||F..|L..
..||FJL-..
...LJF-..J
L..7#L..-7
F..JF-.F7|
|F7#L..|||
|||F...JLJ
||||..---7
LJLJL----J'
            description: 'Large example board should be deduced as expected'.
        self
            assert: day totalPrintTime = 1853455
            description: 'Large example print time should be 1853455'
    ]

    testExamplePartTwo [
        <category: 'Testing'>
        self
            assert: (Day09 fromString: self exampleData) fullRepairPrintTime = 662985
            description: 'Example full repair print time should be 662985'
    ]

    testTinyBoardPartTwo [
        <category: 'Testing'>
        self
            assert: (Day09 fromString: 'F-7
|#|
L-J') fullRepairPrintTime = 50104
            description: 'Already complete tiny board should take 50104'
    ]

    testLargeExamplePartTwo [
        <category: 'Testing'>
        self
            assert: (Day09 fromString: '..........
.|.F..|...
..|....-..
...L.F-..J
L...#...-.
.....-...|
..7#L..|..
|.........
..||..-.-.
..........') fullRepairPrintTime = 2663193
            description: 'Large example full repair print time should be 2663193'
    ]

    testExercisePartOne [
        <category: 'Testing'>
        | day |
        day := Day09 fromString: self exerciseData.
        day deduce.
        self
            assert: day totalPrintTime = 8033657479
            description: 'Exercise print time should be 8033657479'
    ]

    testExercisePartTwo [
        <category: 'Testing'>
        self
            assert: (Day09 fromString: self exerciseData) fullRepairPrintTime = 8730964912
            description: 'Exercise full repair print time should be 8730964912'
    ]
]
