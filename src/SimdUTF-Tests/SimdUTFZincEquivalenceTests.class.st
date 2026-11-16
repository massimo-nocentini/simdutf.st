"
I test SimdUTF: SimdUTF answers what Zinc answers, on valid input that both handle alike.
"
Class {
	#name : 'SimdUTFZincEquivalenceTests',
	#superclass : 'SimdUTFBackendTestCase',
	#category : 'SimdUTF-Tests-Tests',
	#package : 'SimdUTF-Tests',
	#tag : 'Tests'
}

{ #category : 'helpers' }
SimdUTFZincEquivalenceTests >> strings [
	"Seeded random strings of every kind and size, and one of 64 KiB of each kind"

	| random strings |
	random := self random.
	strings := OrderedCollection new.
	SimdUTFTestData kinds do: [ :kind |
		SimdUTFTestData sizes do: [ :size | strings add: (SimdUTFTestData string: kind size: size random: random) ].
		strings add: (SimdUTFTestData string: kind size: 65536 random: random) ].
	^ strings
]

{ #category : 'tests' }
SimdUTFZincEquivalenceTests >> testBase64DecodesZinc [
	| random |
	random := self random.
	#( 0 1 2 3 4 5 57 58 59 60 1000 ) do: [ :size |
		| bytes |
		bytes := SimdUTFTestData bytes: size random: random.
		self assert: (SimdUTF base64Decode: (ZnBase64Encoder new encode: bytes)) equals: bytes.
		self assert: (SimdUTF base64Decode: (ZnBase64Encoder new breakLines; encode: bytes)) equals: bytes.
		self
			assert: (SimdUTF base64URLDecode: (ZnBase64Encoder new beForURLEncoding; encode: bytes))
			equals: bytes ]
]

{ #category : 'tests' }
SimdUTFZincEquivalenceTests >> testBase64EncodeMatchesZinc [
	| random |
	random := self random.
	#( 0 1 2 3 4 5 6 7 47 48 49 56 57 58 59 100 1000 ) do: [ :size |
		| bytes |
		bytes := SimdUTFTestData bytes: size random: random.
		self assert: (SimdUTF base64Encode: bytes) equals: (ZnBase64Encoder new encode: bytes).
		self assert: (SimdUTF base64Encode: bytes) equals: bytes base64Encoded.
		self assert: (SimdUTF base64URLEncode: bytes) equals: (ZnBase64Encoder new beForURLEncoding; encode: bytes).
		#( 4 64 76 ) do: [ :lineLength |
			#( #lf #cr #crlf ) withIndexDo: [ :lineEnd :lineEndIndex |
				#( true false ) do: [ :padding |
					| zinc |
					zinc := ZnBase64Encoder new.
					zinc breakLinesAt: lineLength; lineEndConvention: lineEnd.
					padding ifFalse: [ zinc noPadding ].
					self
						assert: (SimdUTF
							base64Encode: bytes
							from: 1
							to: size
							options: (padding ifTrue: [ 0 ] ifFalse: [ 2 ])
							lineLength: lineLength
							lineEnd: lineEndIndex - 1)
						equals: (zinc encode: bytes).
					self
						assert: (SimdUTF base64SizeOf: size options: (padding ifTrue: [ 0 ] ifFalse: [ 2 ]) lineLength: lineLength lineEnd: lineEndIndex - 1)
						equals: (zinc encode: bytes) size ] ] ] ]
]

{ #category : 'tests' }
SimdUTFZincEquivalenceTests >> testUTF16MatchesZinc [
	self strings do: [ :string |
		| little big |
		little := (self zincUTF16: #little) encodeString: string.
		big := (self zincUTF16: #big) encodeString: string.
		self assert: (SimdUTF utf16LEEncode: string) equals: little.
		self assert: (SimdUTF utf16BEEncode: string) equals: big.
		self assert: (SimdUTF utf16SizeOf: string) equals: little size.
		self assert: (SimdUTF utf16LEDecode: little) equals: ((self zincUTF16: #little) decodeBytes: little).
		self assert: (SimdUTF utf16BEDecode: big) equals: ((self zincUTF16: #big) decodeBytes: big).
		self assert: (SimdUTF utf16LEDecode: little) class equals: string class ]
]

{ #category : 'tests' }
SimdUTFZincEquivalenceTests >> testUTF8DecodeMatchesZinc [
	self strings do: [ :string |
		| bytes ours zinc |
		bytes := string utf8Encoded.
		ours := SimdUTF utf8Decode: bytes.
		zinc := bytes utf8Decoded.
		self assert: ours equals: zinc.
		self assert: ours class equals: zinc class.
		self assert: (SimdUTF utf8CharacterCountOf: bytes) equals: string size.
		self assert: (SimdUTF isValidUTF8: bytes) ]
]

{ #category : 'tests' }
SimdUTFZincEquivalenceTests >> testUTF8EncodeMatchesZinc [
	self strings do: [ :string |
		| zinc |
		zinc := string utf8Encoded.
		self assert: (SimdUTF utf8Encode: string) equals: zinc.
		self assert: (SimdUTF utf8SizeOf: string) equals: zinc size.
		self assert: string simdUTF8Encoded equals: zinc ]
]
