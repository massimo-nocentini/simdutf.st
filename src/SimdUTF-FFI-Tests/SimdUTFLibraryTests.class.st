"
I test `SimdUTFLibrary` itself:

- the protocol and the names,
- the failures of the library,
- pinning (sources and destinations left as pinned as they were, results unpinned),
- read-only and `CompiledCode` arguments,
- Symbols and instances of subclasses passed through copies,
- the class argument of a decode,
- the threshold of the facade,
- a missing plugin,
- `libraryPath:`,
- and the same answers as `SimdUTFSmalltalk` and the plugin on random calls.

Skipped when the library is not found.
"
Class {
	#name : 'SimdUTFLibraryTests',
	#superclass : 'TestCase',
	#instVars : [
		'minimumUnits'
	],
	#category : 'SimdUTF-FFI-Tests-Tests',
	#package : 'SimdUTF-FFI-Tests',
	#tag : 'Tests'
}

{ #category : 'accessing' }
SimdUTFLibraryTests class >> calls [
	"The random calls of each selector of the backend protocol in the tests testSameAnswers..."

	^ 20000
]

{ #category : 'accessing' }
SimdUTFLibraryTests class >> defaultTimeLimit [
	"The random calls of a testSameAnswers... take a few seconds here, more on a slower machine"

	^ 60 seconds
]

{ #category : 'running' }
SimdUTFLibraryTests >> setUp [
	super setUp.
	minimumUnits := SimdUTFLibrary classVarNamed: #MinimumUnits.
	SimdUTFLibrary isAvailable ifFalse: [ self skip: 'no libSimdUTFFFI' ]
]

{ #category : 'running' }
SimdUTFLibraryTests >> tearDown [
	SimdUTFLibrary minimumUnits: minimumUnits.
	SimdUTF
		testHook: #backend value: nil;
		testHook: #pluginMissing value: nil;
		testHook: #fallbackMissing value: nil.
	super tearDown
]

{ #category : 'helpers' }
SimdUTFLibraryTests >> answer: x equals: y [
	"Objects by = and class, words by value, failures by their error code"

	(x isKindOf: SimdUTFFailure) ifTrue: [ ^ (y isKindOf: SimdUTFFailure) and: [ x ec = y ec ] ].
	^ x class == y class and: [ self units: x equal: y ]
]

{ #category : 'helpers' }
SimdUTFLibraryTests >> copyOf: destination source: source [
	"A copy, read-only as destination is; nil, the source or a Symbol unchanged"

	| copy |
	(destination isNil or: [ destination isSymbol or: [ destination == source ] ]) ifTrue: [ ^ destination ].
	copy := destination copy.
	destination isReadOnlyObject ifTrue: [ copy beReadOnlyObject ].
	^ copy
]

{ #category : 'helpers' }
SimdUTFLibraryTests >> destinationFor: source random: random [
	"nil, or a random destination: a ByteArray, ByteString or WideString, an instance of a subclass now and then; read-only one time in twenty, the source one time in thirty"

	| roll size destination |
	roll := random nextInteger: 30.
	roll <= 10 ifTrue: [ ^ nil ].
	roll = 30 ifTrue: [ ^ source ].
	size := random nextInteger: source basicSize * 4 + 8.
	roll := random nextInteger: 8.
	destination := roll <= 2
		ifTrue: [ ByteArray new: size withAll: 16r5A ]
		ifFalse: [
			roll <= 4
				ifTrue: [ ByteString new: size withAll: $Z ]
				ifFalse: [
					roll <= 6
						ifTrue: [ WideString new: size withAll: $Z ]
						ifFalse: [
							roll = 7
								ifTrue: [ SimdUTFTestBytes new: size withAll: 16r5A ]
								ifFalse: [ SimdUTFTestWideString new: size withAll: $Z ] ] ] ].
	(random nextInteger: 20) = 1 ifTrue: [ destination beReadOnlyObject ].
	^ destination
]

{ #category : 'helpers' }
SimdUTFLibraryTests >> flag: random from: values [
	"One of values, or now and then any byte"

	^ (random nextInteger: 12) = 1
		ifTrue: [ (random nextInteger: 256) - 1 ]
		ifFalse: [ values at: (random nextInteger: values size) ]
]

{ #category : 'helpers' }
SimdUTFLibraryTests >> index: random in: destination [
	destination ifNil: [ ^ 1 ].
	^ (random nextInteger: 6) = 1
		ifTrue: [ (random nextInteger: destination basicSize + 3) - 1 ]
		ifFalse: [ random nextInteger: (destination basicSize + 1 min: 4) ]
]

{ #category : 'helpers' }
SimdUTFLibraryTests >> arguments: aSelector random: random [
	"The arguments of a random call of aSelector of the backend protocol: a random source, range, flags or options, and destination"

	| source a b destination index |
	source := self sourceFor: random.
	a := random nextInteger: source basicSize + 1.
	b := a - 1 + (random nextInteger: source basicSize - a + 2) - 1.
	(random nextInteger: 25) = 1 ifTrue: [ a := a - 1 ].
	(random nextInteger: 25) = 1 ifTrue: [ b := b + 1 ].
	(random nextInteger: 40) = 1 ifTrue: [ a := b + 2 ].
	destination := self destinationFor: source random: random.
	index := self index: random in: destination.
	aSelector == #encode:from:to:flags:into:at: ifTrue: [
		^ { source. a. b. self flag: random from: #( 0 3 4 8 11 12 ). destination. index } ].
	aSelector == #decode:from:to:flags:wideStringClass:into:at: ifTrue: [
		^ {
			source. a. b. self flag: random from: #( 0 3 4 8 11 12 16 32 24 35 20 40 48 ).
			{ WideString. WideString. WideString. SimdUTFTestWideString. ByteString } at: (random nextInteger: 5).
			destination. index } ].
	aSelector == #measure:from:to:flags: ifTrue: [
		^ { source. a. b. self flag: random from: #( 0 3 4 8 11 12 64 67 68 72 75 76 128 ) } ].
	aSelector == #validate:from:to:flags: ifTrue: [
		^ { source. a. b. self flag: random from: #( 0 2 3 4 64 ) } ].
	aSelector == #base64Encode:from:to:options:lineLength:lineEnd:into:at: ifTrue: [
		^ {
			source. a. b. self flag: random from: #( 0 1 2 3 ). self flag: random from: #( 0 0 4 8 76 6 ).
			self flag: random from: #( 0 1 2 ). destination. index } ].
	^ { source. a. b. self flag: random from: #( 0 1 8 ). self flag: random from: #( 0 1 ). destination. index }
]

{ #category : 'helpers' }
SimdUTFLibraryTests >> sourceFor: random [
	"A random source: valid or broken UTF-8, UTF-16, base64 (in a ByteArray or a ByteString), random bytes, Latin-1 or wide strings with invalid code points, a Symbol, an instance of a subclass"

	| roll string bytes |
	roll := random nextInteger: 11.
	string := SimdUTFTestData
		string: (SimdUTFTestData kinds at: (random nextInteger: 5))
		size: (random nextInteger: 40) - 1
		random: random.
	roll = 7 ifTrue: [ ^ string ].
	roll = 8 ifTrue: [
		string isWideString ifFalse: [ ^ string ].
		(random nextInteger: 3) = 1 ifTrue: [
			string
				basicAt: (random nextInteger: string size)
				put: (#( 16rD800 16rDFFF 16r110000 16r3FFFFFFF 16rFFFFFFFF ) at: (random nextInteger: 5)) ].
		^ string ].
	roll = 9 ifTrue: [ ^ #( #abc #'é€' #'' #QUJD ) at: (random nextInteger: 4) ].
	roll = 10 ifTrue: [
		^ string isWideString
			ifTrue: [ (SimdUTFTestWideString new: string size) replaceFrom: 1 to: string size with: string startingAt: 1; yourself ]
			ifFalse: [ (SimdUTFTestBytes new: string size) replaceFrom: 1 to: string size with: string asByteArray startingAt: 1; yourself ] ].
	roll = 6 ifTrue: [
		^ ZnBase64Encoder new encode: (SimdUTFTestData bytes: (random nextInteger: 30) random: random) ].
	bytes := roll caseOf: {
		[ 1 ] -> [ string utf8Encoded ].
		[ 2 ] -> [ (ZnUTF16Encoder new beLittleEndian; yourself) encodeString: string ].
		[ 3 ] -> [ (ZnUTF16Encoder new beBigEndian; yourself) encodeString: string ].
		[ 4 ] -> [ (ZnBase64Encoder new breakLinesAt: 8; encode: string utf8Encoded) asByteArray ].
		[ 5 ] -> [ SimdUTFTestData bytes: (random nextInteger: 40) - 1 random: random ] }
		otherwise: [ string utf8Encoded ].
	"break one byte now and then"
	(bytes notEmpty and: [ (random nextInteger: 3) = 1 ]) ifTrue: [
		bytes
			at: (random nextInteger: bytes size)
			put: (#( 16r80 16rC0 16rED 16rF4 16rFF 16rD8 16rDC 61 42 32 0 ) at: (random nextInteger: 11)) ].
	^ bytes
]

{ #category : 'helpers' }
SimdUTFLibraryTests >> printed: anObject [
	"A printString that cannot fail (a WideString of invalid code points cannot be printed)"

	^ [ anObject printString ] on: Error do: [ :error | anObject class name , ' (unprintable)' ]
]

{ #category : 'helpers' }
SimdUTFLibraryTests >> units: x equal: y [
	"Whether x and y have the same class, size and units (byte or word values), or are equal"

	(x isString or: [ x isKindOf: ByteArray ]) ifFalse: [ ^ x = y ].
	^ x class == y class
		and: [ x basicSize = y basicSize
		and: [ (1 to: x basicSize) allSatisfy: [ :k | (x basicAt: k) = (y basicAt: k) ] ] ]
]

{ #category : 'helpers' }
SimdUTFLibraryTests >> wide: codePoints [
	"A WideString of the code points, whatever they are"

	| s |
	s := WideString new: codePoints size.
	codePoints withIndexDo: [ :each :index | s basicAt: index put: each ].
	^ s
]

{ #category : 'tests' }
SimdUTFLibraryTests >> testAnswersOfTheLibrary [
	"The status words of status 0 (the failures of the primitive) are failures; the library refuses NULL addresses itself"

	| library |
	library := SimdUTFLibrary uniqueInstance.
	self assert: (library answer: -4) ec equals: #'bad argument'.
	self assert: (library answer: -8) ec equals: #'bad index'.
	self assert: (library answer: -4114) equals: -4114.
	self assert: (library answer: 0) equals: 0.
	self assert: (library answer: 7) equals: 7.
	self
		assert: (library primEncode: ExternalAddress null words: 0 units: 1 start0: 0 stop0: 1 flags: 0 dst: ExternalAddress null dstUnits: 0 at0: 0)
		equals: -4.
	self
		assert: (library primMeasure: ExternalAddress null words: 0 units: 0 start0: 0 stop0: 0 flags: 0)
		equals: 0
]

{ #category : 'tests' }
SimdUTFLibraryTests >> testBase64EncodedSize [
	"su_ffi_base64_encoded_size is the formula that base64Encode: uses to size its result"

	| library |
	library := SimdUTFLibrary uniqueInstance.
	#( 0 1 2 3 4 5 6 7 56 57 58 59 100 1000 1048577 ) do: [ :n |
		0 to: 3 do: [ :options |
			#( 0 4 8 76 1073741820 ) do: [ :lineLength |
				0 to: 2 do: [ :lineEnd |
					self
						assert: (library primBase64EncodedSize: n options: options lineLength: lineLength lineEnd: lineEnd)
						equals: (SimdUTFSmalltalk base64SizeOf: n options: options lineLength: lineLength lineEnd: lineEnd) ] ] ] ].
	self assert: (library primBase64EncodedSize: -1 options: 0 lineLength: 0 lineEnd: 0) equals: -4.
	self assert: (library primBase64EncodedSize: 3 options: 4 lineLength: 0 lineEnd: 0) equals: -4.
	self assert: (library primBase64EncodedSize: 3 options: 0 lineLength: 6 lineEnd: 0) equals: -4.
	self assert: (library primBase64EncodedSize: 3 options: 0 lineLength: 0 lineEnd: 3) equals: -4.
	self assert: (library primBase64EncodedSize: (1 bitShift: 63) - 1 options: 0 lineLength: 0 lineEnd: 0) equals: -4
]

{ #category : 'tests' }
SimdUTFLibraryTests >> testCompiledCodeRefused [
	"A CompiledMethod is a byte object whose bytes start with its header and literals: never a source, never a destination, never copied"

	| method bytecodes |
	method := Object >> #printString.
	bytecodes := (method initialPC to: method endPC) collect: [ :k | method at: k ].
	{
		[ SimdUTFLibrary decode: method from: 1 to: 2 flags: 0 wideStringClass: WideString into: nil at: 1 ].
		[ SimdUTFLibrary validate: method from: 1 to: 2 flags: 64 ].
		[ SimdUTFLibrary base64Encode: method from: 1 to: 2 options: 0 lineLength: 0 lineEnd: 0 into: nil at: 1 ].
		[ SimdUTFLibrary encode: 'ab' from: 1 to: 2 flags: 0 into: method at: 1 ].
		[ SimdUTFLibrary decode: #[97] from: 1 to: 1 flags: 0 wideStringClass: WideString into: method at: method initialPC ].
		[ SimdUTFLibrary base64Decode: 'QUJD' from: 1 to: 4 options: 0 lastChunk: 0 into: method at: 1 ].
		[ SimdUTFLibrary base64Encode: #[1 2 3] from: 1 to: 3 options: 0 lineLength: 0 lineEnd: 0 into: method at: method initialPC ] }
			do: [ :each | self assert: each value ec equals: #'bad argument' ].
	self assert: ((method initialPC to: method endPC) collect: [ :k | method at: k ]) equals: bytecodes.
	self deny: method isPinnedInMemory.
	self assert: method simdUTFFFIEncoding isNil.
	self assert: method simdUTFPassableCopy isNil
]

{ #category : 'tests' }
SimdUTFLibraryTests >> testDecodeWideStringClass [
	"The class argument makes the wide results, SU_F_WIDE included; SU_F_LATIN1 makes a ByteString, or answers NOT_LATIN1; the sizing call is a legal DECODED measure whatever the flags"

	| wide |
	wide := SimdUTFLibrary decode: #[97 226 130 172] from: 1 to: 4 flags: 0 wideStringClass: SimdUTFTestWideString into: nil at: 1.
	self assert: wide class equals: SimdUTFTestWideString.
	self assert: ((1 to: wide size) collect: [ :k | wide basicAt: k ]) asArray equals: #( 97 16r20AC ).
	wide := SimdUTFLibrary decode: #[97 98] from: 1 to: 2 flags: 16 wideStringClass: SimdUTFTestWideString into: nil at: 1.
	self assert: wide class equals: SimdUTFTestWideString.
	self assert: ((1 to: wide size) collect: [ :k | wide basicAt: k ]) asArray equals: #( 97 98 ).
	self assert: (SimdUTFLibrary decode: #[97 98] from: 1 to: 2 flags: 0 wideStringClass: SimdUTFTestWideString into: nil at: 1) class equals: ByteString.
	self assert: (SimdUTFLibrary decode: #[97 195 169] from: 1 to: 3 flags: 32 wideStringClass: WideString into: nil at: 1) equals: 'aé'.
	self
		assert: (SimdUTFLibrary decode: #[97 196 128] from: 1 to: 3 flags: 32 wideStringClass: WideString into: nil at: 1)
		equals: (SimdUTFSmalltalk errorWord: 1002 at: 2).
	self
		assert: (SimdUTFLibrary decode: #[97 0 16rAC 16r20] from: 1 to: 4 flags: 3 + 32 wideStringClass: WideString into: nil at: 1)
		equals: (SimdUTFSmalltalk errorWord: 1002 at: 3).
	wide := SimdUTFLibrary decode: #[16rFF 16rFE 97 0] from: 1 to: 4 flags: 3 + 8 + 16 wideStringClass: SimdUTFTestWideString into: nil at: 1.
	self assert: wide class equals: SimdUTFTestWideString.
	self assert: ((1 to: wide size) collect: [ :k | wide basicAt: k ]) asArray equals: #( 97 ).
	"validity before NOT_LATIN1, and before anything is made"
	self
		assert: (SimdUTFLibrary decode: #[196 128 16rFF] from: 1 to: 3 flags: 32 wideStringClass: WideString into: nil at: 1)
		equals: (SimdUTFSmalltalk errorWord: 1 at: 3).
	{ BoxedFloat64. ByteString. WideString class. #( 1 2 3 ). nil } do: [ :each |
		self
			assert: (SimdUTFLibrary decode: #[97] from: 1 to: 1 flags: 0 wideStringClass: each into: nil at: 1) ec
			equals: #'bad argument' ]
]

{ #category : 'tests' }
SimdUTFLibraryTests >> testLibraryPath [
	"libraryPath: takes effect at once: the callouts made so far are reset (made again for the new name at their next call), the availability is asked again, and SimdUTF probes the library again.  (A path where no library is cannot be tested here: the functions of the library loaded already are found in the process)"

	| saved path callout |
	saved := SimdUTFLibrary libraryPath.
	path := SimdUTFLibrary uniqueInstance libraryName.
	SimdUTF testHook: #pluginMissing value: true.
	self assert: SimdUTF backend equals: #ffi.
	self assert: (SimdUTF classVarNamed: #LibraryProbed).
	self assert: SimdUTFLibrary uniqueInstance primProtocol equals: 1.
	callout := SimdUTFLibrary >> #primProtocol.
	[
		SimdUTFLibrary libraryPath: path.
		self assert: SimdUTFLibrary libraryPath equals: path.
		self assert: SimdUTFLibrary uniqueInstance libraryName equals: path.
		self deny: (SimdUTFLibrary >> #primProtocol) identicalTo: callout.
		self assert: (SimdUTFLibrary classVarNamed: #Availability) isNil.
		self deny: (SimdUTF classVarNamed: #LibraryProbed).
		self assert: SimdUTFLibrary isAvailable.
		self assert: SimdUTF backend equals: #ffi.
		self assert: (SimdUTF utf8Encode: (String new: 100 withAll: $é)) size equals: 200 ]
			ensure: [ SimdUTFLibrary libraryPath: saved ].
	self assert: SimdUTFLibrary libraryPath equals: saved.
	self assert: SimdUTFLibrary isAvailable.
	self assert: (SimdUTFLibrary encode: 'é' from: 1 to: 1 flags: 0 into: nil at: 1) equals: #[195 169]
]

{ #category : 'tests' }
SimdUTFLibraryTests >> testMinimumUnits [
	"Without the plugin, SimdUTF gives the library the sources of at least its minimumUnits units, the rest to SimdUTFSmalltalk"

	SimdUTF testHook: #pluginMissing value: true.
	self assert: SimdUTF backend equals: #ffi.
	SimdUTFLibrary minimumUnits: nil.
	self assert: SimdUTFLibrary minimumUnits equals: 64.
	self assert: (SimdUTF backendFor: 63) equals: SimdUTFSmalltalk.
	self assert: (SimdUTF backendFor: 64) equals: SimdUTFLibrary.
	SimdUTFLibrary minimumUnits: 3.
	self assert: (SimdUTF backendFor: 2) equals: SimdUTFSmalltalk.
	self assert: (SimdUTF backendFor: 3) equals: SimdUTFLibrary.
	self assert: (SimdUTF utf8Encode: 'aé€') equals: #[97 195 169 226 130 172].
	self assert: SimdUTF implementationName equals: SimdUTFLibrary implementationName.
	self assert: SimdUTF simdutfVersion equals: '9.4.0'.
	self assert: SimdUTF forcedImplementation equals: (SimdUTFLibrary forcedImplementation ifEmpty: [ nil ]).
	SimdUTF testHook: #fallbackMissing value: true.
	self assert: (SimdUTF backendFor: 1000) equals: SimdUTFSmalltalk.
	self assert: SimdUTF backend equals: #smalltalk.
	self assert: SimdUTF implementationName equals: 'smalltalk'
]

{ #category : 'tests' }
SimdUTFLibraryTests >> testNotFoundTakesTheLibrary [
	"On a VM without the plugin, its primitives fail with #'not found'; SimdUTF then forgets its choice and takes the library"

	| big |
	SimdUTF pluginAvailable ifTrue: [ ^ self skip: 'the VM has the SimdUTFPlugin' ].
	self assert: SimdUTFPrimitives primInfo isNil.
	self assert: (SimdUTFPrimitives encode: 'a' from: 1 to: 1 flags: 0 into: nil at: 1) isNotFound.
	SimdUTF resetBackend.
	self assert: SimdUTF backend equals: #ffi.
	self assert: SimdUTF implementationName equals: SimdUTFLibrary implementationName.
	"as if the plugin had been there when the choice was made"
	SimdUTF classVarNamed: #Primary put: SimdUTFPrimitives.
	big := String new: 1000 withAll: $é.
	self assert: (SimdUTF utf8Encode: big) size equals: 2000.
	self assert: (SimdUTF classVarNamed: #Primary) isNil.
	self assert: (SimdUTF classVarNamed: #Library) equals: SimdUTFLibrary.
	self assert: (SimdUTF utf8Decode: (SimdUTF utf8Encode: big)) equals: big
]

{ #category : 'tests' }
SimdUTFLibraryTests >> testPassableCopies [
	"What the library reads in place, and the copies of the rest: Symbols and instances of subclasses"

	| wideSymbol |
	wideSymbol := (String with: $a with: (Character value: 16r20AC)) asSymbol.
	self assert: wideSymbol class equals: WideSymbol.
	self assert: 'abc' simdUTFFFIEncoding equals: 0.
	self assert: #[1 2] simdUTFFFIEncoding equals: 0.
	self assert: 'abc' asWideString simdUTFFFIEncoding equals: 1.
	{ #abc. wideSymbol. SimdUTFTestBytes new: 2. SimdUTFTestWideString new: 2. Object new. #( 1 2 ). 42 } do: [ :each |
		self assert: each simdUTFFFIEncoding isNil ].
	self assert: #abc simdUTFPassableCopy class equals: ByteString.
	self assert: wideSymbol simdUTFPassableCopy class equals: WideString.
	self assert: wideSymbol simdUTFPassableCopy equals: wideSymbol asString.
	self assert: (SimdUTFTestBytes new: 2) simdUTFPassableCopy class equals: ByteArray.
	self assert: (SimdUTFTestWideString new: 2) simdUTFPassableCopy class equals: WideString.
	self assert: Object new simdUTFPassableCopy isNil.
	self assert: (SimdUTFLibrary encode: #abc from: 1 to: 3 flags: 0 into: nil at: 1) equals: #[97 98 99].
	self assert: (SimdUTFLibrary encode: wideSymbol from: 1 to: 2 flags: 0 into: nil at: 1) equals: #[97 226 130 172].
	self assert: (SimdUTFLibrary measure: wideSymbol from: 1 to: 2 flags: 3) equals: 4.
	self assert: (SimdUTFLibrary validate: wideSymbol from: 1 to: 2 flags: 64) equals: (SimdUTFSmalltalk errorWord: 5 at: 2).
	self assert: (SimdUTFLibrary decode: #abc from: 1 to: 3 flags: 0 wideStringClass: WideString into: nil at: 1) equals: 'abc'.
	self assert: (SimdUTFLibrary base64Decode: #QUJD from: 1 to: 4 options: 0 lastChunk: 1 into: nil at: 1) equals: #[65 66 67].
	self assert: (SimdUTFLibrary base64Encode: #abc from: 1 to: 3 options: 0 lineLength: 0 lineEnd: 0 into: nil at: 1) equals: 'YWJj'.
	self deny: #abc isPinnedInMemory.
	self deny: wideSymbol isPinnedInMemory
]

{ #category : 'tests' }
SimdUTFLibraryTests >> testPinnedWhileAnotherProcessUsesIt [
	"Two processes of one priority use the address of one object, each yielding inside its bracket (as a preemption does: processPreemptionYields): the object stays pinned for as long as either one holds the address, and is unpinned at the end"

	| shared library inside done log |
	shared := String new: 100 withAll: $a.
	library := SimdUTFLibrary uniqueInstance.
	inside := OrderedCollection new.
	log := OrderedCollection new.
	done := Semaphore new.
	#( #a #b ) do: [ :name |
		[
			[ library with: shared address: [ :address |
				log add: name.
				Processor yield.
				inside add: shared isPinnedInMemory.
				Processor yield.
				inside add: (PointerUtils oopForObject: shared) = address.
				log add: name ] ]
					ensure: [ done signal ] ] forkAt: Processor activePriority - 1 ].
	done wait; wait.
	self assert: log asArray equals: #( #a #a #b #b ).
	self assert: inside asArray equals: #( true true true true ).
	self deny: shared isPinnedInMemory
]

{ #category : 'tests' }
SimdUTFLibraryTests >> testExternalAddressDestination [
	"An ExternalAddress is a ByteArray: written into its own 8 bytes, as by the plugin, never through the address it holds"

	| memory destination source before |
	source := String new: 100 withAll: $z.
	memory := ExternalAddress allocate: 16.
	[
		1 to: 16 do: [ :k | memory byteAt: k put: 0 ].
		destination := memory copy.
		before := (1 to: 8) collect: [ :k | destination basicAt: k ].
		self assert: (SimdUTFLibrary encode: source from: 1 to: 4 flags: 0 into: destination at: 1) equals: 4.
		self assert: ((1 to: 8) collect: [ :k | destination basicAt: k ]) equals: #( 122 122 122 122 ) , (before copyFrom: 5 to: 8).
		self assert: ((1 to: 16) collect: [ :k | memory byteAt: k ]) equals: (Array new: 16 withAll: 0).
		destination := memory copy.
		self assert: (SimdUTFSmalltalk encode: source from: 1 to: 4 flags: 0 into: destination at: 1) equals: 4.
		self assert: ((1 to: 4) collect: [ :k | destination basicAt: k ]) equals: #( 122 122 122 122 ).
		self assert: ((1 to: 16) collect: [ :k | memory byteAt: k ]) equals: (Array new: 16 withAll: 0).
		destination := memory copy.
		self
			assert: (SimdUTFLibrary decode: 'abcdef' asByteArray from: 1 to: 6 flags: 0 wideStringClass: WideString into: destination at: 2)
			equals: 6.
		self assert: ((2 to: 7) collect: [ :k | destination basicAt: k ]) equals: 'abcdef' asByteArray asArray.
		self assert: ((1 to: 16) collect: [ :k | memory byteAt: k ]) equals: (Array new: 16 withAll: 0) ]
		ensure: [ memory free ]
]

{ #category : 'tests' }
SimdUTFLibraryTests >> testLatin1OfWideTextMakesNoResult [
	"SU_F_LATIN1 and a character beyond U+00FF: ERROR 1002 at its position, as the primitive, decoded into an empty ByteString (no result of the size of the text)"

	| bytes |
	bytes := (String new: 200000 withAll: $a) utf8Encoded , '€' utf8Encoded , (String new: 10 withAll: $b) utf8Encoded.
	self
		assert: (SimdUTFLibrary decode: bytes from: 1 to: bytes size flags: 32 wideStringClass: WideString into: nil at: 1)
		equals: (SimdUTFSmalltalk errorWord: 1002 at: 200001).
	self
		assert: (SimdUTFLibrary decode: bytes from: 1 to: bytes size flags: 32 wideStringClass: WideString into: nil at: 1)
		equals: (SimdUTFSmalltalk decode: bytes from: 1 to: bytes size flags: 32 wideStringClass: WideString into: nil at: 1).
	self assert: (SimdUTFLibrary decode: bytes from: 1 to: 200000 flags: 32 wideStringClass: WideString into: nil at: 1) size equals: 200000.
	"invalid UTF-8 after the wide character: the validity error comes first"
	bytes := bytes , #[16rFF].
	self
		assert: (SimdUTFLibrary decode: bytes from: 1 to: bytes size flags: 32 wideStringClass: WideString into: nil at: 1)
		equals: (SimdUTFSmalltalk errorWord: 1 at: bytes size).
	SimdUTFLibrary minimumUnits: 1.
	SimdUTF testHook: #pluginMissing value: true.
	self should: [ SimdUTF utf8DecodeLatin1: '€a' utf8Encoded ] raise: SimdUTFInvalidCharacter
]

{ #category : 'tests' }
SimdUTFLibraryTests >> testKindsOnlyThePrimitiveTakes [
	"The library takes the kinds that simdUTFUnits names, as SimdUTFSmalltalk: #'bad argument' for any other byte or word object, which the primitive takes (docs/SimdUTF.md, Backends)"

	self assert: (SimdUTFLibrary encode: (WordArray with: 65) from: 1 to: 1 flags: 0 into: nil at: 1) ec equals: #'bad argument'.
	self assert: (SimdUTFLibrary validate: (2 raisedTo: 70) from: 1 to: 9 flags: 64) ec equals: #'bad argument'.
	self
		assert: (SimdUTFLibrary decode: #[97 98] from: 1 to: 2 flags: 0 wideStringClass: WideString into: (WordArray new: 4) at: 1) ec
		equals: #'bad argument'
]

{ #category : 'tests' }
SimdUTFLibraryTests >> testPinStateRestored [
	"Sources and destinations are pinned for a call only: an object pinned before stays pinned, the others are unpinned, whatever the call answers"

	#( false true ) do: [ :pinned |
		| source bytes wide b64 text objects answers |
		source := 'héllo wörld' copy.
		bytes := ByteArray new: 32.
		wide := WideString new: 16.
		b64 := 'aGVsbG8=' copy.
		text := ByteString new: 12.
		objects := { source. bytes. wide. b64. text }.
		pinned ifTrue: [ objects do: [ :each | each pinInMemory ] ].
		answers := {
			SimdUTFLibrary encode: source from: 1 to: source size flags: 0 into: bytes at: 1.
			SimdUTFLibrary encode: source from: 1 to: source size flags: 0 into: nil at: 1.
			SimdUTFLibrary encode: source from: 1 to: source size flags: 0 into: bytes at: 30.
			SimdUTFLibrary measure: source from: 1 to: source size flags: 0.
			SimdUTFLibrary validate: source from: 1 to: source size flags: 64.
			SimdUTFLibrary decode: bytes from: 1 to: 13 flags: 0 wideStringClass: WideString into: wide at: 1.
			SimdUTFLibrary decode: bytes from: 1 to: 13 flags: 0 wideStringClass: WideString into: nil at: 1.
			SimdUTFLibrary decode: bytes from: 1 to: 2 flags: 0 wideStringClass: WideString into: wide at: 1.
			SimdUTFLibrary base64Encode: bytes from: 1 to: 5 options: 0 lineLength: 0 lineEnd: 0 into: wide at: 1.
			SimdUTFLibrary base64Encode: bytes from: 1 to: 5 options: 0 lineLength: 0 lineEnd: 0 into: text at: 1.
			SimdUTFLibrary base64Decode: b64 from: 1 to: b64 size options: 0 lastChunk: 1 into: bytes at: 1.
			SimdUTFLibrary base64Decode: b64 from: 1 to: b64 size options: 0 lastChunk: 1 into: nil at: 1.
			SimdUTFLibrary base64Decode: source from: 1 to: source size options: 0 lastChunk: 1 into: nil at: 1 }.
		self assert: (answers at: 1) equals: 13.
		self assert: (answers at: 3) equals: (SimdUTFSmalltalk tooLarge: 13).
		self assert: (answers at: 5) equals: (SimdUTFSmalltalk errorWord: 5 at: 2).
		self assert: (answers at: 7) equals: source.
		self assert: (answers at: 6) equals: 11.
		self assert: (answers at: 8) equals: (SimdUTFSmalltalk errorWord: 2 at: 2).
		self assert: (answers at: 9) ec equals: #'bad argument'.
		self assert: (answers at: 10) equals: 8.
		self assert: (answers at: 11) equals: 5.
		self assert: (answers at: 12) equals: 'hello' asByteArray.
		self assert: (answers at: 13) equals: (SimdUTFSmalltalk errorWord: 7 at: 2).
		objects do: [ :each | self assert: each isPinnedInMemory equals: pinned ].
		pinned ifTrue: [ objects do: [ :each | each unpinInMemory ] ] ]
]

{ #category : 'tests' }
SimdUTFLibraryTests >> testReadOnlyDestination [
	"The library cannot see the read-only bit, so it is checked first: #'no modification', and the destination unchanged"

	| literal wide symbol |
	literal := #[0 0 0 0].
	self assert: (SimdUTFLibrary encode: 'ab' from: 1 to: 2 flags: 0 into: literal at: 1) ec equals: #'no modification'.
	self assert: (SimdUTFLibrary base64Decode: 'QUJD' from: 1 to: 4 options: 0 lastChunk: 0 into: literal at: 1) ec equals: #'no modification'.
	self assert: literal equals: #[0 0 0 0].
	wide := WideString new: 4.
	wide beReadOnlyObject.
	self assert: (SimdUTFLibrary decode: #[226 130 172] from: 1 to: 3 flags: 0 wideStringClass: WideString into: wide at: 1) ec equals: #'no modification'.
	self assert: ((1 to: 4) allSatisfy: [ :k | (wide basicAt: k) = 0 ]).
	symbol := #abcd.
	self assert: (SimdUTFLibrary decode: #[97] from: 1 to: 1 flags: 0 wideStringClass: WideString into: symbol at: 1) ec equals: #'no modification'.
	self assert: symbol equals: #abcd.
	{ literal. wide. symbol } do: [ :each | self deny: each isPinnedInMemory ]
]

{ #category : 'tests' }
SimdUTFLibraryTests >> testResultsUnpinned [
	"Every result is made pinned for the call that writes it, and answered unpinned"

	| results source |
	results := {
		SimdUTFLibrary encode: 'hé€' from: 1 to: 3 flags: 0 into: nil at: 1.
		SimdUTFLibrary encode: (self wide: #( 104 16r20AC 16r1F600 )) from: 1 to: 3 flags: 4 + 8 into: nil at: 1.
		SimdUTFLibrary encode: 'abc' from: 2 to: 1 flags: 0 into: nil at: 1.
		SimdUTFLibrary decode: #[104 195 169] from: 1 to: 3 flags: 0 wideStringClass: WideString into: nil at: 1.
		SimdUTFLibrary decode: #[104 226 130 172] from: 1 to: 4 flags: 0 wideStringClass: WideString into: nil at: 1.
		SimdUTFLibrary decode: #[104 105] from: 1 to: 2 flags: 16 wideStringClass: WideString into: nil at: 1.
		SimdUTFLibrary decode: #[104 0 105 0] from: 1 to: 4 flags: 3 + 32 wideStringClass: WideString into: nil at: 1.
		SimdUTFLibrary decode: #[] from: 1 to: 0 flags: 0 wideStringClass: WideString into: nil at: 1.
		SimdUTFLibrary base64Encode: #[1 2 3 4 5] from: 1 to: 5 options: 0 lineLength: 4 lineEnd: 2 into: nil at: 1.
		SimdUTFLibrary base64Decode: 'AQID BAU=' from: 1 to: 9 options: 0 lastChunk: 1 into: nil at: 1 }.
	self
		assert: results asArray
		equals: {
			#[104 195 169 226 130 172].
			#[16rFE 16rFF 0 104 16r20 16rAC 16rD8 16r3D 16rDE 0].
			#[].
			'hé'.
			(self wide: #( 104 16r20AC )).
			'hi' asWideString.
			'hi'.
			''.
			'AQID' , String crlf , 'BAU=' , String crlf.
			#[1 2 3 4 5] }.
	self
		assert: (results collect: [ :each | each class ]) asArray
		equals: { ByteArray. ByteArray. ByteArray. ByteString. WideString. WideString. ByteString. ByteString. ByteString. ByteArray }.
	results do: [ :each | self deny: each isPinnedInMemory ].
	"the answers that follow a result made for nothing: NOT_LATIN1 found by the decode, an invalid base64"
	source := #[104 226 130 172] copy.
	self
		assert: (SimdUTFLibrary decode: source from: 1 to: 4 flags: 32 wideStringClass: WideString into: nil at: 1)
		equals: (SimdUTFSmalltalk errorWord: 1002 at: 2).
	self deny: source isPinnedInMemory.
	source := 'QU*D' copy.
	self
		assert: (SimdUTFLibrary base64Decode: source from: 1 to: 4 options: 0 lastChunk: 1 into: nil at: 1)
		equals: (SimdUTFSmalltalk errorWord: 7 at: 3).
	self deny: source isPinnedInMemory
]

{ #category : 'helpers' }
SimdUTFLibraryTests >> compare: aSelector [
	"Random calls of aSelector of the backend protocol: the library answers what SimdUTFSmalltalk answers, and what the plugin answers when the VM has it (objects by = and class, words by value, failures by their error code), and leaves the same destinations where both answered a count; nothing stays pinned"

	| backends random mismatches pinned |
	backends := SimdUTF pluginAvailable
		ifTrue: [ { SimdUTFSmalltalk. SimdUTFPrimitives } ]
		ifFalse: [ { SimdUTFSmalltalk } ].
	random := Random seed: 20261116 + aSelector size.
	mismatches := OrderedCollection new.
	pinned := 0.
	self class calls timesRepeat: [
		| arguments source destination at mine ffi |
		arguments := self arguments: aSelector random: random.
		source := arguments first.
		at := aSelector numArgs >= 6
			ifTrue: [ arguments size - 1 ]
			ifFalse: [ 0 ].
		destination := at > 0 ifTrue: [ arguments at: at ].
		mine := arguments copy.
		at > 0 ifTrue: [ mine at: at put: (self copyOf: destination source: source) ].
		ffi := SimdUTFLibrary perform: aSelector withArguments: mine.
		(source isPinnedInMemory or: [ at > 0 and: [ (mine at: at) isPinnedInMemory ] ]) ifTrue: [ pinned := pinned + 1 ].
		backends do: [ :backend |
			| theirs answer |
			theirs := arguments copy.
			at > 0 ifTrue: [ theirs at: at put: (self copyOf: destination source: source) ].
			answer := backend perform: aSelector withArguments: theirs.
			((self answer: ffi equals: answer) and: [
				(at > 0 and: [ answer isInteger and: [ answer >= 0 and: [ destination notNil and: [ destination ~~ source ] ] ] ]) not
					or: [ self units: (mine at: at) equal: (theirs at: at) ] ])
						ifFalse: [
							mismatches size < 10 ifTrue: [
								mismatches add: aSelector , ' ' , (self printed: arguments) , ' -> ffi ' , (self printed: ffi) , ', '
									, backend name , ' ' , (self printed: answer) ] ] ] ].
	self assert: mismatches isEmpty description: [ mismatches asArray printString ].
	self assert: pinned equals: 0
]

{ #category : 'tests' }
SimdUTFLibraryTests >> testSameAnswersBase64Decode [
	self compare: #base64Decode:from:to:options:lastChunk:into:at:
]

{ #category : 'tests' }
SimdUTFLibraryTests >> testSameAnswersBase64Encode [
	self compare: #base64Encode:from:to:options:lineLength:lineEnd:into:at:
]

{ #category : 'tests' }
SimdUTFLibraryTests >> testSameAnswersDecode [
	self compare: #decode:from:to:flags:wideStringClass:into:at:
]

{ #category : 'tests' }
SimdUTFLibraryTests >> testSameAnswersEncode [
	self compare: #encode:from:to:flags:into:at:
]

{ #category : 'tests' }
SimdUTFLibraryTests >> testSameAnswersMeasure [
	self compare: #measure:from:to:flags:
]

{ #category : 'tests' }
SimdUTFLibraryTests >> testSameAnswersValidate [
	self compare: #validate:from:to:flags:
]

{ #category : 'tests' }
SimdUTFLibraryTests >> testSubclassesThroughACopy [
	"An instance of a subclass is read from a copy of its units, and written through one, which is copied back when the call succeeds"

	| bytes destination wide |
	bytes := (SimdUTFTestBytes new: 3) replaceFrom: 1 to: 3 with: #[97 195 169] startingAt: 1; yourself.
	self assert: (SimdUTFLibrary decode: bytes from: 1 to: 3 flags: 0 wideStringClass: WideString into: nil at: 1) equals: 'aé'.
	destination := SimdUTFTestBytes new: 5.
	self assert: (SimdUTFLibrary encode: 'aé' from: 1 to: 2 flags: 0 into: destination at: 2) equals: 3.
	self assert: destination asArray equals: #( 0 97 195 169 0 ).
	self assert: destination class equals: SimdUTFTestBytes.
	destination := SimdUTFTestBytes new: 3 withAll: 7.
	self assert: (SimdUTFLibrary encode: 'aé' from: 1 to: 2 flags: 0 into: destination at: 2) equals: (SimdUTFSmalltalk tooLarge: 3).
	self assert: (SimdUTFLibrary decode: #[16rC0 16r80] from: 1 to: 2 flags: 0 wideStringClass: WideString into: destination at: 1) equals: (SimdUTFSmalltalk errorWord: 4 at: 1).
	self assert: destination asArray equals: #( 7 7 7 ).
	wide := SimdUTFTestWideString new: 3.
	self assert: (SimdUTFLibrary decode: #[226 130 172 65] from: 1 to: 4 flags: 0 wideStringClass: WideString into: wide at: 2) equals: 2.
	self assert: ((1 to: 3) collect: [ :k | wide basicAt: k ]) asArray equals: #( 0 16r20AC 65 ).
	self assert: wide class equals: SimdUTFTestWideString.
	self assert: (SimdUTFLibrary encode: wide from: 2 to: 3 flags: 0 into: nil at: 1) equals: #[226 130 172 65].
	{ bytes. destination. wide } do: [ :each | self deny: each isPinnedInMemory ]
]

{ #category : 'tests' }
SimdUTFLibraryTests >> testTfPointerAddressLeftToSimdJSON [
	"SimdUTF-FFI passes addresses itself (PointerUtils oopForObject:): it defines no tfPointerAddress, so the one of SimdJSON-FFI on WideString keeps its package when both are loaded"

	| method |
	self deny: ('SimdUTF-FFI' asPackage methods anySatisfy: [ :each | each selector = #tfPointerAddress ]).
	method := WideString compiledMethodAt: #tfPointerAddress ifAbsent: [ nil ].
	(Smalltalk globals includesKey: #SimdJSONLibrary)
		ifTrue: [
			self assert: method notNil.
			self assert: method package name asString equals: 'SimdJSON-FFI' ]
		ifFalse: [ self assert: (method isNil or: [ method package name asString ~= 'SimdUTF-FFI' ]) ]
]

{ #category : 'tests' }
SimdUTFLibraryTests >> testYoungObjects [
	"Sources and destinations just made, which pinning copies to old space leaving a forwarder in their variables, are read and written in place"

	| source destination |
	source := (WideString new: 3) at: 1 put: $a; at: 2 put: (Character value: 16rE9); at: 3 put: (Character value: 16r20AC); yourself.
	self assert: (SimdUTFLibrary encode: source copy from: 1 to: 3 flags: 0 into: nil at: 1) equals: #[97 195 169 226 130 172].
	destination := ByteArray new: 8.
	self assert: (SimdUTFLibrary encode: source copy from: 1 to: 3 flags: 0 into: destination at: 2) equals: 6.
	self assert: destination equals: #[0 97 195 169 226 130 172 0].
	destination := WideString new: 4 withAll: $-.
	self
		assert: (SimdUTFLibrary decode: #[97 195 169 226 130 172] copy from: 1 to: 6 flags: 0 wideStringClass: WideString into: destination at: 2)
		equals: 3.
	self assert: destination equals: (source copyWithFirst: $-).
	self deny: destination isPinnedInMemory
]

{ #category : 'tests' }
SimdUTFLibraryTests >> testVersionAndNames [
	| forced |
	self assert: SimdUTFLibrary protocol equals: SimdUTF protocol.
	self assert: SimdUTFLibrary uniqueInstance primProtocol equals: SimdUTFLibrary protocol.
	self assert: SimdUTFLibrary simdutfVersion equals: '9.4.0'.
	self assert: SimdUTFLibrary implementationName notEmpty.
	self deny: SimdUTFLibrary implementationName equals: 'unsupported'.
	forced := OSEnvironment current at: 'SIMDUTF_FORCE_IMPLEMENTATION' ifAbsent: [ '' ].
	forced isEmpty
		ifTrue: [ self assert: SimdUTFLibrary forcedImplementation equals: '' ]
		ifFalse: [
			self assert: (SimdUTFLibrary forcedImplementation = forced
				or: [ SimdUTFLibrary forcedImplementation asByteArray = (SimdUTFTestData refusedNoteOf: forced) ]) ].
	SimdUTF pluginAvailable ifFalse: [ ^ self ].
	"the plugin and the library choose their kernel by the same rule"
	self assert: SimdUTFLibrary implementationName equals: (SimdUTF pluginInfo at: 4).
	self assert: SimdUTFLibrary forcedImplementation equals: ((SimdUTF pluginInfo at: 7) ifNil: [ '' ])
]
