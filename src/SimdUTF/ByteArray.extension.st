Extension { #name : 'ByteArray' }

{ #category : '*SimdUTF' }
ByteArray >> simdUTFUnits [
	"What SimdUTF reads me as: bytes (a layout fact, which my subclasses share)"

	^ #bytes
]

{ #category : '*SimdUTF' }
ByteArray >> simdUTF8Decoded [
	^ SimdUTF utf8Decode: self
]

{ #category : '*SimdUTF' }
ByteArray >> simdUTF16LEDecoded [
	^ SimdUTF utf16LEDecode: self
]

{ #category : '*SimdUTF' }
ByteArray >> simdUTF16BEDecoded [
	^ SimdUTF utf16BEDecode: self
]

{ #category : '*SimdUTF' }
ByteArray >> simdIsValidUTF8 [
	^ SimdUTF isValidUTF8: self
]

{ #category : '*SimdUTF' }
ByteArray >> simdIsAscii [
	^ SimdUTF isAscii: self
]

{ #category : '*SimdUTF' }
ByteArray >> simdUTF8CharacterCount [
	^ SimdUTF utf8CharacterCountOf: self
]

{ #category : '*SimdUTF' }
ByteArray >> simdBase64Encoded [
	^ SimdUTF base64Encode: self
]

{ #category : '*SimdUTF' }
ByteArray >> simdBase64URLEncoded [
	^ SimdUTF base64URLEncode: self
]
