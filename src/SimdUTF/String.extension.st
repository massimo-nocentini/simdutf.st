Extension { #name : 'String' }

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
