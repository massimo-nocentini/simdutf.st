"
I am the API of SimdUTF, on my class side only: transcoding between UTF-8, UTF-16LE, UTF-16BE, Latin-1 and UTF-32, validation and base64, with exact sizes, absolute positions in the errors, and no state between calls.

Each public method calls a backend, which answers as the primitives of the SimdUTFPlugin answer (`docs/SimdUTF.md`, Primitive contract):

- `SimdUTFPrimitives` with the plugin,
- `SimdUTFLibrary` (the package `SimdUTF-FFI`) without it for inputs of at least `SimdUTFLibrary minimumUnits` units,
- else `SimdUTFSmalltalk`.

The choice is made once a session.
"
Class {
	#name : 'SimdUTF',
	#superclass : 'Object',
	#classVars : [
		'SessionToken',
		'PluginInfo',
		'Primary',
		'Library',
		'LibraryProbed',
		'TestHooks'
	],
	#category : 'SimdUTF-Facade',
	#package : 'SimdUTF',
	#tag : 'Facade'
}

{ #category : 'encodings' }
SimdUTF class >> encodingUTF8 [
	"SU_ENC_UTF8"

	^ 0
]

{ #category : 'encodings' }
SimdUTF class >> encodingLatin1 [
	"SU_ENC_LATIN1"

	^ 1
]

{ #category : 'encodings' }
SimdUTF class >> encodingUTF32 [
	"SU_ENC_UTF32"

	^ 2
]

{ #category : 'encodings' }
SimdUTF class >> encodingUTF16LE [
	"SU_ENC_UTF16LE"

	^ 3
]

{ #category : 'encodings' }
SimdUTF class >> encodingUTF16BE [
	"SU_ENC_UTF16BE"

	^ 4
]

{ #category : 'flags' }
SimdUTF class >> flagBOM [
	"SU_F_BOM: encode writes a BOM first; decode and measure-decoded skip one leading U+FEFF"

	^ 8
]

{ #category : 'flags' }
SimdUTF class >> flagWide [
	"SU_F_WIDE: decode always answers an instance of the WideString class"

	^ 16
]

{ #category : 'flags' }
SimdUTF class >> flagLatin1 [
	"SU_F_LATIN1: decode always answers a ByteString; a character beyond U+00FF is error 1002"

	^ 32
]

{ #category : 'flags' }
SimdUTF class >> opEncoded [
	"SU_OP_ENCODED: measure the bytes of an encoding"

	^ 0
]

{ #category : 'flags' }
SimdUTF class >> opDecoded [
	"SU_OP_DECODED: measure the characters of a decode, as chars * 2 + wide"

	^ 64
]

{ #category : 'flags' }
SimdUTF class >> opBase64 [
	"SU_OP_BASE64: measure the bytes of a base64 decode"

	^ 128
]

{ #category : 'flags' }
SimdUTF class >> opValid [
	"SU_OP_VALID: validate an encoding"

	^ 0
]

{ #category : 'flags' }
SimdUTF class >> opAscii [
	"SU_OP_ASCII: validate ASCII"

	^ 64
]

{ #category : 'base64' }
SimdUTF class >> base64Standard [
	"SU_B64_STANDARD: +/ with = padding"

	^ 0
]

{ #category : 'base64' }
SimdUTF class >> base64URL [
	"SU_B64_URL: -_ without padding"

	^ 1
]

{ #category : 'base64' }
SimdUTF class >> base64StandardNoPadding [
	"SU_B64_STANDARD_NO_PADDING: +/ without padding"

	^ 2
]

{ #category : 'base64' }
SimdUTF class >> base64URLPadded [
	"SU_B64_URL_PADDED: -_ with = padding"

	^ 3
]

{ #category : 'base64' }
SimdUTF class >> base64Any [
	"SU_B64_ANY: decode either alphabet"

	^ 8
]

{ #category : 'base64' }
SimdUTF class >> lastChunkLoose [
	"SU_CHUNK_LOOSE: the padding of the last chunk is optional"

	^ 0
]

{ #category : 'base64' }
SimdUTF class >> lastChunkStrict [
	"SU_CHUNK_STRICT: the padding of the last chunk is required, and its pad bits zero"

	^ 1
]

{ #category : 'base64' }
SimdUTF class >> lineEndLF [
	"SU_EOL_LF"

	^ 0
]

{ #category : 'base64' }
SimdUTF class >> lineEndCR [
	"SU_EOL_CR"

	^ 1
]

{ #category : 'base64' }
SimdUTF class >> lineEndCRLF [
	"SU_EOL_CRLF"

	^ 2
]

{ #category : 'accessing' }
SimdUTF class >> protocol [
	"SU_PROTOCOL: the protocol of the primitives (primitiveInfo answers it first) and of the library"

	^ 1
]


{ #category : 'utf-8' }
SimdUTF class >> utf8Encode: aString [
	"A ByteArray of the UTF-8 of aString"

	^ self runEncode: aString from: 1 to: (self unitsOf: aString) flags: 0 into: nil at: 1
]

{ #category : 'utf-8' }
SimdUTF class >> utf8Encode: aString from: start to: stop [
	"A ByteArray of the UTF-8 of the characters start to stop of aString"

	^ self runEncode: aString from: start to: stop flags: 0 into: nil at: 1
]

{ #category : 'utf-8' }
SimdUTF class >> utf8Encode: aString from: start to: stop into: aByteArray at: index [
	"Write the UTF-8 of the characters start to stop of aString into aByteArray from index on; answer the bytes written"

	^ self runEncode: aString from: start to: stop flags: 0 into: aByteArray at: index
]

{ #category : 'utf-8' }
SimdUTF class >> utf8SizeOf: aString [
	"The exact bytes of the UTF-8 of aString"

	^ self runMeasure: aString from: 1 to: (self unitsOf: aString) flags: 0 input: #characters
]

{ #category : 'utf-8' }
SimdUTF class >> utf8SizeOf: aString from: start to: stop [
	"The exact bytes of the UTF-8 of the characters start to stop of aString"

	^ self runMeasure: aString from: start to: stop flags: 0 input: #characters
]

{ #category : 'utf-8' }
SimdUTF class >> utf8Decode: bytes [
	"The narrowest String of the UTF-8 bytes; every U+FEFF is kept"

	^ self runDecode: bytes from: 1 to: (self unitsOf: bytes) flags: 0 into: nil at: 1
]

{ #category : 'utf-8' }
SimdUTF class >> utf8Decode: bytes from: start to: stop [
	"The narrowest String of the UTF-8 bytes start to stop"

	^ self runDecode: bytes from: start to: stop flags: 0 into: nil at: 1
]

{ #category : 'utf-8' }
SimdUTF class >> utf8DecodeSkippingBOM: bytes [
	"The narrowest String of the UTF-8 bytes, without one leading U+FEFF"

	^ self runDecode: bytes from: 1 to: (self unitsOf: bytes) flags: self flagBOM into: nil at: 1
]

{ #category : 'utf-8' }
SimdUTF class >> utf8DecodeWide: bytes [
	"A WideString of the UTF-8 bytes"

	^ self runDecode: bytes from: 1 to: (self unitsOf: bytes) flags: self flagWide into: nil at: 1
]

{ #category : 'utf-8' }
SimdUTF class >> utf8DecodeLatin1: bytes [
	"A ByteString of the UTF-8 bytes; SimdUTFInvalidCharacter (1002) beyond U+00FF"

	^ self runDecode: bytes from: 1 to: (self unitsOf: bytes) flags: self flagLatin1 into: nil at: 1
]

{ #category : 'utf-8' }
SimdUTF class >> utf8Decode: bytes from: start to: stop into: aString at: index [
	"Write the characters of the UTF-8 bytes start to stop into aString from index on; answer the characters written"

	^ self runDecode: bytes from: start to: stop flags: 0 into: aString at: index
]

{ #category : 'utf-8' }
SimdUTF class >> utf8CharacterCountOf: bytes [
	"The characters of the UTF-8 bytes"

	^ (self runMeasure: bytes from: 1 to: (self unitsOf: bytes) flags: self opDecoded input: #utf8) // 2
]

{ #category : 'utf-8' }
SimdUTF class >> utf8CharacterCountOf: bytes from: start to: stop [
	"The characters of the UTF-8 bytes start to stop"

	^ (self runMeasure: bytes from: start to: stop flags: self opDecoded input: #utf8) // 2
]

{ #category : 'utf-16' }
SimdUTF class >> utf16LEEncode: aString [
	"A ByteArray of the UTF-16LE of aString, without BOM"

	^ self runEncode: aString from: 1 to: (self unitsOf: aString) flags: self encodingUTF16LE into: nil at: 1
]

{ #category : 'utf-16' }
SimdUTF class >> utf16BEEncode: aString [
	"A ByteArray of the UTF-16BE of aString, without BOM"

	^ self runEncode: aString from: 1 to: (self unitsOf: aString) flags: self encodingUTF16BE into: nil at: 1
]

{ #category : 'utf-16' }
SimdUTF class >> utf16SizeOf: aString [
	"The exact bytes of the UTF-16 of aString"

	^ self runMeasure: aString from: 1 to: (self unitsOf: aString) flags: self encodingUTF16LE input: #characters
]

{ #category : 'utf-16' }
SimdUTF class >> utf16LEDecode: bytes [
	"The narrowest String of the UTF-16LE bytes (a BOM is U+FEFF)"

	^ self runDecode: bytes from: 1 to: (self unitsOf: bytes) flags: self encodingUTF16LE into: nil at: 1
]

{ #category : 'utf-16' }
SimdUTF class >> utf16BEDecode: bytes [
	"The narrowest String of the UTF-16BE bytes (a BOM is U+FEFF)"

	^ self runDecode: bytes from: 1 to: (self unitsOf: bytes) flags: self encodingUTF16BE into: nil at: 1
]

{ #category : 'converting' }
SimdUTF class >> encode: aString from: start to: stop encoding: anEncoding bom: aBoolean [
	"A ByteArray of the characters start to stop of aString in anEncoding, #utf8, #utf16le or #utf16be, with a BOM first when aBoolean"

	^ self
		runEncode: aString
		from: start
		to: stop
		flags: (self flagsFor: anEncoding bom: aBoolean)
		into: nil
		at: 1
]

{ #category : 'converting' }
SimdUTF class >> encode: aString from: start to: stop encoding: anEncoding bom: aBoolean into: aByteArray at: index [
	"Write the encoding of the characters start to stop of aString into aByteArray from index on; answer the bytes written"

	^ self
		runEncode: aString
		from: start
		to: stop
		flags: (self flagsFor: anEncoding bom: aBoolean)
		into: aByteArray
		at: index
]

{ #category : 'converting' }
SimdUTF class >> decode: bytes from: start to: stop encoding: anEncoding result: aSymbol skipBOM: aBoolean [
	"A String of the bytes start to stop in anEncoding: the narrowest, a WideString or a ByteString, as aSymbol says (#narrowest, #wide, #latin1)"

	| result |
	result := aSymbol == #narrowest
		ifTrue: [ 0 ]
		ifFalse: [
			aSymbol == #wide
				ifTrue: [ self flagWide ]
				ifFalse: [ aSymbol == #latin1 ifTrue: [ self flagLatin1 ] ] ].
	result ifNil: [
		^ SimdUTFArgumentError signal: 'SimdUTF: the result is #narrowest, #wide or #latin1, not ' , aSymbol printString ].
	^ self
		runDecode: bytes
		from: start
		to: stop
		flags: (self flagsFor: anEncoding bom: aBoolean) + result
		into: nil
		at: 1
]

{ #category : 'converting' }
SimdUTF class >> decode: bytes from: start to: stop encoding: anEncoding skipBOM: aBoolean into: aString at: index [
	"Write the characters of the bytes start to stop in anEncoding into aString from index on; answer the characters written"

	^ self
		runDecode: bytes
		from: start
		to: stop
		flags: (self flagsFor: anEncoding bom: aBoolean)
		into: aString
		at: index
]

{ #category : 'converting' }
SimdUTF class >> sizeOf: aString from: start to: stop encoding: anEncoding bom: aBoolean [
	"The exact bytes of the characters start to stop of aString in anEncoding"

	^ self
		runMeasure: aString
		from: start
		to: stop
		flags: (self flagsFor: anEncoding bom: aBoolean)
		input: #characters
]

{ #category : 'validation' }
SimdUTF class >> isValidUTF8: bytes [
	"Whether bytes are valid UTF-8"

	^ (self verdictOn: bytes from: 1 to: (self unitsOf: bytes) flags: 0) = 0
]

{ #category : 'validation' }
SimdUTF class >> isValidUTF8: bytes from: start to: stop [
	"Whether the bytes start to stop are valid UTF-8"

	^ (self verdictOn: bytes from: start to: stop flags: 0) = 0
]

{ #category : 'validation' }
SimdUTF class >> validateUTF8: bytes [
	"Answer bytes, or signal SimdUTFInvalidUTF8"

	^ self validateUTF8: bytes from: 1 to: (self unitsOf: bytes)
]

{ #category : 'validation' }
SimdUTF class >> validateUTF8: bytes from: start to: stop [
	"Answer bytes, or signal SimdUTFInvalidUTF8 for the bytes start to stop"

	| r |
	r := self verdictOn: bytes from: start to: stop flags: 0.
	r = 0 ifTrue: [ ^ bytes ].
	^ self resolve: r input: #utf8 units: bytes size retry: nil
]

{ #category : 'validation' }
SimdUTF class >> isValidUTF16LE: bytes [
	"Whether bytes are valid UTF-16LE (an odd size is not)"

	^ (self verdictOn: bytes from: 1 to: (self unitsOf: bytes) flags: self encodingUTF16LE) = 0
]

{ #category : 'validation' }
SimdUTF class >> isValidUTF16BE: bytes [
	"Whether bytes are valid UTF-16BE (an odd size is not)"

	^ (self verdictOn: bytes from: 1 to: (self unitsOf: bytes) flags: self encodingUTF16BE) = 0
]

{ #category : 'validation' }
SimdUTF class >> isValidUTF32: aString [
	"Whether every character of aString is a Unicode scalar value (always true for a ByteString)"

	self characterSource: aString.
	aString simdUTFUnits == #latin1 ifTrue: [ ^ true ].
	^ (self verdictOn: aString from: 1 to: aString size flags: self encodingUTF32) = 0
]

{ #category : 'validation' }
SimdUTF class >> isAscii: bytesOrString [
	"Whether every unit of bytesOrString is below 128"

	self anySource: bytesOrString.
	^ (self verdictOn: bytesOrString from: 1 to: bytesOrString size flags: self opAscii) = 0
]

{ #category : 'validation' }
SimdUTF class >> isAscii: bytesOrString from: start to: stop [
	"Whether every unit start to stop of bytesOrString is below 128"

	^ (self verdictOn: bytesOrString from: start to: stop flags: self opAscii) = 0
]

{ #category : 'validation' }
SimdUTF class >> firstNonAsciiIndexIn: bytesOrString [
	"The index of the first unit of bytesOrString at or above 128, or 0"

	self anySource: bytesOrString.
	^ self firstNonAsciiIndexIn: bytesOrString from: 1 to: bytesOrString size
]

{ #category : 'validation' }
SimdUTF class >> firstNonAsciiIndexIn: bytesOrString from: start to: stop [
	"The absolute index of the first unit start to stop at or above 128, or 0"

	| r |
	r := self verdictOn: bytesOrString from: start to: stop flags: self opAscii.
	^ r = 0
		ifTrue: [ 0 ]
		ifFalse: [ r negated bitShift: -12 ]
]

{ #category : 'base64' }
SimdUTF class >> base64Encode: bytes [
	"A ByteString of the base64 of bytes: standard alphabet, = padding, no lines"

	^ self
		runBase64Encode: bytes
		from: 1
		to: (self unitsOf: bytes)
		options: self base64Standard
		lineLength: 0
		lineEnd: self lineEndLF
		into: nil
		at: 1
]

{ #category : 'base64' }
SimdUTF class >> base64URLEncode: bytes [
	"A ByteString of the base64 of bytes: URL alphabet, no padding"

	^ self
		runBase64Encode: bytes
		from: 1
		to: (self unitsOf: bytes)
		options: self base64URL
		lineLength: 0
		lineEnd: self lineEndLF
		into: nil
		at: 1
]

{ #category : 'base64' }
SimdUTF class >> base64Decode: aString [
	"A ByteArray of the base64 aString: standard alphabet, strict, ASCII white space skipped"

	^ self
		runBase64Decode: aString
		from: 1
		to: (self unitsOf: aString)
		options: self base64Standard
		lastChunk: self lastChunkStrict
		into: nil
		at: 1
]

{ #category : 'base64' }
SimdUTF class >> base64URLDecode: aString [
	"A ByteArray of the base64 aString: URL alphabet, loose"

	^ self
		runBase64Decode: aString
		from: 1
		to: (self unitsOf: aString)
		options: self base64URL
		lastChunk: self lastChunkLoose
		into: nil
		at: 1
]

{ #category : 'base64' }
SimdUTF class >> base64Encode: bytes from: start to: stop options: options lineLength: lineLength lineEnd: lineEnd [
	"A ByteString of the base64 of the bytes start to stop"

	^ self
		runBase64Encode: bytes
		from: start
		to: stop
		options: options
		lineLength: lineLength
		lineEnd: lineEnd
		into: nil
		at: 1
]

{ #category : 'base64' }
SimdUTF class >> base64Encode: bytes from: start to: stop options: options lineLength: lineLength lineEnd: lineEnd into: aByteStringOrArray at: index [
	"Write the base64 of the bytes start to stop from index on; answer the characters written"

	^ self
		runBase64Encode: bytes
		from: start
		to: stop
		options: options
		lineLength: lineLength
		lineEnd: lineEnd
		into: aByteStringOrArray
		at: index
]

{ #category : 'base64' }
SimdUTF class >> base64Decode: aString from: start to: stop options: options lastChunk: mode [
	"A ByteArray of the base64 characters start to stop of aString"

	^ self
		runBase64Decode: aString
		from: start
		to: stop
		options: options
		lastChunk: mode
		into: nil
		at: 1
]

{ #category : 'base64' }
SimdUTF class >> base64Decode: aString from: start to: stop options: options lastChunk: mode into: aByteArray at: index [
	"Write the bytes of the base64 characters start to stop of aString from index on; answer the bytes written"

	^ self
		runBase64Decode: aString
		from: start
		to: stop
		options: options
		lastChunk: mode
		into: aByteArray
		at: index
]

{ #category : 'base64' }
SimdUTF class >> base64SizeOf: n options: options lineLength: lineLength lineEnd: lineEnd [
	"The characters of the base64 of n bytes (su_base64_encoded_size)"

	((n isInteger and: [ n >= 0 ])
		and: [ (options isInteger and: [ options between: 0 and: 3 ])
		and: [ (lineLength isInteger and: [ lineLength = 0 or: [ lineLength > 0 and: [ lineLength \\ 4 = 0 and: [ lineLength < 1073741824 ] ] ] ])
		and: [ lineEnd isInteger and: [ lineEnd between: 0 and: 2 ] ] ] ])
			ifFalse: [ ^ SimdUTFArgumentError signal: 'SimdUTF: bad base64 size arguments' ].
	^ SimdUTFSmalltalk base64SizeOf: n options: options lineLength: lineLength lineEnd: lineEnd
]

{ #category : 'base64' }
SimdUTF class >> base64Encoder [
	"A configurable base64 encoder, as ZnBase64Encoder new"

	^ SimdUTFBase64Encoder new
]

{ #category : 'backend' }
SimdUTF class >> backend [
	"What a large input goes through: #plugin, #ffi or #smalltalk"

	| backend |
	backend := self backendFor: SmallInteger maxVal.
	backend == SimdUTFPrimitives ifTrue: [ ^ #plugin ].
	backend == SimdUTFSmalltalk ifTrue: [ ^ #smalltalk ].
	^ #ffi
]

{ #category : 'backend' }
SimdUTF class >> pluginAvailable [
	"Whether the SimdUTFPlugin is used"

	self checkSession.
	^ PluginInfo notNil
]

{ #category : 'backend' }
SimdUTF class >> pluginInfo [
	"What primitiveInfo answered, or nil without the plugin"

	self checkSession.
	^ PluginInfo
]

{ #category : 'backend' }
SimdUTF class >> implementationName [
	"The simdutf kernel of the plugin, else of the library, else smalltalk"

	self checkSession.
	PluginInfo ifNotNil: [ :info | ^ info at: 4 ].
	^ (self libraryAnswer: #implementationName) ifNil: [ 'smalltalk' ]
]

{ #category : 'backend' }
SimdUTF class >> simdutfVersion [
	"The version of simdutf, 9.4.0, or nil"

	self checkSession.
	PluginInfo ifNotNil: [ :info | ^ info at: 3 ].
	^ self libraryAnswer: #simdutfVersion
]

{ #category : 'backend' }
SimdUTF class >> forcedImplementation [
	"nil, the honoured SIMDUTF_FORCE_IMPLEMENTATION, or refused <value>"

	self checkSession.
	PluginInfo ifNotNil: [ :info | ^ info at: 7 ].
	^ (self libraryAnswer: #forcedImplementation) ifNotNil: [ :forced | forced ifEmpty: [ nil ] ]
]

{ #category : 'backend' }
SimdUTF class >> resetBackend [
	"Forget the choice of the backend, which is made again at the next call: ask the plugin, and leave the library to be probed when an input reaches its minimumUnits"

	| info |
	SessionToken := Smalltalk session.
	info := (self testHook: #pluginMissing) == true ifFalse: [ SimdUTFPrimitives primInfo ].
	PluginInfo := (info isArray and: [
		info size >= 7 and: [ info first = self protocol and: [ (info at: 4) ~= 'unsupported' ] ] ])
			ifTrue: [ info ].
	Primary := (self testHook: #backend) ifNil: [ PluginInfo ifNotNil: [ SimdUTFPrimitives ] ].
	Library := nil.
	LibraryProbed := false
]

{ #category : 'test hooks' }
SimdUTF class >> testHook: aSymbol [
	^ TestHooks ifNotNil: [ :hooks | hooks at: aSymbol ifAbsent: [ nil ] ]
]

{ #category : 'test hooks' }
SimdUTF class >> testHook: aSymbol value: anObject [
	"Set the test hook aSymbol (#backend, #pluginMissing, #fallbackMissing) to anObject, nil removing it, and forget the choice of the backend.  #backend: an object answering the backend protocol, used for every input; #pluginMissing (true): as if the plugin were absent; #fallbackMissing (true): as if SimdUTF-FFI were not loaded"

	TestHooks ifNil: [ TestHooks := Dictionary new ].
	anObject
		ifNil: [ TestHooks removeKey: aSymbol ifAbsent: [ ] ]
		ifNotNil: [ TestHooks at: aSymbol put: anObject ].
	TestHooks isEmpty ifTrue: [ TestHooks := nil ].
	SessionToken := nil
]

{ #category : 'private' }
SimdUTF class >> backendFor: units [
	"The backend for a source of units units: the hook #backend or the plugin, else the library for at least its minimumUnits units, else SimdUTFSmalltalk"

	SessionToken == Smalltalk session ifFalse: [ self resetBackend ].
	Primary ifNotNil: [ :backend | ^ backend ].
	(LibraryProbed and: [ Library isNil ]) ifTrue: [ ^ SimdUTFSmalltalk ].
	^ (units >= self libraryMinimumUnits and: [ self library notNil ])
		ifTrue: [ Library ]
		ifFalse: [ SimdUTFSmalltalk ]
]

{ #category : 'private' }
SimdUTF class >> checkSession [
	SessionToken == Smalltalk session ifFalse: [ self resetBackend ]
]

{ #category : 'private' }
SimdUTF class >> library [
	"SimdUTFLibrary when it is loaded and available, probed once a session, else nil"

	self checkSession.
	LibraryProbed ifTrue: [ ^ Library ].
	LibraryProbed := true.
	(self testHook: #fallbackMissing) == true ifTrue: [ ^ Library := nil ].
	^ Library := (self environment at: #SimdUTFLibrary ifAbsent: [ nil ]) ifNotNil: [ :library |
		library isAvailable ifTrue: [ library ] ]
]

{ #category : 'private' }
SimdUTF class >> libraryAnswer: aSelector [
	"What the library answers to aSelector, or nil without it"

	^ self library ifNotNil: [ :library |
		(library respondsTo: aSelector) ifTrue: [ library perform: aSelector ] ]
]

{ #category : 'private' }
SimdUTF class >> libraryMinimumUnits [
	"The units from which the library is worth its callouts; without SimdUTF-FFI, never"

	^ (Library ifNil: [ self environment at: #SimdUTFLibrary ifAbsent: [ nil ] ])
		ifNil: [ SmallInteger maxVal ]
		ifNotNil: [ :library | library minimumUnits ]
]

{ #category : 'private' }
SimdUTF class >> roomFor: bytes [
	"Make room in old space for an object of bytes bytes, as SimdJSONLibrary>>roomFor:: when the free old space is under twice its size (plus 4 MiB), grow the memory by that much.  new: of an object that does not fit collects all the garbage first (handleFailingBasicNew:), where the plugin, which allocates in the VM, grows the memory"

	| free room |
	bytes < 1048576 ifTrue: [ ^ self ].
	room := 2 * bytes + 4194304.
	free := Smalltalk vm parameterAt: 54.
	(free isInteger and: [ free < room ]) ifTrue: [ self growMemoryBy: room ]
]

{ #category : 'private' }
SimdUTF class >> growMemoryBy: bytes [
	"Whether the memory grew by at least bytes: growMemoryByAtLeast: signals OutOfMemory when it cannot, which is no error here (old space has a maximum, in WebAssembly its window; the caller collects the garbage instead, or the allocation does)"

	^ [
	  Smalltalk growMemoryByAtLeast: bytes.
	  true ]
		on: OutOfMemory
		do: [ :error | error return: false ]
]

{ #category : 'private' }
SimdUTF class >> resolve: answer input: aSymbol units: n retry: aBlock [
	"The answer of a public method for the answer of a backend: a result, or a signal, after one retry on a missing module and at most two on OVER_BUDGET.  aSymbol says what the source holds (#utf8, #utf16, #characters, #base64), which names the error class (#wideBase64: base64 in a WideString, whose positions count characters); #verdict answers an error word instead of signalling it.
	OVER_BUDGET: the backend could not allocate its result, and the VM collected no garbage for it.  The first time, the memory grows by the payload and 1 MiB (a failed allocation in old space means no free chunk is large enough) and the call is made again.  When the memory cannot grow (old space has a maximum, as in WebAssembly, where it must stay in its window), or when the call answers OVER_BUDGET again, all the garbage is collected and the call is made a last time.  OVER_BUDGET after the collection is OutOfMemory"

	| r word status code payload grown collected reset error |
	r := answer.
	grown := collected := reset := false.
	[ r simdUTFFailed ] whileTrue: [
		r isInteger
			ifFalse: [
				(r isNotFound and: [ reset not ]) ifFalse: [ ^ self signalFailure: r ].
				reset := true.
				self resetBackend.
				r := aBlock value: (self backendFor: n) ]
			ifTrue: [
				word := r negated.
				status := word bitAnd: 3.
				code := (word bitShift: -2) bitAnd: 1023.
				payload := word bitShift: -12.
				status = 1 ifTrue: [
					collected ifTrue: [ ^ OutOfMemory signal ].
					(grown or: [ (self growMemoryBy: payload + 1048576) not ]) ifTrue: [
						collected := true.
						Smalltalk garbageCollect ].
					grown := true.
					r := aBlock value: (self backendFor: n) ].
				status = 2 ifTrue: [
					aSymbol == #verdict ifTrue: [ ^ r ].
					error := (self errorClassFor: code input: aSymbol) new
						code: code;
						position: payload;
						yourself.
					aSymbol == #wideBase64 ifTrue: [
						error messageText: error errorKind , ' (' , error codeName , ') at character ' , payload printString ].
					^ error signal ].
				status = 3 ifTrue: [
					^ SimdUTFOutputTooSmall new
						needed: payload;
						signal ].
				status = 0 ifTrue: [ ^ SimdUTFArgumentError signal: 'SimdUTF: backend answered ' , r printString ] ] ].
	^ r
]

{ #category : 'private' }
SimdUTF class >> errorClassFor: code input: aSymbol [
	"The class of the error with code on an input of the kind aSymbol"

	code = 1001 ifTrue: [ ^ SimdUTFInvalidUTF16 ].
	code = 1002 ifTrue: [ ^ SimdUTFInvalidCharacter ].
	(code between: 7 and: 9) ifTrue: [ ^ SimdUTFInvalidBase64 ].
	aSymbol == #utf8 ifTrue: [ ^ SimdUTFInvalidUTF8 ].
	aSymbol == #utf16 ifTrue: [ ^ SimdUTFInvalidUTF16 ].
	(aSymbol == #base64 or: [ aSymbol == #wideBase64 ]) ifTrue: [ ^ SimdUTFInvalidBase64 ].
	^ SimdUTFInvalidCharacter
]

{ #category : 'private' }
SimdUTF class >> signalFailure: aFailure [
	"Signal what a failed backend call means for the caller"

	aFailure ec == #'bad index' ifTrue: [ ^ SubscriptOutOfBounds signal: 'SimdUTF: start, stop or index out of range' ].
	aFailure ec == #'no modification' ifTrue: [ ^ SimdUTFArgumentError signal: 'read-only destination' ].
	^ SimdUTFArgumentError signal: 'SimdUTF: ' , aFailure ec printString
]

{ #category : 'private' }
SimdUTF class >> characterSource: anObject [
	"Signal SimdUTFArgumentError unless anObject is a source of characters (simdUTFUnits #latin1 or #utf32)"

	| units |
	units := anObject simdUTFUnits.
	(units == #latin1 or: [ units == #utf32 ]) ifFalse: [
		SimdUTFArgumentError signal: 'SimdUTF: not a String: ' , anObject class name ]
]

{ #category : 'private' }
SimdUTF class >> byteSource: anObject [
	"Signal SimdUTFArgumentError unless anObject is a source of bytes (simdUTFUnits #bytes or #latin1)"

	| units |
	units := anObject simdUTFUnits.
	(units == #bytes or: [ units == #latin1 ]) ifFalse: [
		SimdUTFArgumentError signal: 'SimdUTF: not a ByteArray or a ByteString: ' , anObject class name ]
]

{ #category : 'private' }
SimdUTF class >> unitsOf: anObject [
	"The size of anObject, which a convenience asks before the kind of anObject is checked: SimdUTFArgumentError when SimdUTF reads no object of its kind (nil, 42, Object new would signal another Error, not indexable)"

	self anySource: anObject.
	^ anObject size
]

{ #category : 'private' }
SimdUTF class >> anySource: anObject [
	"Signal SimdUTFArgumentError unless SimdUTF reads anObject (simdUTFUnits not nil)"

	anObject simdUTFUnits ifNil: [
		SimdUTFArgumentError signal: 'SimdUTF: not a ByteArray or a String: ' , anObject class name ]
]

{ #category : 'private' }
SimdUTF class >> destination: destOrNil [
	"Signal SimdUTFArgumentError unless destOrNil is nil or of a kind that simdUTFUnits names: the primitive would take any other byte or word object (a WordArray), SimdUTFSmalltalk and SimdUTFLibrary would not, and the facade answers alike on every backend"

	(destOrNil notNil and: [ destOrNil simdUTFUnits isNil ]) ifTrue: [
		SimdUTFArgumentError signal: 'SimdUTF: not a ByteArray or a String: ' , destOrNil class name ]
]

{ #category : 'private' }
SimdUTF class >> flagsFor: anEncoding bom: aBoolean [
	"The flags of an encoding (#utf8, #utf16le, #utf16be), with SU_F_BOM when aBoolean"

	| encoding |
	encoding := #( #utf8 #utf16le #utf16be ) indexOf: anEncoding.
	encoding = 0 ifTrue: [
		^ SimdUTFArgumentError signal: 'SimdUTF: the encoding is #utf8, #utf16le or #utf16be, not ' , anEncoding printString ].
	^ (#( 0 3 4 ) at: encoding) + (aBoolean
		   ifTrue: [ self flagBOM ]
		   ifFalse: [ 0 ])
]

{ #category : 'private' }
SimdUTF class >> isOddUTF16Range: bytes from: start to: stop [
	"Whether start to stop is a range of bytes whose start - 1 is odd, which a backend refuses for UTF-16 and the facade copies"

	^ start class == SmallInteger and: [
		  stop class == SmallInteger and: [
			  start even and: [ start <= (stop + 1) and: [ stop <= bytes size ] ] ] ]
]

{ #category : 'private' }
SimdUTF class >> shift: r by: offset [
	"r, with offset added to the position of an error word (the source was a copy of a range)"

	(offset = 0 or: [ r isInteger not or: [ r >= 0 or: [ (r negated bitAnd: 3) ~= 2 ] ] ]) ifTrue: [ ^ r ].
	^ r - (4096 * offset)
]

{ #category : 'private' }
SimdUTF class >> runEncode: aString from: start to: stop flags: flags into: destOrNil at: index [
	"The answer of primitiveEncode, resolved"

	| r |
	self characterSource: aString.
	self destination: destOrNil.
	"an even index of the destination, in its range, is refused here; out of its range, it is the backend's bad index (SubscriptOutOfBounds)"
	(destOrNil notNil and: [ (flags bitAnd: 7) ~= 0 and: [ index class == SmallInteger and: [ index even
		and: [ index >= 1 and: [ index <= (destOrNil basicSize + 1) ] ] ] ] ])
			ifTrue: [ ^ SimdUTFArgumentError signal: 'SimdUTF: UTF-16 goes at an odd index of the destination' ].
	r := (self backendFor: aString size) encode: aString from: start to: stop flags: flags into: destOrNil at: index.
	r simdUTFFailed ifFalse: [ ^ r ].
	^ self
		resolve: r
		input: #characters
		units: aString size
		retry: [ :backend | backend encode: aString from: start to: stop flags: flags into: destOrNil at: index ]
]

{ #category : 'private' }
SimdUTF class >> runDecode: bytes from: start to: stop flags: flags into: destOrNil at: index [
	"The answer of primitiveDecode, resolved; a UTF-16 range at an even start is decoded from a copy"

	| source first last offset input r |
	self byteSource: bytes.
	self destination: destOrNil.
	input := (flags bitAnd: 7) = 0
		ifTrue: [ #utf8 ]
		ifFalse: [ #utf16 ].
	source := bytes.
	first := start.
	last := stop.
	offset := 0.
	(input == #utf16 and: [ self isOddUTF16Range: bytes from: start to: stop ]) ifTrue: [
		destOrNil == bytes ifTrue: [ ^ self signalFailure: (SimdUTFFailure on: #'bad argument') ].
		source := bytes copyFrom: start to: stop.
		first := 1.
		last := source size.
		offset := start - 1 ].
	r := (self backendFor: source size)
		decode: source from: first to: last flags: flags wideStringClass: WideString into: destOrNil at: index.
	r simdUTFFailed ifFalse: [ ^ r ].
	^ self
		resolve: (self shift: r by: offset)
		input: input
		units: source size
		retry: [ :backend |
			self
				shift: (backend decode: source from: first to: last flags: flags wideStringClass: WideString into: destOrNil at: index)
				by: offset ]
]

{ #category : 'private' }
SimdUTF class >> runMeasure: aSource from: start to: stop flags: flags input: aSymbol [
	"The answer of primitiveMeasure, resolved; a UTF-16 range at an even start is measured from a copy"

	| source first last offset r |
	aSymbol == #characters
		ifTrue: [ self characterSource: aSource ]
		ifFalse: [ self byteSource: aSource ].
	source := aSource.
	first := start.
	last := stop.
	offset := 0.
	((flags bitAnd: 7) ~= 0 and: [ aSymbol ~~ #characters and: [ self isOddUTF16Range: aSource from: start to: stop ] ])
		ifTrue: [
			source := aSource copyFrom: start to: stop.
			first := 1.
			last := source size.
			offset := start - 1 ].
	r := (self backendFor: source size) measure: source from: first to: last flags: flags.
	r simdUTFFailed ifFalse: [ ^ r ].
	^ self
		resolve: (self shift: r by: offset)
		input: aSymbol
		units: source size
		retry: [ :backend | self shift: (backend measure: source from: first to: last flags: flags) by: offset ]
]

{ #category : 'private' }
SimdUTF class >> verdictOn: source from: start to: stop flags: flags [
	"The answer of primitiveValidate: 0, or an error word, which is the verdict; anything else is resolved"

	| r |
	flags = self opAscii
		ifTrue: [ self anySource: source ]
		ifFalse: [
			flags = self encodingUTF32
				ifTrue: [ self characterSource: source ]
				ifFalse: [ self byteSource: source ] ].
	r := (self backendFor: source size) validate: source from: start to: stop flags: flags.
	(r == 0 or: [ r isInteger and: [ r < 0 and: [ (r negated bitAnd: 3) = 2 ] ] ]) ifTrue: [ ^ r ].
	^ self
		resolve: r
		input: #verdict
		units: source size
		retry: [ :backend | backend validate: source from: start to: stop flags: flags ]
]

{ #category : 'private' }
SimdUTF class >> runBase64Encode: bytes from: start to: stop options: options lineLength: lineLength lineEnd: lineEnd into: destOrNil at: index [
	"The answer of primitiveBase64Encode, resolved"

	| r |
	self byteSource: bytes.
	self destination: destOrNil.
	r := (self backendFor: bytes size)
		base64Encode: bytes from: start to: stop options: options lineLength: lineLength lineEnd: lineEnd into: destOrNil at: index.
	r simdUTFFailed ifFalse: [ ^ r ].
	^ self
		resolve: r
		input: #base64
		units: bytes size
		retry: [ :backend |
			backend base64Encode: bytes from: start to: stop options: options lineLength: lineLength lineEnd: lineEnd into: destOrNil at: index ]
]

{ #category : 'private' }
SimdUTF class >> runBase64Decode: aString from: start to: stop options: options lastChunk: mode into: destOrNil at: index [
	"The answer of primitiveBase64Decode, resolved.  A WideString source is narrowed to a ByteString copy of the range first: a character beyond 127 is error 7 at it.  Its arguments are checked before, in the order of the primitive (the numbers, the options and the mode, the range, the destination), so that a bad argument signals as with a ByteString"

	| source first last offset input r |
	source := aString.
	input := #base64.
	first := start.
	last := stop.
	offset := 0.
	aString simdUTFUnits == #utf32
		ifTrue: [
			(SimdUTFSmalltalk areSmallIntegers: { start. stop. options. mode. index }) ifFalse: [
				^ self signalFailure: SimdUTFSmalltalk badArgument ].
			((options = 0 or: [ options = 1 or: [ options = 8 ] ]) and: [ mode = 0 or: [ mode = 1 ] ]) ifFalse: [
				^ self signalFailure: SimdUTFSmalltalk badArgument ].
			(start >= 1 and: [ start <= (stop + 1) and: [ stop <= aString size ] ]) ifFalse: [
				^ self signalFailure: SimdUTFSmalltalk badIndex ].
			(SimdUTFSmalltalk checkDestination: destOrNil at: index source: aString bytes: true words: false even: false)
				ifNotNil: [ :failure | ^ self signalFailure: failure ].
			start to: stop do: [ :k |
				(aString basicAt: k) > 127 ifTrue: [
					^ self resolve: (SimdUTFSmalltalk errorWord: 7 at: k) input: #wideBase64 units: aString size retry: nil ] ].
			source := ByteString new: stop - start + 1.
			1 to: source size do: [ :k | source basicAt: k put: (aString basicAt: start + k - 1) ].
			first := 1.
			last := source size.
			offset := start - 1.
			input := #wideBase64 ]
		ifFalse: [
			self byteSource: aString.
			self destination: destOrNil ].
	r := (self backendFor: source size)
		base64Decode: source from: first to: last options: options lastChunk: mode into: destOrNil at: index.
	r simdUTFFailed ifFalse: [ ^ r ].
	^ self
		resolve: (self shift: r by: offset)
		input: input
		units: source size
		retry: [ :backend |
			self
				shift: (backend base64Decode: source from: first to: last options: options lastChunk: mode into: destOrNil at: index)
				by: offset ]
]
