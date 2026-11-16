Extension { #name : 'String' }

{ #category : '*SimdUTF' }
String >> simdUTFReplaceFrom: start to: stop with: replacement startingAt: repStart [
	"Write the units repStart on of replacement into my units start to stop, as the plugin writes a destination: into my own units, whatever my class overrides.  The primitive, else unit by unit"

	<primitive: 105>
	start to: stop do: [ :k | self basicAt: k put: (replacement basicAt: repStart - start + k) ]
]

{ #category : '*SimdUTF' }
String >> simdUTF8Encoded [
	^ SimdUTF utf8Encode: self
]

{ #category : '*SimdUTF' }
String >> simdUTF8Size [
	^ SimdUTF utf8SizeOf: self
]

{ #category : '*SimdUTF' }
String >> simdUTF16LEEncoded [
	^ SimdUTF utf16LEEncode: self
]

{ #category : '*SimdUTF' }
String >> simdUTF16BEEncoded [
	^ SimdUTF utf16BEEncode: self
]

{ #category : '*SimdUTF' }
String >> simdIsAscii [
	^ SimdUTF isAscii: self
]

{ #category : '*SimdUTF' }
String >> simdBase64Decoded [
	^ SimdUTF base64Decode: self
]

{ #category : '*SimdUTF' }
String >> simdBase64URLDecoded [
	^ SimdUTF base64URLDecode: self
]
