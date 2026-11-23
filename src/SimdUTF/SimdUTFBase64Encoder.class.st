"
I encode and decode base64 with `SimdUTF`, configured with the selectors of `ZnBase64Encoder` (but `alphabet:`, and `whitespace:` other than `#separator`, which signal `SimdUTFArgumentError`), and convert whole buffers: `SimdUTF base64Encoder` can replace `ZnBase64Encoder new` where those selectors suffice.

I always skip ASCII white space when decoding, and refuse any other character outside the alphabet.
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

	^ self encode: aByteArray from: 1 to: (SimdUTF unitsOf: aByteArray)
]

{ #category : 'converting' }
SimdUTFBase64Encoder >> decode: aString [
	"A ByteArray of the base64 aString"

	^ self decode: aString from: 1 to: (SimdUTF unitsOf: aString)
]

{ #category : 'converting' }
SimdUTFBase64Encoder >> encode: byteStream to: characterStream [
	"Write the base64 of the rest of byteStream on characterStream, converted whole"

	characterStream nextPutAll: (self encode: byteStream upToEnd)
]

{ #category : 'converting' }
SimdUTFBase64Encoder >> decode: characterStream to: byteStream [
	"Write the bytes of the base64 rest of characterStream on byteStream, converted whole"

	byteStream nextPutAll: (self decode: characterStream upToEnd)
]

{ #category : 'converting' }
SimdUTFBase64Encoder >> encode: aByteArray from: start to: stop [
	"A ByteString of the base64 of the bytes start to stop"

	^ SimdUTF
		base64Encode: aByteArray
		from: start
		to: stop
		options: self encodeOptions
		lineLength: lineLength
		lineEnd: self lineEndCode
]

{ #category : 'converting' }
SimdUTFBase64Encoder >> decode: aString from: start to: stop [
	"A ByteArray of the base64 characters start to stop"

	^ SimdUTF
		base64Decode: aString
		from: start
		to: stop
		options: self decodeOptions
		lastChunk: self lastChunk
]

{ #category : 'converting' }
SimdUTFBase64Encoder >> encode: aByteArray from: start to: stop into: aByteStringOrArray at: index [
	"Write the base64 of the bytes start to stop from index on; answer the characters written"

	^ SimdUTF
		base64Encode: aByteArray
		from: start
		to: stop
		options: self encodeOptions
		lineLength: lineLength
		lineEnd: self lineEndCode
		into: aByteStringOrArray
		at: index
]

{ #category : 'converting' }
SimdUTFBase64Encoder >> decode: aString from: start to: stop into: aByteArray at: index [
	"Write the bytes of the base64 characters start to stop from index on; answer the bytes written"

	^ SimdUTF
		base64Decode: aString
		from: start
		to: stop
		options: self decodeOptions
		lastChunk: self lastChunk
		into: aByteArray
		at: index
]

{ #category : 'converting' }
SimdUTFBase64Encoder >> encodedSizeOf: n [
	"The characters of the base64 of n bytes"

	^ SimdUTF base64SizeOf: n options: self encodeOptions lineLength: lineLength lineEnd: self lineEndCode
]

{ #category : 'initialization' }
SimdUTFBase64Encoder >> breakLines [
	"Lines of 76 characters"

	self breakLinesAt: 76
]

{ #category : 'initialization' }
SimdUTFBase64Encoder >> breakLinesAt: n [
	"Lines of n characters, a multiple of 4 (0: no lines); CRLF unless a line end is set, as ZnBase64Encoder"

	(n isInteger and: [ n >= 0 and: [ n \\ 4 = 0 and: [ n < 1073741824 ] ] ]) ifFalse: [
		^ SimdUTFArgumentError signal: 'SimdUTF: the line length is a multiple of 4, not ' , n printString ].
	lineLength := n.
	lineEnd ifNil: [ lineEnd := #crlf ]
]

{ #category : 'initialization' }
SimdUTFBase64Encoder >> lineEndConvention: aSymbol [
	"#cr, #lf or #crlf"

	(#( #cr #lf #crlf ) includes: aSymbol) ifFalse: [
		^ SimdUTFArgumentError signal: 'SimdUTF: the line end is #cr, #lf or #crlf, not ' , aSymbol printString ].
	lineEnd := aSymbol
]

{ #category : 'initialization' }
SimdUTFBase64Encoder >> padding: aCharacterOrNil [
	"$= or nil"

	(aCharacterOrNil isNil or: [ aCharacterOrNil = $= ]) ifFalse: [
		^ SimdUTFArgumentError signal: 'SimdUTF: the padding is $= or nil, not ' , aCharacterOrNil printString ].
	padding := aCharacterOrNil notNil
]

{ #category : 'initialization' }
SimdUTFBase64Encoder >> noPadding [
	"No padding"

	self padding: nil
]

{ #category : 'initialization' }
SimdUTFBase64Encoder >> standardAlphabetWith: first and: second [
	"$+ and $/, or $- and $_; the last alphabet set wins, for decoding too (as ZnBase64Encoder)"

	(first = $+ and: [ second = $/ ]) ifTrue: [
		url := false.
		any := false.
		^ self ].
	(first = $- and: [ second = $_ ]) ifTrue: [
		url := true.
		any := false.
		^ self ].
	^ SimdUTFArgumentError signal: 'SimdUTF: the alphabet ends with $+ $/ or $- $_'
]

{ #category : 'initialization' }
SimdUTFBase64Encoder >> alphabet: aString [
	"Custom alphabets are not offered: only those of standardAlphabetWith:and:"

	^ SimdUTFArgumentError signal: 'SimdUTF: no custom base64 alphabet; use standardAlphabetWith:and:'
]

{ #category : 'initialization' }
SimdUTFBase64Encoder >> whitespace: aSymbolOrNil [
	"#separator, which I always do: ASCII white space (space, tab, LF, FF, CR) is skipped when decoding.  nil (no white space) and #any (any character outside the alphabet) are not offered"

	aSymbolOrNil == #separator ifTrue: [ ^ self ].
	^ SimdUTFArgumentError signal:
		'SimdUTF: base64 always skips ASCII white space and refuses any other character; whitespace: takes only #separator, not '
		, aSymbolOrNil printString
]

{ #category : 'initialization' }
SimdUTFBase64Encoder >> beForURLEncoding [
	"The URL alphabet, no padding, lenient; the last alphabet set wins, for decoding too"

	url := true.
	any := false.
	padding := false.
	strict := false
]

{ #category : 'initialization' }
SimdUTFBase64Encoder >> beForAnyAlphabet [
	"Decode either alphabet; encode the standard one.  An alphabet set later (standardAlphabetWith:and:, beForURLEncoding) takes its place"

	any := true.
	url := false
]

{ #category : 'initialization' }
SimdUTFBase64Encoder >> beStrict [
	"The last chunk must be padded, with zero pad bits"

	strict := true
]

{ #category : 'initialization' }
SimdUTFBase64Encoder >> beLenient [
	"The padding of the last chunk is optional"

	strict := false
]

{ #category : 'private' }
SimdUTFBase64Encoder >> encodeOptions [
	"The base64 options of an encode: 0 standard padded, 1 URL unpadded, 2 standard unpadded, 3 URL padded"

	^ url
		ifTrue: [ padding ifTrue: [ SimdUTF base64URLPadded ] ifFalse: [ SimdUTF base64URL ] ]
		ifFalse: [ padding ifTrue: [ SimdUTF base64Standard ] ifFalse: [ SimdUTF base64StandardNoPadding ] ]
]

{ #category : 'private' }
SimdUTFBase64Encoder >> decodeOptions [
	"The base64 options of a decode: 0 standard, 1 URL, 8 either"

	any ifTrue: [ ^ SimdUTF base64Any ].
	^ url
		ifTrue: [ SimdUTF base64URL ]
		ifFalse: [ SimdUTF base64Standard ]
]

{ #category : 'private' }
SimdUTFBase64Encoder >> lastChunk [
	^ strict
		ifTrue: [ SimdUTF lastChunkStrict ]
		ifFalse: [ SimdUTF lastChunkLoose ]
]

{ #category : 'private' }
SimdUTFBase64Encoder >> lineEndCode [
	"0 LF, 1 CR, 2 CRLF"

	lineEnd == #cr ifTrue: [ ^ SimdUTF lineEndCR ].
	lineEnd == #crlf ifTrue: [ ^ SimdUTF lineEndCRLF ].
	^ SimdUTF lineEndLF
]
