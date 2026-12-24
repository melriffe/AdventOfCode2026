"Shared input file helper for Advent of Code puzzles."

Object subclass: AocInput [
    <category: 'AdventOfCode2026'>

    AocInput class >> contentsOfFile: aPath [
        <category: 'File Access'>
        | stream |
        stream := FileStream open: aPath mode: FileStream read.
        ^[String streamContents: [:out |
            [stream atEnd] whileFalse: [out nextPutAll: stream nextLine; nl]]]
            ensure: [stream close]
    ]
]
