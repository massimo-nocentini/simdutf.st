"
I test SimdUTF: The `into:` methods: room, needed, nothing written on an error.
"
Class {
	#name : 'SimdUTFIntoTests',
	#superclass : 'SimdUTFBackendTestCase',
	#category : 'SimdUTF-Tests-Tests',
	#package : 'SimdUTF-Tests',
	#tag : 'Tests'
}

{ #category : 'helpers' }
SimdUTFIntoTests >> sentinels: n [
	^ ByteArray new: n withAll: 16r5A
]

{ #category : 'tests' }
SimdUTFIntoTests >> testDestinationsWrittenInPlace [
	"A destination is written into its own bytes, as the plugin writes it, whatever its class overrides (ExternalAddress>>replaceFrom:to:with:startingAt: writes through the address it holds)"

	| destination source |
	source := String new: 100 withAll: $z.
	destination := SimdUTFTestRedirectedBytes new: 8.
	self assert: (self backendObject encode: source from: 1 to: 4 flags: 0 into: destination at: 2) equals: 4.
	self assert: (destination unitsUpTo: 8) equals: #( 0 122 122 122 122 0 0 0 ).
	destination := SimdUTFTestRedirectedBytes new: 8.
	source := #[97 98 99 195 169 100] , (ByteArray new: 94 withAll: 97).
	self
		assert: (self backendObject decode: source from: 1 to: 6 flags: 0 wideStringClass: WideString into: destination at: 2)
		equals: 5.
	self assert: (destination unitsUpTo: 8) equals: #( 0 97 98 99 233 100 0 0 ).
	destination := SimdUTFTestRedirectedBytes new: 8.
	self assert: (SimdUTF utf8Encode: 'abcé' from: 1 to: 4 into: destination at: 1) equals: 5.
	self assert: (destination unitsUpTo: 8) equals: #( 97 98 99 195 169 0 0 0 ).
	destination := SimdUTFTestRedirectedBytes new: 8.
	self assert: (SimdUTF base64Decode: 'QUJD' from: 1 to: 4 options: 0 lastChunk: 1 into: destination at: 3) equals: 3.
	self assert: (destination unitsUpTo: 8) equals: #( 0 0 65 66 67 0 0 0 ).
	destination := SimdUTFTestRedirectedBytes new: 8.
	self
		assert: (SimdUTF base64Encode: #[1 2 3] from: 1 to: 3 options: 0 lineLength: 0 lineEnd: 0 into: destination at: 1)
		equals: 4.
	self assert: (destination unitsUpTo: 4) equals: 'AQID' asByteArray asArray
]

{ #category : 'tests' }
SimdUTFIntoTests >> testBase64DecodeInto [
	| destination |
	destination := self sentinels: 8.
	self assert: (SimdUTF base64Decode: 'QUJD' from: 1 to: 4 options: 0 lastChunk: 1 into: destination at: 3) equals: 3.
	self assert: destination equals: #[16r5A 16r5A 65 66 67 16r5A 16r5A 16r5A].
	self assert: (SimdUTF base64Decode: 'QUJD QQ==' from: 1 to: 9 options: 0 lastChunk: 1 into: destination at: 5) equals: 4.
	self assert: destination equals: #[16r5A 16r5A 65 66 65 66 67 65].
	destination := self sentinels: 4.
	self
		assert: ([ SimdUTF base64Decode: 'QUJD' from: 1 to: 4 options: 0 lastChunk: 1 into: destination at: 3 ]
			on: SimdUTFOutputTooSmall do: [ :e | e needed ])
		equals: 3.
	self assert: destination equals: (self sentinels: 4)
]

{ #category : 'tests' }
SimdUTFIntoTests >> testBase64EncodeInto [
	| destination |
	destination := ByteString new: 10 withAll: $-.
	self
		assert: (SimdUTF base64Encode: #[1 2 3 4] from: 1 to: 4 options: 0 lineLength: 0 lineEnd: 0 into: destination at: 2)
		equals: 8.
	self assert: destination equals: '-AQIDBA==-'.
	destination := ByteArray new: 9.
	self
		assert: (SimdUTF base64Encode: #[1 2 3] from: 1 to: 3 options: 0 lineLength: 4 lineEnd: 2 into: destination at: 4)
		equals: 6.
	self assert: destination equals: #[0 0 0 65 81 73 68 13 10].
	destination := ByteString new: 9 withAll: $-.
	self
		assert: ([ SimdUTF base64Encode: #[1 2 3 4] from: 1 to: 4 options: 0 lineLength: 0 lineEnd: 0 into: destination at: 3 ]
			on: SimdUTFOutputTooSmall do: [ :e | e needed ])
		equals: 8.
	self assert: destination equals: '---------'
]

{ #category : 'tests' }
SimdUTFIntoTests >> testDecodeInto [
	| destination wide |
	destination := ByteString new: 6 withAll: $-.
	self assert: (SimdUTF utf8Decode: #[97 195 169] from: 1 to: 3 into: destination at: 1) equals: 2.
	self assert: destination equals: 'aé----'.
	self assert: (SimdUTF utf8Decode: #[98 99] from: 1 to: 2 into: destination at: 5) equals: 2.
	self assert: destination equals: 'aé--bc'.
	self assert: (SimdUTF utf8Decode: #[100] from: 1 to: 1 into: destination at: 3) equals: 1.
	self assert: destination equals: 'aéd-bc'.
	self assert: (SimdUTF utf8Decode: #[] from: 1 to: 0 into: destination at: 7) equals: 0.
	wide := WideString new: 3.
	self assert: (SimdUTF utf8Decode: #[226 130 172 240 159 152 128] from: 1 to: 7 into: wide at: 2) equals: 2.
	self assert: (wide at: 2) asInteger equals: 16r20AC.
	self assert: (wide at: 3) asInteger equals: 16r1F600.
	self assert: (SimdUTF decode: #[0 65 1 0] from: 1 to: 4 encoding: #utf16be skipBOM: false into: wide at: 1) equals: 2.
	self assert: (wide at: 1) equals: $A.
	self assert: (wide at: 2) asInteger equals: 16r100
]

{ #category : 'tests' }
SimdUTFIntoTests >> testEncodeInto [
	| destination |
	destination := self sentinels: 6.
	self assert: (SimdUTF utf8Encode: 'aé' from: 1 to: 2 into: destination at: 1) equals: 3.
	self assert: destination equals: #[97 195 169 16r5A 16r5A 16r5A].
	self assert: (SimdUTF utf8Encode: 'xyz' from: 2 to: 3 into: destination at: 5) equals: 2.
	self assert: destination equals: #[97 195 169 16r5A 121 122].
	self assert: (SimdUTF encode: 'A€' from: 1 to: 2 encoding: #utf16le bom: false into: destination at: 3) equals: 4.
	self assert: destination equals: #[97 195 65 0 16rAC 16r20].
	destination := ByteString new: 3 withAll: $-.
	self assert: (SimdUTF utf8Encode: 'é' from: 1 to: 1 into: destination at: 2) equals: 2.
	self assert: (destination collect: [ :each | each ]) asByteArray equals: #[45 195 169]
]

{ #category : 'tests' }
SimdUTFIntoTests >> testNotLatin1 [
	| destination |
	destination := ByteString new: 4 withAll: $-.
	self should: [ SimdUTF utf8Decode: #[97 196 128] from: 1 to: 3 into: destination at: 1 ] raise: SimdUTFInvalidCharacter code: 1002 position: 2.
	self assert: destination equals: '----'
]

{ #category : 'tests' }
SimdUTFIntoTests >> testNothingWrittenOnError [
	| destination |
	destination := self sentinels: 8.
	self should: [ SimdUTF utf8Encode: (self wide: #( 65 16rD800 )) from: 1 to: 2 into: destination at: 1 ] raise: SimdUTFInvalidCharacter code: 6 position: 2.
	self assert: destination equals: (self sentinels: 8).
	destination := ByteString new: 4 withAll: $-.
	self should: [ SimdUTF utf8Decode: #[97 98 16rC0 16r80] from: 1 to: 4 into: destination at: 1 ] raise: SimdUTFInvalidUTF8 code: 4 position: 3.
	self assert: destination equals: '----'.
	"validity is checked before the room"
	self should: [ SimdUTF utf8Decode: #[97 98 99 16rC0 16r80] from: 1 to: 5 into: destination at: 4 ] raise: SimdUTFInvalidUTF8 code: 4 position: 4
]

{ #category : 'tests' }
SimdUTFIntoTests >> testTooSmall [
	| destination error |
	destination := self sentinels: 4.
	error := [ SimdUTF utf8Encode: 'aéz' from: 1 to: 3 into: destination at: 2 ] on: SimdUTFOutputTooSmall do: [ :e | e ].
	self assert: error needed equals: 4.
	self assert: destination equals: (self sentinels: 4).
	self assert: (SimdUTF utf8Encode: 'aéz' from: 1 to: 3 into: destination at: 1) equals: 4.
	error := [ SimdUTF utf8Decode: #[97 98 99] from: 1 to: 3 into: (WideString new: 3) at: 2 ] on: SimdUTFOutputTooSmall do: [ :e | e ].
	self assert: error needed equals: 3
]

{ #category : 'tests' }
SimdUTFIntoTests >> testUTF16AtAnOddIndex [
	self should: [ SimdUTF encode: 'A' from: 1 to: 1 encoding: #utf16be bom: false into: (ByteArray new: 4) at: 2 ] raise: SimdUTFArgumentError.
	self assert: (SimdUTF encode: 'A' from: 1 to: 1 encoding: #utf16be bom: false into: (ByteArray new: 4) at: 3) equals: 2
]
