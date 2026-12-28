"Day 4: Perilous Pier - Tests"

TestCase subclass: Day04Test [
    <category: 'AdventOfCode2026-Tests'>

    exampleData [
        <category: 'Support'>
        ^'rgbrgbrgbr
?rv
o??v???y
??bg?v??
??b?????
???'
    ]

    examplePartTwoData [
        <category: 'Support'>
        ^'rro??
?g
?g???
??r?????
??g?
??
yy?v?o
???v
b?g??
?y??v?or
????r?o
??
?????
?r??v?r'
    ]

    exerciseData [
        <category: 'Support'>
        ^AocInput contentsOfFile: 'data/day_04.data'
    ]

    assertMinimum: expected forBarcode: aBarcode [
        <category: 'Support'>
        self
            assert: ((Day04 fromString: aBarcode) minimumInstructionsFor: aBarcode) = expected
            description: 'Barcode ', aBarcode, ' should need ', expected printString, ' instructions'
    ]

    testExampleRgb [
        <category: 'Testing'>
        self assertMinimum: 3 forBarcode: 'rgbrgbrgbr'
    ]

    testExampleQrv [
        <category: 'Testing'>
        self assertMinimum: 2 forBarcode: '?rv'
    ]

    testExampleOqyv [
        <category: 'Testing'>
        self assertMinimum: 5 forBarcode: 'o??v???y'
    ]

    testExampleBg [
        <category: 'Testing'>
        self assertMinimum: 4 forBarcode: '??bg?v??'
    ]

    testExampleB [
        <category: 'Testing'>
        self assertMinimum: 1 forBarcode: '??b?????'
    ]

    testExampleUnknown [
        <category: 'Testing'>
        self assertMinimum: 1 forBarcode: '???'
    ]

    testExampleTotal [
        <category: 'Testing'>
        self
            assert: (Day04 fromString: self exampleData) totalInstructions = 16
            description: 'Example total should be 16'
    ]

    testExercisePartOne [
        <category: 'Testing'>
        self
            assert: (Day04 fromString: self exerciseData) totalInstructions = 7934
            description: 'Exercise part 1 should be 7934'
    ]

    testExamplePartTwo [
        <category: 'Testing'>
        | day |
        day := Day04 fromString: self examplePartTwoData.
        self
            assert: day combinedBarcode = 'rro???g?g?????r???????g???yy?v?o???vb?g???y??v?or????r?o????????r??v?r'
            description: 'Removing newlines should join the document into one barcode'.
        self
            assert: day minimumCombinedInstructions = 16
            description: 'Example part 2 should be 16'
    ]

    testExercisePartTwo [
        <category: 'Testing'>
        self
            assert: (Day04 fromString: self exerciseData) minimumCombinedInstructions = 1684
            description: 'Exercise part 2 should be 1684'
    ]
]
