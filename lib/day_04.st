"Day 4: Perilous Pier"

Object subclass: Day04 [
    | barcodes |

    <category: 'AdventOfCode2026'>
    <comment: 'Compute the minimum barcode-printer instructions needed to reprint damaged barcodes.'>

    Day04 class >> fromString: inputString [
        <category: 'Instance Creation'>
        ^self new setBarcodesFromString: inputString
    ]

    setBarcodesFromString: inputString [
        <category: 'Initializing'>
        barcodes := inputString lines reject: [:each | each isEmpty]
    ]

    minimumInstructionsFor: aBarcode [
        <category: 'Solving'>
        1 to: aBarcode size do: [:period |
            (self period: period fitsBarcode: aBarcode) ifTrue: [^period]].
        ^aBarcode size
    ]

    period: period fitsBarcode: aBarcode [
        <category: 'Solving'>
        0 to: period - 1 do: [:offset |
            | known |
            known := nil.
            offset to: aBarcode size - 1 by: period do: [:index |
                | color |
                color := aBarcode at: index + 1.
                color = $? ifFalse: [
                    known isNil
                        ifTrue: [known := color]
                        ifFalse: [known = color ifFalse: [^false]]]]].
        ^true
    ]

    totalInstructions [
        <category: 'Solving'>
        ^barcodes inject: 0 into: [:sum :barcode | sum + (self minimumInstructionsFor: barcode)]
    ]

    combinedBarcode [
        <category: 'Solving'>
        ^String streamContents: [:stream |
            barcodes do: [:barcode | stream nextPutAll: barcode]]
    ]

    minimumCombinedInstructions [
        <category: 'Solving'>
        ^self minimumInstructionsFor: self combinedBarcode
    ]
]
