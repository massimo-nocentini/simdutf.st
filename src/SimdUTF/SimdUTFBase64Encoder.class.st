"
I encode and decode base64 with SimdUTF, configured with the selectors of ZnBase64Encoder (but whitespace: and alphabet:), and convert whole buffers: SimdUTF base64Encoder can replace ZnBase64Encoder new where those selectors suffice.  I always skip ASCII white space when decoding, and refuse any other character outside the alphabet.
"
Class {
	#name : 'SimdUTFBase64Encoder',
	#superclass : 'Object',
	#instVars : [
		'url',
		'any',
		'padding',
		'strict',
		'lineLength',
		'lineEnd'
	],
	#category : 'SimdUTF-Facade',
	#package : 'SimdUTF',
	#tag : 'Facade'
}

{ #category : 'initialization' }
SimdUTFBase64Encoder >> initialize [
	"The defaults of ZnBase64Encoder new: the standard alphabet, = padding, strict, no lines"

	super initialize.
	url := false.
	any := false.
	padding := true.
	strict := true.
	lineLength := 0.
	lineEnd := nil
]

{ #category : 'converting' }
SimdUTFBase64Encoder >> encode: aByteArray [
	"A ByteString of the base64 of aByteArray"

	self shouldBeImplemented
]

{ #category : 'converting' }
SimdUTFBase64Encoder >> decode: aString [
	"A ByteArray of the base64 aString"

	self shouldBeImplemented
]

{ #category : 'converting' }
SimdUTFBase64Encoder >> encode: byteStream to: characterStream [
	"Write the base64 of the rest of byteStream on characterStream"

	self shouldBeImplemented
]

{ #category : 'converting' }
SimdUTFBase64Encoder >> decode: characterStream to: byteStream [
	"Write the bytes of the base64 rest of characterStream on byteStream"

	self shouldBeImplemented
]

{ #category : 'converting' }
SimdUTFBase64Encoder >> encode: aByteArray from: start to: stop [
	"A ByteString of the base64 of the bytes start to stop"

	self shouldBeImplemented
]

{ #category : 'converting' }
SimdUTFBase64Encoder >> decode: aString from: start to: stop [
	"A ByteArray of the base64 characters start to stop"

	self shouldBeImplemented
]

{ #category : 'converting' }
SimdUTFBase64Encoder >> encode: aByteArray from: start to: stop into: aByteStringOrArray at: index [
	"Write the base64 of the bytes start to stop from index on; answer the characters written"

	self shouldBeImplemented
]

{ #category : 'converting' }
SimdUTFBase64Encoder >> decode: aString from: start to: stop into: aByteArray at: index [
	"Write the bytes of the base64 characters start to stop from index on; answer the bytes written"

	self shouldBeImplemented
]

{ #category : 'converting' }
SimdUTFBase64Encoder >> encodedSizeOf: n [
	"The characters of the base64 of n bytes"

	self shouldBeImplemented
]

{ #category : 'initialization' }
SimdUTFBase64Encoder >> breakLines [
	"Lines of 76 characters"

	self shouldBeImplemented
]

{ #category : 'initialization' }
SimdUTFBase64Encoder >> breakLinesAt: n [
	"Lines of n characters, a multiple of 4; CRLF unless a line end is set"

	self shouldBeImplemented
]

{ #category : 'initialization' }
SimdUTFBase64Encoder >> lineEndConvention: aSymbol [
	"#cr, #lf or #crlf"

	self shouldBeImplemented
]

{ #category : 'initialization' }
SimdUTFBase64Encoder >> padding: aCharacterOrNil [
	"$= or nil"

	self shouldBeImplemented
]

{ #category : 'initialization' }
SimdUTFBase64Encoder >> noPadding [
	"No padding"

	self shouldBeImplemented
]

{ #category : 'initialization' }
SimdUTFBase64Encoder >> standardAlphabetWith: first and: second [
	"$+ and $/, or $- and $_"

	self shouldBeImplemented
]

{ #category : 'initialization' }
SimdUTFBase64Encoder >> beForURLEncoding [
	"The URL alphabet, no padding, lenient"

	self shouldBeImplemented
]

{ #category : 'initialization' }
SimdUTFBase64Encoder >> beForAnyAlphabet [
	"Decode either alphabet; encode the standard one"

	self shouldBeImplemented
]

{ #category : 'initialization' }
SimdUTFBase64Encoder >> beStrict [
	"The last chunk must be padded, with zero pad bits"

	self shouldBeImplemented
]

{ #category : 'initialization' }
SimdUTFBase64Encoder >> beLenient [
	"The padding of the last chunk is optional"

	self shouldBeImplemented
]
