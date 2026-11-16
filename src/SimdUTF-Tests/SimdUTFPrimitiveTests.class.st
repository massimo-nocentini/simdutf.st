"
I test SimdUTF: The raw contract of the primitives; skipped without the plugin.
"
Class {
	#name : 'SimdUTFPrimitiveTests',
	#superclass : 'TestCase',
	#category : 'SimdUTF-Tests-Tests',
	#package : 'SimdUTF-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
SimdUTFPrimitiveTests >> setUp [
	super setUp.
	SimdUTF pluginAvailable ifFalse: [ self skip: 'no SimdUTFPlugin' ]
]

{ #category : 'tests' }
SimdUTFPrimitiveTests >> testFailures [
	self assert: (SimdUTFPrimitives decode: #[97] from: 1 to: 1 flags: 0 wideStringClass: BoxedFloat64 into: nil at: 1) ec equals: #'bad argument'.
	self assert: (SimdUTFPrimitives decode: #[97] from: 1 to: 1 flags: 0 wideStringClass: #( 1 2 3 ) into: nil at: 1) ec equals: #'bad argument'.
	self assert: (SimdUTFPrimitives encode: (Object >> #printString) from: 1 to: 1 flags: 0 into: nil at: 1) ec equals: #'bad argument'.
	self assert: (SimdUTFPrimitives encode: 'a' from: 1 to: 1 flags: 0 into: (Object >> #printString) at: 1) ec equals: #'bad argument'.
	self assert: (SimdUTFPrimitives measure: 'abc' from: 1 to: 3 flags: 1 << 40) ec equals: #'bad argument'.
	self assert: (SimdUTFPrimitives validate: 'abc' from: 1 to: 3 flags: -64) ec equals: #'bad argument'
]

{ #category : 'tests' }
SimdUTFPrimitiveTests >> testForcedImplementation [
	| variable info |
	variable := OSEnvironment current at: 'SIMDUTF_FORCE_IMPLEMENTATION' ifAbsent: [ nil ].
	info := SimdUTFPrimitives primInfo.
	(variable isNil or: [ variable isEmpty ])
		ifTrue: [ self assert: (info at: 7) isNil ]
		ifFalse: [
			self assert: ((info at: 7) = variable or: [ (info at: 7) asByteArray = (SimdUTFTestData refusedNoteOf: variable) ]).
			(info at: 7) = variable ifTrue: [ self assert: (info at: 4) equals: variable ] ].
	self assert: SimdUTF forcedImplementation equals: (info at: 7)
]

{ #category : 'tests' }
SimdUTFPrimitiveTests >> testForwarders [
	"A forwarded argument fails the checks of the primitive; the VM follows it and runs the primitive again"

	| a b holder |
	a := 'abc' copy.
	b := 'xyé' copy.
	holder := Array with: a.
	a becomeForward: b.
	self assert: (SimdUTFPrimitives encode: (holder at: 1) from: 1 to: 3 flags: 0 into: nil at: 1) equals: #[120 121 195 169].
	a := ByteArray new: 4.
	b := ByteArray new: 4.
	holder := Array with: a.
	a becomeForward: b.
	self assert: (SimdUTFPrimitives encode: 'abc' from: 1 to: 3 flags: 0 into: (holder at: 1) at: 2) equals: 3.
	self assert: b equals: #[0 97 98 99]
]

{ #category : 'tests' }
SimdUTFPrimitiveTests >> testKindsOnlyThePrimitiveTakes [
	"The primitive takes any byte or word object; SimdUTFSmalltalk (and SimdUTFLibrary) take the kinds that simdUTFUnits names, and answer #'bad argument' for the others; the facade refuses them on every backend (docs/SimdUTF.md, Backends)"

	| words large |
	words := WordArray with: 65.
	large := 2 raisedTo: 70.
	self assert: (SimdUTFPrimitives encode: words from: 1 to: 1 flags: 0 into: nil at: 1) equals: #[65].
	self assert: (SimdUTFSmalltalk encode: words from: 1 to: 1 flags: 0 into: nil at: 1) ec equals: #'bad argument'.
	self assert: (SimdUTFPrimitives validate: large from: 1 to: 9 flags: 64) equals: 0.
	self assert: (SimdUTFSmalltalk validate: large from: 1 to: 9 flags: 64) ec equals: #'bad argument'.
	self
		assert: (SimdUTFPrimitives decode: #[97 98] from: 1 to: 2 flags: 0 wideStringClass: WideString into: (WordArray new: 4) at: 1)
		equals: 2.
	self
		assert: (SimdUTFSmalltalk decode: #[97 98] from: 1 to: 2 flags: 0 wideStringClass: WideString into: (WordArray new: 4) at: 1) ec
		equals: #'bad argument'.
	self should: [ SimdUTF utf8Encode: words ] raise: SimdUTFArgumentError.
	self should: [ SimdUTF isAscii: large ] raise: SimdUTFArgumentError.
	self should: [ SimdUTF utf8Decode: #[97 98] from: 1 to: 2 into: (WordArray new: 4) at: 1 ] raise: SimdUTFArgumentError
]

{ #category : 'tests' }
SimdUTFPrimitiveTests >> testInfo [
	| info |
	info := SimdUTFPrimitives primInfo.
	self assert: info size equals: 7.
	self assert: info first equals: 1.
	self assert: (info at: 2) equals: 'SimdUTFPlugin 1.0'.
	self assert: (info at: 3) equals: '9.4.0'.
	self assert: (#( 'icelake' 'haswell' 'westmere' 'arm64' 'fallback' ) includes: (info at: 4)).
	self assert: (#( 'native' 'emscripten' ) includes: (info at: 5)).
	self assert: ((info at: 6) includes: (info at: 4)).
	self deny: ((info at: 6) includes: 'unsupported').
	self assert: SimdUTF pluginInfo equals: info.
	self assert: SimdUTF implementationName equals: (info at: 4).
	self assert: SimdUTF simdutfVersion equals: '9.4.0'
]

{ #category : 'tests' }
SimdUTFPrimitiveTests >> testSymbolsAndWordArrays [
	| words |
	self assert: (SimdUTFPrimitives encode: #abc from: 1 to: 3 flags: 0 into: nil at: 1) equals: #[97 98 99].
	self assert: (SimdUTFPrimitives encode: #'é€' from: 1 to: 2 flags: 0 into: nil at: 1) equals: #[195 169 226 130 172].
	self assert: (SimdUTFPrimitives decode: #abc from: 2 to: 3 flags: 0 wideStringClass: WideString into: nil at: 1) equals: 'bc'.
	words := WordArray with: 97 with: 16r20AC with: 16r1F600.
	self assert: (SimdUTFPrimitives encode: words from: 1 to: 3 flags: 0 into: nil at: 1) equals: #[97 226 130 172 240 159 152 128].
	self assert: (SimdUTFPrimitives validate: words from: 1 to: 3 flags: 64) equals: (2 + (4 * 5) + (4096 * 2)) negated.
	self assert: (SimdUTFPrimitives validate: words from: 1 to: 3 flags: 2) equals: 0.
	self assert: (SimdUTFPrimitives decode: #[97 98] from: 1 to: 2 flags: 16 wideStringClass: WordArray into: nil at: 1) equals: (WordArray with: 97 with: 98)
]
