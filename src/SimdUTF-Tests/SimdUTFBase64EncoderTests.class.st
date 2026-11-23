"
I test SimdUTF: `SimdUTFBase64Encoder` mirrors `ZnBase64Encoder`.
"
Class {
	#name : 'SimdUTFBase64EncoderTests',
	#superclass : 'SimdUTFBackendTestCase',
	#category : 'SimdUTF-Tests-Tests',
	#package : 'SimdUTF-Tests',
	#tag : 'Tests'
}

{ #category : 'helpers' }
SimdUTFBase64EncoderTests >> configurations [
	"Pairs of blocks that configure a ZnBase64Encoder and a SimdUTFBase64Encoder alike"

	^ {
		[ :e | e ].
		[ :e | e breakLines; yourself ].
		[ :e | e breakLinesAt: 8; lineEndConvention: #lf; yourself ].
		[ :e | e lineEndConvention: #cr; breakLinesAt: 4; yourself ].
		[ :e | e noPadding; yourself ].
		[ :e | e noPadding; beLenient; yourself ].
		[ :e | e beForURLEncoding; yourself ].
		[ :e | e standardAlphabetWith: $- and: $_; yourself ].
		[ :e | e beLenient; yourself ] }
]

{ #category : 'tests' }
SimdUTFBase64EncoderTests >> testArguments [
	self should: [ SimdUTF base64Encoder breakLinesAt: 6 ] raise: SimdUTFArgumentError.
	self should: [ SimdUTF base64Encoder lineEndConvention: #nl ] raise: SimdUTFArgumentError.
	self should: [ SimdUTF base64Encoder padding: $* ] raise: SimdUTFArgumentError.
	self should: [ SimdUTF base64Encoder standardAlphabetWith: $. and: $_ ] raise: SimdUTFArgumentError.
	self should: [ SimdUTF base64Encoder alphabet: 'abc' ] raise: SimdUTFArgumentError.
	self should: [ SimdUTF base64Encoder whitespace: #any ] raise: SimdUTFArgumentError.
	self should: [ SimdUTF base64Encoder whitespace: nil ] raise: SimdUTFArgumentError.
	self assert: ((SimdUTF base64Encoder whitespace: #separator; yourself) decode: ' AQ ID ') equals: #[1 2 3]
]

{ #category : 'tests' }
SimdUTFBase64EncoderTests >> testMirrorsZinc [
	"On 1,000 random inputs per configuration: the same encoding, and the same decoding (or error) of Zinc's encoding"

	| random |
	random := self random.
	self configurations do: [ :configure |
		| ours zinc |
		ours := configure value: SimdUTF base64Encoder.
		zinc := configure value: ZnBase64Encoder new.
		1 to: 1000 do: [ :each |
			| bytes encoded |
			bytes := SimdUTFTestData bytes: (random nextInteger: 40) - 1 random: random.
			encoded := zinc encode: bytes.
			self assert: (ours encode: bytes) equals: encoded.
			self assert: (ours encodedSizeOf: bytes size) equals: encoded size.
			self
				assert: ([ ours decode: encoded ] on: ZnCharacterEncodingError do: [ :e | #error ])
				equals: ([ zinc decode: encoded ] on: ZnCharacterEncodingError do: [ :e | #error ]) ] ]
]

{ #category : 'tests' }
SimdUTFBase64EncoderTests >> testOptions [
	| encoder |
	encoder := SimdUTF base64Encoder.
	self assert: (encoder encode: #[251 255]) equals: '+/8='.
	encoder beForURLEncoding.
	self assert: (encoder encode: #[251 255]) equals: '-_8'.
	self assert: (encoder decode: '-_8') equals: #[251 255].
	self should: [ encoder decode: '+/8' ] raise: SimdUTFInvalidBase64.
	encoder padding: $=.
	self assert: (encoder encode: #[251 255]) equals: '-_8='.
	encoder beForAnyAlphabet.
	self assert: (encoder decode: '-_8') equals: #[251 255].
	self assert: (encoder decode: '+/8') equals: #[251 255].
	self assert: (encoder encode: #[251 255]) equals: '+/8='.
	encoder beStrict.
	self should: [ encoder decode: '+/8' ] raise: SimdUTFInvalidBase64.
	encoder beLenient.
	self assert: (encoder decode: '+/8') equals: #[251 255]
]

{ #category : 'tests' }
SimdUTFBase64EncoderTests >> testLastAlphabetWins [
	"An alphabet set after beForAnyAlphabet takes its place for decoding too, as in ZnBase64Encoder"

	| encoder |
	encoder := SimdUTF base64Encoder beForAnyAlphabet; beForURLEncoding; yourself.
	self assert: (encoder decode: '-_8') equals: #[251 255].
	self should: [ encoder decode: '+/8' ] raise: SimdUTFInvalidBase64.
	self should: [ ZnBase64Encoder new beForURLEncoding; decode: '+/8' ] raise: ZnCharacterEncodingError.
	encoder := SimdUTF base64Encoder beForAnyAlphabet; standardAlphabetWith: $+ and: $/; yourself.
	self assert: (encoder decode: '+/8=') equals: #[251 255].
	self should: [ encoder decode: '-_8=' ] raise: SimdUTFInvalidBase64.
	encoder := SimdUTF base64Encoder beForAnyAlphabet; standardAlphabetWith: $- and: $_; yourself.
	self should: [ encoder decode: '+/8=' ] raise: SimdUTFInvalidBase64.
	encoder beForAnyAlphabet.
	self assert: (encoder decode: '+/8=') equals: #[251 255].
	self assert: (encoder decode: '-_8=') equals: #[251 255]
]

{ #category : 'tests' }
SimdUTFBase64EncoderTests >> testRangesAndInto [
	| encoder destination |
	encoder := SimdUTF base64Encoder.
	self assert: (encoder encode: #[0 1 2 3 0] from: 2 to: 4) equals: 'AQID'.
	self assert: (encoder decode: '..AQID' from: 3 to: 6) equals: #[1 2 3].
	destination := ByteString new: 6 withAll: $-.
	self assert: (encoder encode: #[1 2 3] from: 1 to: 3 into: destination at: 2) equals: 4.
	self assert: destination equals: '-AQID-'.
	destination := ByteArray new: 4.
	self assert: (encoder decode: 'AQID' from: 1 to: 4 into: destination at: 2) equals: 3.
	self assert: destination equals: #[0 1 2 3]
]

{ #category : 'tests' }
SimdUTFBase64EncoderTests >> testStreams [
	| encoder out in |
	encoder := SimdUTF base64Encoder.
	out := WriteStream on: String new.
	encoder encode: #[1 2 3 4] readStream to: out.
	self assert: out contents equals: 'AQIDBA=='.
	in := WriteStream on: ByteArray new.
	encoder decode: 'AQIDBA==' readStream to: in.
	self assert: in contents equals: #[1 2 3 4]
]
