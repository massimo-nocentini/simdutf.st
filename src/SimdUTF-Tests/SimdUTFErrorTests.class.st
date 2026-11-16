"
I test SimdUTF: The errors of the public API: codes, absolute positions, argument errors, ranges.
"
Class {
	#name : 'SimdUTFErrorTests',
	#superclass : 'SimdUTFBackendTestCase',
	#category : 'SimdUTF-Tests-Tests',
	#package : 'SimdUTF-Tests',
	#tag : 'Tests'
}

{ #category : 'tests' }
SimdUTFErrorTests >> testAbsolutePositions [
	self should: [ SimdUTF utf8Decode: #[65 65 16rC0 16r80] from: 2 to: 4 ] raise: SimdUTFInvalidUTF8 code: 4 position: 3.
	self should: [ SimdUTF utf8Encode: (self wide: #( 65 66 16rD800 )) from: 2 to: 3 ] raise: SimdUTFInvalidCharacter code: 6 position: 3.
	self should: [ SimdUTF base64Decode: 'xxQU*D' from: 3 to: 6 options: 0 lastChunk: 1 ] raise: SimdUTFInvalidBase64 code: 7 position: 5.
	"a UTF-16 range at an even start is decoded from a copy, positions stay absolute"
	self
		should: [ SimdUTF decode: #[99 65 0 0 16rD8 66 0] from: 2 to: 7 encoding: #utf16le result: #narrowest skipBOM: false ]
		raise: SimdUTFInvalidUTF16
		code: 6
		position: 4.
	self
		assert: (SimdUTF decode: #[99 65 0 66 0] from: 2 to: 5 encoding: #utf16le result: #narrowest skipBOM: false)
		equals: 'AB'.
	self
		should: [ SimdUTF decode: #[99 65 0 66] from: 2 to: 4 encoding: #utf16le result: #narrowest skipBOM: false ]
		raise: SimdUTFInvalidUTF16
		code: 1001
		position: 4.
	self
		should: [ SimdUTF base64Decode: (self wide: #( 16r20AC 81 85 42 68 )) from: 2 to: 5 options: 0 lastChunk: 1 ]
		raise: SimdUTFInvalidBase64
		code: 7
		position: 4
]

{ #category : 'tests' }
SimdUTFErrorTests >> testArgumentErrors [
	| method |
	method := Object >> #printString.
	self should: [ SimdUTF utf8Encode: #( 1 2 ) ] raise: SimdUTFArgumentError.
	self should: [ SimdUTF utf8Encode: #[1 2] ] raise: SimdUTFArgumentError.
	self should: [ SimdUTF utf8Decode: #( 1 2 ) ] raise: SimdUTFArgumentError.
	self should: [ SimdUTF utf8Decode: 'abc' asWideString ] raise: SimdUTFArgumentError.
	self should: [ SimdUTF utf8Decode: method ] raise: SimdUTFArgumentError.
	self should: [ SimdUTF isAscii: 42 ] raise: SimdUTFArgumentError.
	self should: [ SimdUTF utf8Encode: 'a' from: 1 to: 1 into: method at: 1 ] raise: SimdUTFArgumentError.
	self should: [ SimdUTF encode: 'a' from: 1 to: 1 encoding: #latin1 bom: false ] raise: SimdUTFArgumentError.
	self should: [ SimdUTF decode: #[97] from: 1 to: 1 encoding: #utf8 result: #ascii skipBOM: false ] raise: SimdUTFArgumentError.
	self should: [ SimdUTF base64Encode: #[1] from: 1 to: 1 options: 4 lineLength: 0 lineEnd: 0 ] raise: SimdUTFArgumentError.
	self should: [ SimdUTF base64Encode: #[1] from: 1 to: 1 options: 0 lineLength: 6 lineEnd: 0 ] raise: SimdUTFArgumentError.
	self should: [ SimdUTF base64Decode: 'QQ==' from: 1 to: 4 options: 2 lastChunk: 0 ] raise: SimdUTFArgumentError.
	self should: [ SimdUTF base64Decode: 'QQ==' from: 1 to: 4 options: 0 lastChunk: 2 ] raise: SimdUTFArgumentError.
	self should: [ SimdUTF base64SizeOf: -1 options: 0 lineLength: 0 lineEnd: 0 ] raise: SimdUTFArgumentError.
	self should: [ SimdUTF utf8Encode: 'abc' from: 1.0 to: 2 ] raise: SimdUTFArgumentError
]

{ #category : 'tests' }
SimdUTFErrorTests >> testArgumentsThatAreNotIndexable [
	"A one-argument convenience checks the kind of its argument before it asks its size"

	{ nil. 42. Object new } do: [ :each |
		{
			[ :x | SimdUTF utf8Encode: x ].
			[ :x | SimdUTF utf8SizeOf: x ].
			[ :x | SimdUTF utf8Decode: x ].
			[ :x | SimdUTF utf8DecodeSkippingBOM: x ].
			[ :x | SimdUTF utf8DecodeWide: x ].
			[ :x | SimdUTF utf8DecodeLatin1: x ].
			[ :x | SimdUTF utf8CharacterCountOf: x ].
			[ :x | SimdUTF utf16LEEncode: x ].
			[ :x | SimdUTF utf16BEEncode: x ].
			[ :x | SimdUTF utf16SizeOf: x ].
			[ :x | SimdUTF utf16LEDecode: x ].
			[ :x | SimdUTF utf16BEDecode: x ].
			[ :x | SimdUTF isValidUTF8: x ].
			[ :x | SimdUTF validateUTF8: x ].
			[ :x | SimdUTF isValidUTF16LE: x ].
			[ :x | SimdUTF isValidUTF16BE: x ].
			[ :x | SimdUTF isValidUTF32: x ].
			[ :x | SimdUTF isAscii: x ].
			[ :x | SimdUTF firstNonAsciiIndexIn: x ].
			[ :x | SimdUTF base64Encode: x ].
			[ :x | SimdUTF base64URLEncode: x ].
			[ :x | SimdUTF base64Decode: x ].
			[ :x | SimdUTF base64URLDecode: x ].
			[ :x | SimdUTF base64Encoder encode: x ].
			[ :x | SimdUTF base64Encoder decode: x ] } do: [ :call |
				self should: [ call value: each ] raise: SimdUTFArgumentError ] ]
]

{ #category : 'tests' }
SimdUTFErrorTests >> testWideBase64ArgumentsFirst [
	"A WideString to decode from base64 has its arguments checked, in the order of the primitive, before its characters beyond 127: the same signal as a ByteString with the same arguments"

	| wide narrow readOnly |
	wide := self wide: #( 81 300 81 81 ).
	narrow := 'Q*QQ' copy.
	readOnly := ByteArray new: 8.
	readOnly beReadOnlyObject.
	{ wide. narrow } do: [ :source |
		self should: [ SimdUTF base64Decode: source from: 1 to: 4 options: 5 lastChunk: 0 ] raise: SimdUTFArgumentError.
		self should: [ SimdUTF base64Decode: source from: 1 to: 4 options: 0 lastChunk: 7 ] raise: SimdUTFArgumentError.
		self should: [ SimdUTF base64Decode: source from: 1 to: 4 options: 0 lastChunk: 0 into: #( 1 2 ) at: 1 ] raise: SimdUTFArgumentError.
		self should: [ SimdUTF base64Decode: source from: 1 to: 4 options: 0 lastChunk: 0 into: (WideString new: 8) at: 1 ] raise: SimdUTFArgumentError.
		self
			assert: ([ SimdUTF base64Decode: source from: 1 to: 4 options: 0 lastChunk: 0 into: readOnly at: 1 ]
				on: SimdUTFArgumentError do: [ :e | e messageText ])
			equals: 'read-only destination'.
		self should: [ SimdUTF base64Decode: source from: 1 to: 4 options: 0 lastChunk: 0 into: (ByteArray new: 1) at: 9 ] raise: SubscriptOutOfBounds.
		self should: [ SimdUTF base64Decode: source from: 1 to: 4 options: 0 lastChunk: 0 into: (ByteArray new: 8) at: 1.5 ] raise: SimdUTFArgumentError ].
	"the arguments right, the character beyond 127 is code 7 at it"
	self
		should: [ SimdUTF base64Decode: wide from: 1 to: 4 options: 0 lastChunk: 0 into: (ByteArray new: 8) at: 1 ]
		raise: SimdUTFInvalidBase64
		code: 7
		position: 2
]

{ #category : 'tests' }
SimdUTFErrorTests >> testBackendFailuresInCheckOrder [
	"Each call fails at one check of the primitive contract, the earlier checks passing, or failing too where the order is the point"

	| backend wide readOnly source |
	backend := self backendObject.
	wide := 'é€' asWideString.
	readOnly := ByteArray new: 8.
	readOnly beReadOnlyObject.
	source := ByteArray new: 4.
	{
		[ backend encode: #( 1 ) from: 1 to: 1 flags: 0 into: nil at: 1 ] -> #'bad argument'.
		[ backend encode: 'abc' from: 1 to: 4 flags: 1 into: nil at: 1 ] -> #'bad argument'.
		[ backend encode: 'abc' from: 1 to: 3 flags: 16 into: nil at: 1 ] -> #'bad argument'.
		[ backend encode: 'abc' from: 1 to: 4 flags: 0 into: nil at: nil ] -> #'bad argument'.
		[ backend encode: 'abc' from: 0 to: 3 flags: 0 into: nil at: 1 ] -> #'bad index'.
		[ backend encode: 'abc' from: 3 to: 1 flags: 0 into: nil at: 1 ] -> #'bad index'.
		[ backend encode: 'abc' from: 1 to: 4 flags: 0 into: (ByteArray new: 2) at: 9 ] -> #'bad index'.
		[ backend encode: 'abc' from: 1 to: 3 flags: 0 into: wide at: 1 ] -> #'bad argument'.
		[ backend encode: 'abc' from: 1 to: 3 flags: 0 into: readOnly at: 9 ] -> #'no modification'.
		[ backend encode: 'abc' from: 1 to: 3 flags: 0 into: (ByteArray new: 8) at: 10 ] -> #'bad index'.
		[ backend encode: 'abc' from: 1 to: 3 flags: 3 into: (ByteArray new: 8) at: 2 ] -> #'bad index'.
		[ backend encode: source from: 1 to: 3 flags: 0 into: source at: 1 ] -> #'bad argument'.
		[ backend decode: wide from: 1 to: 2 flags: 0 wideStringClass: WideString into: nil at: 1 ] -> #'bad argument'.
		[ backend decode: wide from: 0 to: 2 flags: 0 wideStringClass: WideString into: nil at: 1 ] -> #'bad argument'.
		[ backend decode: #[1 2] from: 1 to: 2 flags: 48 wideStringClass: WideString into: nil at: 1 ] -> #'bad argument'.
		[ backend decode: #[1 2] from: 1 to: 2 flags: 64 wideStringClass: WideString into: nil at: 1 ] -> #'bad argument'.
		[ backend decode: #[1 2] from: 1 to: 2 flags: 1 wideStringClass: WideString into: nil at: 1 ] -> #'bad argument'.
		[ backend decode: #[1 2 3] from: 2 to: 3 flags: 3 wideStringClass: nil into: nil at: 1 ] -> #'bad index'.
		[ backend decode: #[1 2] from: 1 to: 2 flags: 0 wideStringClass: BoxedFloat64 into: nil at: 1 ] -> #'bad argument'.
		[ backend decode: #[1 2] from: 1 to: 2 flags: 0 wideStringClass: #( 1 2 3 ) into: nil at: 1 ] -> #'bad argument'.
		[ backend decode: #[1 2] from: 1 to: 2 flags: 0 wideStringClass: WideString class into: nil at: 1 ] -> #'bad argument'.
		[ backend decode: #[1 2] from: 1 to: 2 flags: 0 wideStringClass: ByteString into: nil at: 1 ] -> #'bad argument'.
		[ backend decode: #[1 2] from: 1 to: 2 flags: 16 wideStringClass: WideString into: (ByteString new: 2) at: 1 ] -> #'bad argument'.
		[ backend decode: #[1 2] from: 1 to: 2 flags: 32 wideStringClass: WideString into: (WideString new: 2) at: 1 ] -> #'bad argument'.
		[ backend decode: #[1 2] from: 1 to: 2 flags: 0 wideStringClass: WideString into: #abc at: 1 ] -> #'no modification'.
		[ backend measure: 'abc' from: 1 to: 3 flags: 192 ] -> #'bad argument'.
		[ backend measure: 'abc' from: 1 to: 3 flags: 129 ] -> #'bad argument'.
		[ backend measure: wide from: 1 to: 2 flags: 64 ] -> #'bad argument'.
		[ backend measure: wide from: 1 to: 2 flags: 128 ] -> #'bad argument'.
		[ backend measure: #[1 2] from: 1 to: 2 flags: 64 + 16 ] -> #'bad argument'.
		[ backend measure: #[1 2 3] from: 2 to: 3 flags: 64 + 3 ] -> #'bad index'.
		[ backend validate: #[1 2] from: 1 to: 2 flags: 1 ] -> #'bad argument'.
		[ backend validate: #[1 2] from: 1 to: 2 flags: 2 ] -> #'bad argument'.
		[ backend validate: wide from: 1 to: 2 flags: 0 ] -> #'bad argument'.
		[ backend validate: #[1 2] from: 1 to: 2 flags: 8 ] -> #'bad argument'.
		[ backend validate: #[1 2] from: 1 to: 3 flags: 0 ] -> #'bad index'.
		[ backend validate: #[1 2 3] from: 2 to: 3 flags: 4 ] -> #'bad index'.
		[ backend base64Encode: wide from: 1 to: 2 options: 0 lineLength: 0 lineEnd: 0 into: nil at: 1 ] -> #'bad argument'.
		[ backend base64Encode: #[1] from: 1 to: 1 options: 4 lineLength: 0 lineEnd: 0 into: nil at: 1 ] -> #'bad argument'.
		[ backend base64Encode: #[1] from: 1 to: 1 options: 0 lineLength: 2 lineEnd: 0 into: nil at: 1 ] -> #'bad argument'.
		[ backend base64Encode: #[1] from: 1 to: 1 options: 0 lineLength: 1073741824 lineEnd: 0 into: nil at: 1 ] -> #'bad argument'.
		[ backend base64Encode: #[1] from: 1 to: 1 options: 0 lineLength: 0 lineEnd: 3 into: nil at: 1 ] -> #'bad argument'.
		[ backend base64Encode: #[1] from: 1 to: 2 options: 0 lineLength: 0 lineEnd: 0 into: nil at: 1 ] -> #'bad index'.
		[ backend base64Encode: #[1] from: 1 to: 1 options: 0 lineLength: 0 lineEnd: 0 into: (WideString new: 4) at: 1 ] -> #'bad argument'.
		[ backend base64Decode: wide from: 1 to: 2 options: 0 lastChunk: 0 into: nil at: 1 ] -> #'bad argument'.
		[ backend base64Decode: 'QQ' from: 1 to: 2 options: 2 lastChunk: 0 into: nil at: 1 ] -> #'bad argument'.
		[ backend base64Decode: 'QQ' from: 1 to: 2 options: 0 lastChunk: 2 into: nil at: 1 ] -> #'bad argument'.
		[ backend base64Decode: 'QQ' from: 1 to: 2 options: 8 lastChunk: 0 into: (ByteArray new: 1) at: 3 ] -> #'bad index'.
		[ backend base64Decode: 'QQ' from: 1 to: 2 options: 1 lastChunk: 0 into: readOnly at: 1 ] -> #'no modification' }
			do: [ :each |
				| answer |
				answer := each key value.
				self assert: answer simdUTFFailed description: each key printString.
				self deny: answer isInteger description: each key printString.
				self assert: answer ec equals: each value ]
]

{ #category : 'tests' }
SimdUTFErrorTests >> testCodes [
	self should: [ SimdUTF utf8Decode: #[65 16rF8] ] raise: SimdUTFInvalidUTF8 code: 1 position: 2.
	self should: [ SimdUTF utf8Decode: #[65 16rC3] ] raise: SimdUTFInvalidUTF8 code: 2 position: 2.
	self should: [ SimdUTF utf8Decode: #[65 16rC3 65] ] raise: SimdUTFInvalidUTF8 code: 2 position: 2.
	self should: [ SimdUTF utf8Decode: #[65 16r80] ] raise: SimdUTFInvalidUTF8 code: 3 position: 2.
	self should: [ SimdUTF utf8Decode: #[16rC0 16r80] ] raise: SimdUTFInvalidUTF8 code: 4 position: 1.
	self should: [ SimdUTF utf8Decode: #[16rF4 16r90 16r80 16r80] ] raise: SimdUTFInvalidUTF8 code: 5 position: 1.
	self should: [ SimdUTF utf8Decode: #[16rED 16rA0 16r80] ] raise: SimdUTFInvalidUTF8 code: 6 position: 1.
	self should: [ SimdUTF validateUTF8: #[97 16rED 16rA0 16r80] ] raise: SimdUTFInvalidUTF8 code: 6 position: 2.
	self should: [ SimdUTF utf8CharacterCountOf: #[97 16rFF] ] raise: SimdUTFInvalidUTF8 code: 1 position: 2.
	self should: [ SimdUTF base64Decode: 'QU*D' ] raise: SimdUTFInvalidBase64 code: 7 position: 3.
	self should: [ SimdUTF base64Decode: 'QUJDQ ' ] raise: SimdUTFInvalidBase64 code: 8 position: 5.
	self should: [ SimdUTF base64Decode: 'QR==' ] raise: SimdUTFInvalidBase64 code: 9 position: 4.
	self should: [ SimdUTF utf16LEDecode: #[65 0 66] ] raise: SimdUTFInvalidUTF16 code: 1001 position: 3.
	self should: [ SimdUTF utf8DecodeLatin1: #[97 196 128] ] raise: SimdUTFInvalidCharacter code: 1002 position: 2.
	self should: [ SimdUTF decode: #[0 97 1 0] from: 1 to: 4 encoding: #utf16be result: #latin1 skipBOM: false ] raise: SimdUTFInvalidCharacter code: 1002 position: 3.
	"validity before NOT_LATIN1"
	self should: [ SimdUTF utf8DecodeLatin1: #[196 128 16rFF] ] raise: SimdUTFInvalidUTF8 code: 1 position: 3.
	self assert: (SimdUTF validateUTF8: #[97 98]) equals: #[97 98].
	self deny: (SimdUTF isValidUTF16LE: #[65 0 66]).
	self deny: (SimdUTF isValidUTF16BE: #[16rDC 0]).
	self assert: (SimdUTF isValidUTF16BE: #[16rD8 0 16rDC 0])
]

{ #category : 'tests' }
SimdUTFErrorTests >> testEmptyRanges [
	self assert: (SimdUTF utf8Decode: #[1 2] from: 3 to: 2) equals: ''.
	self assert: (SimdUTF utf8Encode: 'abc' from: 2 to: 1) equals: #[].
	self assert: (SimdUTF utf8Encode: '') equals: #[].
	self assert: (SimdUTF utf16LEDecode: #[]) equals: ''.
	self assert: (SimdUTF base64Encode: #[]) equals: ''.
	self assert: (SimdUTF utf8SizeOf: 'abc' from: 4 to: 3) equals: 0.
	self assert: (SimdUTF isValidUTF8: #[] from: 1 to: 0).
	self assert: (SimdUTF firstNonAsciiIndexIn: 'abc' from: 2 to: 1) equals: 0
]

{ #category : 'tests' }
SimdUTFErrorTests >> testErrors [
	| error |
	error := [ SimdUTF utf8Decode: #[16rC0 16r80] ] on: ZnCharacterEncodingError do: [ :e | e ].
	self assert: error class equals: SimdUTFInvalidUTF8.
	self deny: error isResumable.
	self assert: error messageText equals: 'invalid UTF-8 (OVERLONG) at byte 1'.
	self assert: (error description includesSubstring: 'OVERLONG').
	{
		SimdUTFInvalidUTF8.
		SimdUTFInvalidUTF16.
		SimdUTFInvalidCharacter.
		SimdUTFInvalidBase64 } do: [ :each |
		self assert: (each new code: 5; position: 7; messageText) isString.
		self assert: each new messageText isString.
		self assert: (each new code: 1002; position: 7; description) isString ].
	self assert: (SimdUTFInvalidCharacter new code: 5; position: 2; messageText) equals: 'invalid character (TOO_LARGE) at character 2'.
	self
		assert: ([ SimdUTF base64Decode: (self wide: #( 81 16r20AC )) ] on: SimdUTFInvalidBase64 do: [ :e | e messageText ])
		equals: 'invalid base64 (INVALID_BASE64_CHARACTER) at character 2'
]

{ #category : 'tests' }
SimdUTFErrorTests >> testReadOnlyAndIdenticalDestinations [
	| literal symbol source |
	literal := #[0 0 0 0].
	self should: [ SimdUTF utf8Encode: 'ab' from: 1 to: 2 into: literal at: 1 ] raise: SimdUTFArgumentError.
	self assert: literal equals: #[0 0 0 0].
	symbol := #abcd.
	self should: [ SimdUTF utf8Decode: #[97] from: 1 to: 1 into: symbol at: 1 ] raise: SimdUTFArgumentError.
	self assert: symbol equals: #abcd.
	self
		assert: ([ SimdUTF utf8Encode: 'ab' from: 1 to: 2 into: literal at: 1 ] on: SimdUTFArgumentError do: [ :e | e messageText ])
		equals: 'read-only destination'.
	source := 'abcd' copy.
	self should: [ SimdUTF utf8Encode: source from: 1 to: 2 into: source at: 1 ] raise: SimdUTFArgumentError.
	self assert: source equals: 'abcd'
]

{ #category : 'tests' }
SimdUTFErrorTests >> testSubclassesOfByteArray [
	| bytes destination |
	bytes := (SimdUTFTestBytes new: 3) replaceFrom: 1 to: 3 with: #[97 195 169] startingAt: 1; yourself.
	self assert: (SimdUTF utf8Decode: bytes) equals: (SimdUTF utf8Decode: #[97 195 169]).
	self assert: (SimdUTF base64Encode: bytes) equals: (SimdUTF base64Encode: #[97 195 169]).
	destination := SimdUTFTestBytes new: 4.
	self assert: (SimdUTF utf8Encode: 'aé' from: 1 to: 2 into: destination at: 2) equals: 3.
	self assert: destination asArray equals: #( 0 97 195 169 )
]

{ #category : 'tests' }
SimdUTFErrorTests >> testSubscriptOutOfBounds [
	self should: [ SimdUTF utf8Encode: 'abc' from: 0 to: 2 ] raise: SubscriptOutOfBounds.
	self should: [ SimdUTF utf8Encode: 'abc' from: 1 to: 4 ] raise: SubscriptOutOfBounds.
	self should: [ SimdUTF utf8Encode: 'abc' from: 3 to: 1 ] raise: SubscriptOutOfBounds.
	self should: [ SimdUTF utf8Decode: #[97] from: 1 to: 1 into: (ByteString new: 2) at: 4 ] raise: SubscriptOutOfBounds.
	self should: [ SimdUTF base64Decode: 'QQ==' asWideString from: 2 to: 5 options: 0 lastChunk: 0 ] raise: SubscriptOutOfBounds.
	self should: [ SimdUTF isAscii: 'abc' from: 2 to: 9 ] raise: SubscriptOutOfBounds.
	"an index out of the destination is out of range whatever its parity, a UTF-16 target too"
	#( 0 -2 -1 4 5 6 7 ) do: [ :index |
		self
			should: [ SimdUTF encode: 'A' from: 1 to: 1 encoding: #utf16le bom: false into: (ByteArray new: 2) at: index ]
			raise: SubscriptOutOfBounds.
		self
			should: [ SimdUTF encode: 'A' from: 1 to: 1 encoding: #utf8 bom: false into: (ByteArray new: 2) at: index ]
			raise: SubscriptOutOfBounds ]
]
