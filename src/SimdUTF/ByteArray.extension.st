Extension { #name : 'ByteArray' }

{ #category : '*SimdUTF' }
ByteArray >> simdUTFReplaceFrom: start to: stop with: replacement startingAt: repStart [
	"Write the units repStart on of replacement into my units start to stop, as the plugin writes a destination: into my own bytes, whatever my class overrides (ExternalAddress>>replaceFrom:to:with:startingAt: writes through the address that it holds).  The primitive of ByteArray, else unit by unit"

	<primitive: 105>
	start to: stop do: [ :k | self basicAt: k put: (replacement basicAt: repStart - start + k) ]
]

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
