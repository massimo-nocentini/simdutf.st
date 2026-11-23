"
I test SimdUTF: `SimdUTFPrimitives` against `SimdUTFSmalltalk` on random calls; skipped without the plugin.
"
Class {
	#name : 'SimdUTFDifferentialTests',
	#superclass : 'TestCase',
	#instVars : [
		'source'
	],
	#category : 'SimdUTF-Tests-Tests',
	#package : 'SimdUTF-Tests',
	#tag : 'Tests'
}

{ #category : 'accessing' }
SimdUTFDifferentialTests class >> calls [
	"The random calls of each selector of the backend protocol"

	^ 20000
]

{ #category : 'accessing' }
SimdUTFDifferentialTests class >> defaultTimeLimit [
	"20,000 calls of a selector take a second or two natively, and up to ten times as long on the WebAssembly VMs"

	^ 120 seconds
]

{ #category : 'running' }
SimdUTFDifferentialTests >> setUp [
	super setUp.
	SimdUTF pluginAvailable ifFalse: [ self skip: 'no SimdUTFPlugin' ]
]

{ #category : 'helpers' }
SimdUTFDifferentialTests >> answer: x equals: y [
	"Objects by = and class, words by value, failures by their error code"

	(x isKindOf: SimdUTFFailure) ifTrue: [ ^ (y isKindOf: SimdUTFFailure) and: [ x ec = y ec ] ].
	^ x class == y class and: [ x = y ]
]

{ #category : 'helpers' }
SimdUTFDifferentialTests >> copyOf: destination [
	"A copy, read-only as destination is; nil, the source or a Symbol unchanged"

	| copy |
	(destination isNil or: [ destination isSymbol or: [ destination == source ] ]) ifTrue: [ ^ destination ].
	copy := destination copy.
	destination isReadOnlyObject ifTrue: [ copy beReadOnlyObject ].
	^ copy
]

{ #category : 'helpers' }
SimdUTFDifferentialTests >> destination: random [
	"nil, or a random ByteArray, ByteString or WideString (read-only one time in twenty, the source one time in thirty)"

	| roll size destination |
	roll := random nextInteger: 30.
	roll <= 10 ifTrue: [ ^ nil ].
	roll = 30 ifTrue: [ ^ source ].
	size := random nextInteger: source size * 4 + 8.
	destination := (random nextInteger: 3) = 1
		ifTrue: [ ByteArray new: size withAll: 16r5A ]
		ifFalse: [
			(random nextInteger: 2) = 1
				ifTrue: [ ByteString new: size withAll: $Z ]
				ifFalse: [ WideString new: size withAll: $Z ] ].
	(random nextInteger: 20) = 1 ifTrue: [ destination beReadOnlyObject ].
	^ destination
]

{ #category : 'helpers' }
SimdUTFDifferentialTests >> flag: random from: values [
	"One of values, or now and then any byte"

	^ (random nextInteger: 12) = 1
		ifTrue: [ (random nextInteger: 256) - 1 ]
		ifFalse: [ values at: (random nextInteger: values size) ]
]

{ #category : 'helpers' }
SimdUTFDifferentialTests >> index: random in: destination [
	destination ifNil: [ ^ 1 ].
	^ (random nextInteger: 6) = 1
		ifTrue: [ (random nextInteger: destination size + 3) - 1 ]
		ifFalse: [ random nextInteger: (destination size + 1 min: 4) ]
]

{ #category : 'helpers' }
SimdUTFDifferentialTests >> newSource: random [
	"A random source: valid or broken UTF-8, UTF-16, base64 (in a ByteArray or a ByteString), random bytes, Latin-1 or wide strings with invalid code points, a Symbol"

	| roll string bytes |
	roll := random nextInteger: 10.
	string := SimdUTFTestData
		string: (SimdUTFTestData kinds at: (random nextInteger: 5))
		size: (random nextInteger: 40) - 1
		random: random.
	bytes := roll caseOf: {
		[ 1 ] -> [ string utf8Encoded ].
		[ 2 ] -> [ (ZnUTF16Encoder new beLittleEndian; yourself) encodeString: string ].
		[ 3 ] -> [ (ZnUTF16Encoder new beBigEndian; yourself) encodeString: string ].
		[ 4 ] -> [ (ZnBase64Encoder new breakLinesAt: 8; encode: string utf8Encoded) asByteArray ].
		[ 5 ] -> [ SimdUTFTestData bytes: (random nextInteger: 40) - 1 random: random ].
		[ 6 ] -> [ ^ (ZnBase64Encoder new encode: (SimdUTFTestData bytes: (random nextInteger: 30) random: random)) ].
		[ 7 ] -> [ ^ string ].
		[ 8 ] -> [
			^ string isWideString
				ifTrue: [
					(random nextInteger: 3) = 1 ifTrue: [
						string basicAt: (random nextInteger: string size) put: (#( 16rD800 16rDFFF 16r110000 16r3FFFFFFF 16rFFFFFFFF ) at: (random nextInteger: 5)) ].
					string ]
				ifFalse: [ string ] ].
		[ 9 ] -> [ ^ #( #abc #'é€' #'' ) at: (random nextInteger: 3) ] }
		otherwise: [ string utf8Encoded ].
	"break one byte now and then"
	(bytes notEmpty and: [ (random nextInteger: 3) = 1 ]) ifTrue: [
		bytes at: (random nextInteger: bytes size) put: (#( 16r80 16rC0 16rED 16rF4 16rFF 16rD8 16rDC 61 42 32 0 ) at: (random nextInteger: 11)) ].
	^ bytes
]

{ #category : 'helpers' }
SimdUTFDifferentialTests >> range: random [
	"A random range of the source, out of range now and then"

	| a b |
	a := random nextInteger: source size + 1.
	b := a - 1 + (random nextInteger: source size - a + 2) - 1.
	(random nextInteger: 25) = 1 ifTrue: [ a := a - 1 ].
	(random nextInteger: 25) = 1 ifTrue: [ b := b + 1 ].
	(random nextInteger: 40) = 1 ifTrue: [ a := b + 2 ].
	^ a -> b
]

{ #category : 'helpers' }
SimdUTFDifferentialTests >> print: anObject [
	"The printString of anObject, or what it is when that fails (a WideString holding a word above 16r3FFFFFFF cannot print)"

	^ [ anObject printString ]
		on: Error
		do: [ :error | 'a ' , anObject class name , ' of size ' , anObject size printString , ' (' , error class name , ')' ]
]

{ #category : 'helpers' }
SimdUTFDifferentialTests >> run: aSelector with: argumentsBlock [
	"Compare the backends on random calls of aSelector, whose arguments argumentsBlock makes from a random source, range and destination.  The arguments are made once: each backend gets them with its own copy of the destination"

	| random mismatches |
	random := Random seed: aSelector hash.
	mismatches := OrderedCollection new.
	self class calls timesRepeat: [
		| range destination arguments plugin smalltalk d1 d2 |
		source := self newSource: random.
		range := self range: random.
		destination := self destination: random.
		d1 := self copyOf: destination.
		d2 := self copyOf: destination.
		arguments := argumentsBlock value: range value: d1 value: random.
		plugin := SimdUTFPrimitives perform: aSelector withArguments: arguments.
		smalltalk := SimdUTFSmalltalk
			perform: aSelector
			withArguments: (arguments collect: [ :each | each == d1 ifTrue: [ d2 ] ifFalse: [ each ] ]).
		((self answer: plugin equals: smalltalk) and: [
			 (plugin isInteger and: [ plugin >= 0 and: [ d1 notNil and: [ d1 ~~ source ] ] ]) not or: [ d1 = d2 ] ])
			ifFalse: [
				mismatches size < 10 ifTrue: [
					mismatches add: aSelector , ' ' , (arguments collect: [ :each | self print: each ]) printString , ' -> plugin '
						, (self print: plugin) , ', smalltalk ' , (self print: smalltalk) , ', destinations ' , (self print: d1) , ' '
						, (self print: d2) ] ] ].
	self assert: mismatches isEmpty description: [ mismatches asArray printString ]
]

{ #category : 'tests' }
SimdUTFDifferentialTests >> testBase64Decode [
	self
		run: #base64Decode:from:to:options:lastChunk:into:at:
		with: [ :range :destination :random |
			{ source. range key. range value. self flag: random from: #( 0 1 8 ). self flag: random from: #( 0 1 ).
			destination. self index: random in: destination } ]
]

{ #category : 'tests' }
SimdUTFDifferentialTests >> testBase64Encode [
	self
		run: #base64Encode:from:to:options:lineLength:lineEnd:into:at:
		with: [ :range :destination :random |
			{ source. range key. range value. self flag: random from: #( 0 1 2 3 ). self flag: random from: #( 0 0 4 8 76 6 ).
			self flag: random from: #( 0 1 2 ). destination. self index: random in: destination } ]
]

{ #category : 'tests' }
SimdUTFDifferentialTests >> testDecode [
	self
		run: #decode:from:to:flags:wideStringClass:into:at:
		with: [ :range :destination :random |
			{ source. range key. range value. self flag: random from: #( 0 3 4 8 11 12 16 32 24 35 20 40 48 ).
			(random nextInteger: 30) = 1 ifTrue: [ ByteString ] ifFalse: [ WideString ].
			destination. self index: random in: destination } ]
]

{ #category : 'tests' }
SimdUTFDifferentialTests >> testEncode [
	self
		run: #encode:from:to:flags:into:at:
		with: [ :range :destination :random |
			{ source. range key. range value. self flag: random from: #( 0 3 4 8 11 12 ).
			destination. self index: random in: destination } ]
]

{ #category : 'tests' }
SimdUTFDifferentialTests >> testMeasure [
	self
		run: #measure:from:to:flags:
		with: [ :range :destination :random |
			{ source. range key. range value. self flag: random from: #( 0 3 4 8 11 12 64 67 68 72 75 76 128 ) } ]
]

{ #category : 'tests' }
SimdUTFDifferentialTests >> testValidate [
	self
		run: #validate:from:to:flags:
		with: [ :range :destination :random |
			{ source. range key. range value. self flag: random from: #( 0 2 3 4 64 ) } ]
]
