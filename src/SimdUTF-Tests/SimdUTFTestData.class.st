"
I make the inputs of the tests of SimdUTF, on my class side, from a seeded Random so that a failure can be replayed: strings of five kinds (`#ascii`, `#latin`, `#bmp`, `#astral`, `#mixed`) and bytes.

The strings have no U+FEFF, U+FFFE or U+FFFF, which Zinc treats specially (`docs/SimdUTF.md`, Semantics against Zinc), and no surrogate.
"
Class {
	#name : 'SimdUTFTestData',
	#superclass : 'Object',
	#category : 'SimdUTF-Tests-Support',
	#package : 'SimdUTF-Tests',
	#tag : 'Support'
}

{ #category : 'accessing' }
SimdUTFTestData class >> refusedNoteOf: aString [
	"The bytes of the note of the engine for a SIMDUTF_FORCE_IMPLEMENTATION of aString that it refuses: 'refused <value>' in UTF-8, cut to 63 bytes (su_info.forced has 64 with its NUL)"

	| bytes |
	bytes := ('refused ' , aString) utf8Encoded.
	^ bytes size > 63
		ifTrue: [ bytes first: 63 ]
		ifFalse: [ bytes ]
]

{ #category : 'data' }
SimdUTFTestData class >> bytes: n random: aRandom [
	"n random bytes"

	^ (1 to: n) collect: [ :each | (aRandom nextInteger: 256) - 1 ] as: ByteArray
]

{ #category : 'data' }
SimdUTFTestData class >> codePointOf: kind random: aRandom [
	"A random code point of the kind of string"

	| roll |
	kind == #ascii ifTrue: [ ^ 31 + (aRandom nextInteger: 95) ].
	roll := aRandom nextInteger: 8.
	kind == #latin ifTrue: [
		^ roll = 1
			ifTrue: [ 159 + (aRandom nextInteger: 97) ]
			ifFalse: [ 31 + (aRandom nextInteger: 95) ] ].
	kind == #bmp ifTrue: [
		^ roll <= 2
			ifTrue: [ 31 + (aRandom nextInteger: 95) ]
			ifFalse: [ self bmpCodePoint: aRandom ] ].
	kind == #astral ifTrue: [
		^ roll <= 4
			ifTrue: [ 31 + (aRandom nextInteger: 95) ]
			ifFalse: [ 16rFFFF + (aRandom nextInteger: 16r100000) ] ].
	^ self codePointOf: (#( #ascii #latin #bmp #astral ) at: (aRandom nextInteger: 4)) random: aRandom
]

{ #category : 'data' }
SimdUTFTestData class >> bmpCodePoint: aRandom [
	"A code point of the BMP: no surrogate, no U+FEFF, U+FFFE or U+FFFF"

	| c |
	[ c := 31 + (aRandom nextInteger: 16rFFFE - 32).
	(c between: 16rD800 and: 16rDFFF) or: [ c = 16rFEFF ] ] whileTrue.
	^ c
]

{ #category : 'data' }
SimdUTFTestData class >> kinds [
	^ #( #ascii #latin #bmp #astral #mixed )
]

{ #category : 'data' }
SimdUTFTestData class >> sizes [
	"Sizes around the widths of the SIMD kernels, and some larger ones"

	^ #( 0 1 2 3 4 5 7 8 9 15 16 17 31 32 33 63 64 65 127 128 129 255 256 257 1000 )
]

{ #category : 'data' }
SimdUTFTestData class >> string: kind size: n random: aRandom [
	"A random string of n characters of the kind, as narrow as it can be"

	| codes |
	codes := (1 to: n) collect: [ :each | self codePointOf: kind random: aRandom ].
	^ (codes allSatisfy: [ :each | each < 256 ])
		ifTrue: [ (ByteString new: n) replaceFrom: 1 to: n with: (codes collect: [ :each | Character value: each ]) startingAt: 1; yourself ]
		ifFalse: [ String withAll: (codes collect: [ :each | Character value: each ]) ]
]
