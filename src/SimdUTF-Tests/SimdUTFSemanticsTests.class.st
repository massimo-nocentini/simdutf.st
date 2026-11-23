"
I test SimdUTF: Where SimdUTF deliberately differs from Zinc (`docs/SimdUTF.md`, Semantics against Zinc).
"
Class {
	#name : 'SimdUTFSemanticsTests',
	#superclass : 'SimdUTFBackendTestCase',
	#category : 'SimdUTF-Tests-Tests',
	#package : 'SimdUTF-Tests',
	#tag : 'Tests'
}

{ #category : 'tests' }
SimdUTFSemanticsTests >> testBase64Measure [
	"The measure of base64 input with bytes at or above 128 follows the portable rule of docs/SimdUTF.md, on every platform"

	| random measure |
	random := self random.
	measure := [ :bytes |
		| count padding k |
		count := (bytes select: [ :each | each between: 16r21 and: 16r7F ]) size.
		padding := 0.
		k := bytes size.
		[ k >= 1 and: [ padding < 2 and: [ (bytes at: k) = 61 or: [ ((bytes at: k) between: 16r21 and: 16r7F) not ] ] ] ]
			whileTrue: [
				(bytes at: k) = 61 ifTrue: [ padding := padding + 1 ].
				k := k - 1 ].
		count - padding * 3 // 4 ].
	1 to: 500 do: [ :each |
		| bytes |
		bytes := (1 to: (random nextInteger: 40) - 1) collect: [ :i |
			#( 65 66 61 32 10 200 255 128 43 ) at: (random nextInteger: 9) ] as: ByteArray.
		self
			assert: (self backendObject measure: bytes from: 1 to: bytes size flags: SimdUTF opBase64)
			equals: (measure value: bytes) ]
]

{ #category : 'tests' }
SimdUTFSemanticsTests >> testBase64NonAlphabet [
	self should: [ SimdUTF base64Decode: 'QU*D' ] raise: SimdUTFInvalidBase64 code: 7 position: 3.
	self should: [ SimdUTF base64Decode: 'QUJD' , (String with: (Character value: 233)) ] raise: SimdUTFInvalidBase64 code: 7 position: 5.
	self
		should: [ SimdUTF base64Decode: (self wide: #( 81 85 16r20AC 68 )) ]
		raise: SimdUTFInvalidBase64
		code: 7
		position: 3.
	self assert: (SimdUTF base64Decode: 'QUJD' asWideString) equals: #[65 66 67]
]

{ #category : 'tests' }
SimdUTFSemanticsTests >> testBase64PaddingInTheMiddle [
	self should: [ SimdUTF base64Decode: 'QQ==QQ==' ] raise: SimdUTFInvalidBase64 code: 7 position: 3
]

{ #category : 'tests' }
SimdUTFSemanticsTests >> testBase64StrictByDefault [
	self should: [ SimdUTF base64Decode: 'QR==' ] raise: SimdUTFInvalidBase64 code: 9 position: 4.
	self should: [ SimdUTF base64Decode: 'QUI' ] raise: SimdUTFInvalidBase64 code: 8 position: 3.
	self assert: (SimdUTF base64Encoder beLenient; decode: 'QR==') equals: #[65].
	self assert: (SimdUTF base64Encoder beLenient; decode: 'QUI') equals: #[65 66]
]

{ #category : 'tests' }
SimdUTFSemanticsTests >> testBase64WhiteSpace [
	self assert: (SimdUTF base64Decode: 'QU JD') equals: #[65 66 67].
	self assert: (SimdUTF base64Decode: ' Q U J D ' , String crlf , 'QQ==' , String lf) equals: #[65 66 67 65].
	self assert: (SimdUTF base64URLDecode: 'QU JD' , String tab , '_-8') equals: #[65 66 67 255 239].
	self assert: (SimdUTF base64Decode: '') equals: #[].
	self assert: (SimdUTF base64Decode: '  ') equals: #[]
]

{ #category : 'tests' }
SimdUTFSemanticsTests >> testLineBreaking [
	"After each group that completes a line, the last one included; none after an incomplete last line"

	self
		assert: (SimdUTF base64Encode: #[1 2 3 4 5 6] from: 1 to: 6 options: 0 lineLength: 4 lineEnd: 0)
		equals: 'AQID' , String lf , 'BAUG' , String lf.
	self
		assert: (SimdUTF base64Encode: #[1 2 3 4] from: 1 to: 4 options: 2 lineLength: 8 lineEnd: 2)
		equals: 'AQIDBA' , String crlf.
	self
		assert: (SimdUTF base64Encode: #[1 2 3 4] from: 1 to: 4 options: 0 lineLength: 12 lineEnd: 1)
		equals: 'AQIDBA=='
]

{ #category : 'tests' }
SimdUTFSemanticsTests >> testNarrowestResult [
	self assert: (SimdUTF utf8Decode: #[97 98]) class equals: ByteString.
	self assert: (SimdUTF utf8Decode: #[195 169]) class equals: ByteString.
	self assert: (SimdUTF utf8Decode: #[196 128]) class equals: WideString.
	self assert: (SimdUTF utf8DecodeWide: #[97]) class equals: WideString.
	self assert: (SimdUTF utf16LEDecode: #[233 0]) class equals: ByteString.
	self assert: (SimdUTF utf16LEDecode: #[0 1]) class equals: WideString
]

{ #category : 'tests' }
SimdUTFSemanticsTests >> testOverlongAndTruncated [
	self should: [ SimdUTF utf8Decode: #[16rF0 16r8F 16rBF 16rBF] ] raise: SimdUTFInvalidUTF8 code: 4 position: 1.
	self should: [ SimdUTF utf8Decode: #[16rE2 16r82] ] raise: SimdUTFInvalidUTF8 code: 2 position: 1.
	self deny: (SimdUTF isValidUTF8: #[16rF0 16r8F 16rBF 16rBF])
]

{ #category : 'tests' }
SimdUTFSemanticsTests >> testUTF16Explicit [
	"U+FEFF and U+FFFE are characters: kept, and the endianness never changes"

	| codes |
	codes := #( 65 16rFEFF 66 16rFFFE 67 16r100 ).
	self
		assert: (SimdUTF utf16LEDecode: #[65 0 16rFF 16rFE 66 0 16rFE 16rFF 67 0 0 1]) asArray
		equals: (codes collect: [ :each | Character value: each ]).
	self
		assert: (SimdUTF utf16BEDecode: #[0 65 16rFE 16rFF 0 66 16rFF 16rFE 0 67 1 0]) asArray
		equals: (codes collect: [ :each | Character value: each ]).
	self
		assert: (SimdUTF decode: #[16rFF 16rFE 65 0] from: 1 to: 4 encoding: #utf16le result: #narrowest skipBOM: true)
		equals: 'A'.
	self should: [ SimdUTF utf16BEDecode: #[16rD8 0 0 16r41] ] raise: SimdUTFInvalidUTF16 code: 6 position: 1
]

{ #category : 'tests' }
SimdUTFSemanticsTests >> testUTF8BOMKept [
	self assert: (SimdUTF utf8Decode: #[16r41 16rEF 16rBB 16rBF 16r42]) equals: (self wide: #( 65 16rFEFF 66 )).
	self assert: (SimdUTF utf8Decode: #[16r41 16rEF 16rBB 16rBF]) equals: (self wide: #( 65 16rFEFF )).
	self assert: (SimdUTF utf8DecodeSkippingBOM: #[16rEF 16rBB 16rBF 16r41]) equals: 'A'.
	self
		assert: (SimdUTF utf8DecodeSkippingBOM: #[16rEF 16rBB 16rBF 16rEF 16rBB 16rBF 16r41])
		equals: (self wide: #( 16rFEFF 65 )).
	self assert: (SimdUTF encode: 'A' from: 1 to: 1 encoding: #utf8 bom: true) equals: #[16rEF 16rBB 16rBF 65].
	self assert: (SimdUTF encode: 'A' from: 1 to: 1 encoding: #utf16be bom: true) equals: #[16rFE 16rFF 0 65]
]

{ #category : 'tests' }
SimdUTFSemanticsTests >> testShortRangesOfALargeBuffer [
	"A call on a short range of a large ASCII buffer costs the range, not the buffer: 1000 checks and decodes of 10 bytes of 8 MB take well under 5 s (before, on the Smalltalk backend, each one scanned the 8 MB three times, some 12 s in all on Cog)"

	| big time |
	big := ByteArray new: 8 * 1024 * 1024 withAll: 97.
	big at: big size put: 200.
	time := [
		1 to: 1000 do: [ :k |
			self assert: (SimdUTF isAscii: big from: k to: k + 9).
			self assert: (SimdUTF utf8Decode: big from: k to: k + 9) size equals: 10 ] ] timeToRun.
	self assert: time < 5 seconds description: 'took ' , time printString.
	self assert: (SimdUTF firstNonAsciiIndexIn: big from: 1 to: big size) equals: big size.
	self deny: (SimdUTF isAscii: big from: 1 to: big size).
	self assert: (SimdUTF utf8SizeOf: (big copyFrom: 1 to: 100) asString from: 1 to: 10) equals: 10
]

{ #category : 'tests' }
SimdUTFSemanticsTests >> testFirstNonAsciiInRanges [
	"SimdUTFSmalltalk class>>firstNonAsciiIn:from:to:, whatever the range and the bytes after it: the primitive on the buffer, the loop of a short range, or the windows of a long one"

	| buffer |
	buffer := ByteArray new: 300000 withAll: 65.
	#( #( 1 10 ) #( 1 64 ) #( 1 65 ) #( 7 1000 ) #( 100 70000 ) #( 5 299999 ) #( 299990 300000 ) #( 1 300000 ) #( 150000 150000 ) )
		do: [ :range |
			| a b |
			a := range first.
			b := range last.
			{ nil. a. a + 1. a + 62. a + 63. a + 64. a + 255. a + 256. a + 319. a + 320. a + 70000. b - 1. b. b + 1 } do: [ :position |
				| expected |
				(position notNil and: [ position between: 1 and: buffer size ]) ifTrue: [ buffer at: position put: 200 ].
				expected := (position notNil and: [ position between: a and: b ])
					ifTrue: [ position ]
					ifFalse: [ 0 ].
				self assert: (SimdUTFSmalltalk firstNonAsciiIn: buffer from: a to: b) equals: expected.
				self assert: (SimdUTFSmalltalk firstNonAsciiIn: buffer asString from: a to: b) equals: expected.
				(position notNil and: [ position between: 1 and: buffer size ]) ifTrue: [ buffer at: position put: 65 ] ] ]
]

{ #category : 'tests' }
SimdUTFSemanticsTests >> testUTF8SizeOfUFFFF [
	self assert: (SimdUTF utf8SizeOf: (String with: (Character value: 16rFFFF))) equals: 3
]

{ #category : 'tests' }
SimdUTFSemanticsTests >> testWideStringBeyondUnicode [
	self should: [ SimdUTF utf8Encode: (self wide: #( 65 16r110000 )) ] raise: SimdUTFInvalidCharacter code: 5 position: 2.
	self should: [ SimdUTF utf8Encode: (self wide: #( 65 66 16r3FFFFFFF )) ] raise: SimdUTFInvalidCharacter code: 5 position: 3.
	self should: [ SimdUTF utf16LEEncode: (self wide: #( 16rD800 )) ] raise: SimdUTFInvalidCharacter code: 6 position: 1.
	self should: [ SimdUTF utf8SizeOf: (self wide: #( 65 16rDFFF )) ] raise: SimdUTFInvalidCharacter code: 6 position: 2.
	self deny: (SimdUTF isValidUTF32: (self wide: #( 65 16rDFFF ))).
	self assert: (SimdUTF isValidUTF32: (self wide: #( 65 16r10FFFF ))).
	self assert: (SimdUTF isValidUTF32: 'abc')
]
