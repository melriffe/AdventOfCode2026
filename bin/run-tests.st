"Run every SUnit test case loaded into the image and exit non-zero on failure."

TestLogPolicy subclass: AocLogPolicy [
    <category: 'Testing'>

    logFailure: failure [
        <category: 'Logging'>
        self
            nextPutAll: 'FAIL: ';
            print: self testCase.
        failure isNil ifFalse: [
            self
                nextPutAll: ': ';
                nextPutAll: failure].
        self showCr: '']

    logError: exception [
        <category: 'Logging'>
        self
            nextPutAll: 'ERROR: ';
            print: self testCase;
            nextPutAll: ': ';
            showCr: exception]
]

| suite result output |
suite := TestSuite named: 'AdventOfCode2026'.
TestCase allSubclasses do: [:each | suite addTest: each buildSuite].
result := TestResult new.
suite logPolicy: (AocLogPolicy on: FileStream stdout).
suite run: result.
output := FileStream stdout.
output
    nextPutAll: result printString;
    nl;
    flush.
ObjectMemory quit: (result hasPassed ifTrue: [0] ifFalse: [1]).
