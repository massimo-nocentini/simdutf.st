"
I test SimdUTF: The facade with a scripted backend: each status, the retries, the growth of memory.
"
Class {
	#name : 'SimdUTFFacadeTests',
	#superclass : 'TestCase',
	#category : 'SimdUTF-Tests-Tests',
	#package : 'SimdUTF-Tests',
	#tag : 'Tests'
}

{ #category : 'helpers' }
SimdUTFFacadeTests >> script: answers [
	| backend |
	backend := SimdUTFScriptedBackend answering: answers.
	SimdUTF testHook: #backend value: backend.
	^ backend
]

{ #category : 'helpers' }
SimdUTFFacadeTests >> word: status code: code payload: payload [
	^ (status + (4 * code) + (4096 * payload)) negated
]

{ #category : 'running' }
SimdUTFFacadeTests >> tearDown [
	SimdUTF
		testHook: #backend value: nil;
		testHook: #pluginMissing value: nil;
		testHook: #fallbackMissing value: nil.
	super tearDown
]

{ #category : 'tests' }
SimdUTFFacadeTests >> testErrorStatus [
	self script: { self word: 2 code: 4 payload: 7 }.
	self
		assert: ([ SimdUTF utf8Decode: #[1 2 3] ] on: SimdUTFInvalidUTF8 do: [ :e | e code -> e position ])
		equals: 4 -> 7.
	self script: { self word: 2 code: 6 payload: 3 }.
	self should: [ SimdUTF utf16LEDecode: #[1 2] ] raise: SimdUTFInvalidUTF16.
	self script: { self word: 2 code: 5 payload: 3 }.
	self should: [ SimdUTF utf8Encode: 'abc' ] raise: SimdUTFInvalidCharacter.
	self script: { self word: 2 code: 1002 payload: 3 }.
	self should: [ SimdUTF utf8Decode: #[1 2 3] ] raise: SimdUTFInvalidCharacter.
	self script: { self word: 2 code: 1001 payload: 3 }.
	self should: [ SimdUTF utf8Decode: #[1 2 3] ] raise: SimdUTFInvalidUTF16.
	self script: { self word: 2 code: 11 payload: 1 }.
	self should: [ SimdUTF base64Decode: 'QQ==' ] raise: SimdUTFInvalidBase64
]

{ #category : 'tests' }
SimdUTFFacadeTests >> testFailures [
	self script: { SimdUTFFailure on: #'bad index' }.
	self should: [ SimdUTF utf8Encode: 'abc' ] raise: SubscriptOutOfBounds.
	self script: { SimdUTFFailure on: #'no modification' }.
	self should: [ SimdUTF utf8Encode: 'abc' ] raise: SimdUTFArgumentError.
	self script: { SimdUTFFailure on: #'bad argument' }.
	self should: [ SimdUTF utf8Encode: 'abc' ] raise: SimdUTFArgumentError.
	self script: { self word: 0 code: 1 payload: 0 }.
	self should: [ SimdUTF utf8Encode: 'abc' ] raise: SimdUTFArgumentError
]

{ #category : 'tests' }
SimdUTFFacadeTests >> testNotFound [
	| backend |
	backend := self script: { SimdUTFFailure on: #'not found'. #[1 2 3] }.
	self assert: (SimdUTF utf8Encode: 'abc') equals: #[1 2 3].
	self assert: backend calls equals: 2.
	self assert: (SimdUTF classVarNamed: #SessionToken) identicalTo: Smalltalk session.
	backend := self script: { SimdUTFFailure on: nil. SimdUTFFailure on: #'not found' }.
	self should: [ SimdUTF utf8Encode: 'abc' ] raise: SimdUTFArgumentError.
	self assert: backend calls equals: 2
]

{ #category : 'tests' }
SimdUTFFacadeTests >> testMissingModuleIsNotFound [
	"A primitive of a module that the VM cannot find fails with what SimdUTF takes for a missing plugin (SimdUTF class>>resolve:input:units:retry: then takes another backend)"

	self assert: self primitiveOfAMissingModule isNotFound
]

{ #category : 'helpers' }
SimdUTFFacadeTests >> primitiveOfAMissingModule [
	<primitive: 'primitiveInfo' module: 'SimdUTFPluginThatIsNotThere' error: ec>
	^ SimdUTFFailure on: ec
]

{ #category : 'tests' }
SimdUTFFacadeTests >> testOverBudget [
	"A real allocation failure: grow by the payload and 1 MiB, then call once more"

	| payload before backend |
	payload := 8 * 1048576.
	before := Smalltalk vm parameterAt: 1.
	backend := self script: { self word: 1 code: 0 payload: payload. #[1 2] }.
	self assert: (SimdUTF utf8Encode: 'abc') equals: #[1 2].
	self assert: backend calls equals: 2.
	self assert: (Smalltalk vm parameterAt: 1) - before >= (payload + 1048576)
]

{ #category : 'tests' }
SimdUTFFacadeTests >> testOverBudgetBelowFreeSpace [
	"In a fragmented old space an allocation fails though the free space is larger: the growth is the payload and 1 MiB all the same"

	| payload before backend |
	payload := ((Smalltalk vm parameterAt: 54) // 2) max: 1024.
	before := Smalltalk vm parameterAt: 1.
	backend := self script: { self word: 1 code: 0 payload: payload. 'ok' }.
	self assert: (SimdUTF utf8Decode: #[1]) equals: 'ok'.
	self assert: backend calls equals: 2.
	self assert: (Smalltalk vm parameterAt: 1) - before >= (payload + 1048576)
]

{ #category : 'tests' }
SimdUTFFacadeTests >> testOverBudgetCannotGrow [
	"When the memory cannot grow (old space has a maximum, as in WebAssembly; here the maximum of vm parameter 67 is below the old space), the garbage is collected and the call made once more"

	| maximum fullGCs backend |
	maximum := Smalltalk vm parameterAt: 67.
	[
	Smalltalk vm parameterAt: 67 put: 1.
	fullGCs := Smalltalk vm parameterAt: 7.
	backend := self script: { self word: 1 code: 0 payload: 1024. #[1 2] }.
	self assert: (SimdUTF utf8Encode: 'abc') equals: #[1 2].
	self assert: backend calls equals: 2.
	self assert: (Smalltalk vm parameterAt: 7) > fullGCs.
	backend := self script: { self word: 1 code: 0 payload: 1024. self word: 1 code: 0 payload: 1024 }.
	self should: [ SimdUTF utf8Encode: 'abc' ] raise: OutOfMemory.
	self assert: backend calls equals: 2 ] ensure: [ Smalltalk vm parameterAt: 67 put: maximum ]
]

{ #category : 'tests' }
SimdUTFFacadeTests >> testOverBudgetTwice [
	"The growth did not help: the garbage is collected and the call made a last time"

	| fullGCs backend |
	fullGCs := Smalltalk vm parameterAt: 7.
	backend := self script: { self word: 1 code: 0 payload: 1024. self word: 1 code: 0 payload: 1024. #[1 2] }.
	self assert: (SimdUTF utf8Encode: 'abc') equals: #[1 2].
	self assert: backend calls equals: 3.
	self assert: (Smalltalk vm parameterAt: 7) > fullGCs
]

{ #category : 'tests' }
SimdUTFFacadeTests >> testOverBudgetThrice [
	| backend |
	backend := self script: { self word: 1 code: 0 payload: 1024. self word: 1 code: 0 payload: 1024. self word: 1 code: 0 payload: 1024 }.
	self should: [ SimdUTF utf8Encode: 'abc' ] raise: OutOfMemory.
	self assert: backend calls equals: 3
]

{ #category : 'tests' }
SimdUTFFacadeTests >> testQueries [
	self script: { self word: 2 code: 3 payload: 9 }.
	self deny: (SimdUTF isValidUTF8: #[1 2 3]).
	self script: { self word: 2 code: 5 payload: 9 }.
	self assert: (SimdUTF firstNonAsciiIndexIn: 'abc') equals: 9.
	self script: { 0 }.
	self assert: (SimdUTF isAscii: 'abc').
	self script: { 7 }.
	self assert: (SimdUTF utf8CharacterCountOf: #[1 2 3]) equals: 3
]

{ #category : 'tests' }
SimdUTFFacadeTests >> testRoomFor [
	| bytes |
	bytes := 8 * 1048576.
	SimdUTF roomFor: 100.
	SimdUTF roomFor: bytes.
	self assert: (Smalltalk vm parameterAt: 54) >= (2 * bytes)
]

{ #category : 'tests' }
SimdUTFFacadeTests >> testTooLarge [
	self script: { self word: 3 code: 0 payload: 42 }.
	self
		assert: ([ SimdUTF utf8Encode: 'abc' from: 1 to: 3 into: (ByteArray new: 1) at: 1 ] on: SimdUTFOutputTooSmall do: [ :e | e needed ])
		equals: 42
]
