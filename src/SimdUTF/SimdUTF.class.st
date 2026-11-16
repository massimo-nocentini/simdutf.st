"
I am the API of SimdUTF, on my class side only: transcoding between UTF-8, UTF-16LE, UTF-16BE, Latin-1 and UTF-32, validation and base64, with exact sizes, absolute positions in the errors, and no state between calls.

Each public method calls a backend, which answers as the primitives of the SimdUTFPlugin answer (docs/SimdUTF.md, Primitive contract): SimdUTFPrimitives with the plugin, SimdUTFLibrary (the package SimdUTF-FFI) without it for inputs of at least SimdUTFLibrary minimumUnits units, else SimdUTFSmalltalk.  The choice is made once a session.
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

	self shouldBeImplemented
]

{ #category : 'utf-8' }
SimdUTF class >> utf8Encode: aString from: start to: stop [
	"A ByteArray of the UTF-8 of the characters start to stop of aString"

	self shouldBeImplemented
]

{ #category : 'utf-8' }
SimdUTF class >> utf8Encode: aString from: start to: stop into: aByteArray at: index [
	"Write the UTF-8 of the characters start to stop of aString into aByteArray from index on; answer the bytes written"

	self shouldBeImplemented
]

{ #category : 'utf-8' }
SimdUTF class >> utf8SizeOf: aString [
	"The exact bytes of the UTF-8 of aString"

	self shouldBeImplemented
]

{ #category : 'utf-8' }
SimdUTF class >> utf8SizeOf: aString from: start to: stop [
	"The exact bytes of the UTF-8 of the characters start to stop of aString"

	self shouldBeImplemented
]

{ #category : 'utf-8' }
SimdUTF class >> utf8Decode: bytes [
	"The narrowest String of the UTF-8 bytes; every U+FEFF is kept"

	self shouldBeImplemented
]

{ #category : 'utf-8' }
SimdUTF class >> utf8Decode: bytes from: start to: stop [
	"The narrowest String of the UTF-8 bytes start to stop"

	self shouldBeImplemented
]

{ #category : 'utf-8' }
SimdUTF class >> utf8DecodeSkippingBOM: bytes [
	"The narrowest String of the UTF-8 bytes, without one leading U+FEFF"

	self shouldBeImplemented
]

{ #category : 'utf-8' }
SimdUTF class >> utf8DecodeWide: bytes [
	"A WideString of the UTF-8 bytes"

	self shouldBeImplemented
]

{ #category : 'utf-8' }
SimdUTF class >> utf8DecodeLatin1: bytes [
	"A ByteString of the UTF-8 bytes; SimdUTFInvalidCharacter (1002) beyond U+00FF"

	self shouldBeImplemented
]

{ #category : 'utf-8' }
SimdUTF class >> utf8Decode: bytes from: start to: stop into: aString at: index [
	"Write the characters of the UTF-8 bytes start to stop into aString from index on; answer the characters written"

	self shouldBeImplemented
]

{ #category : 'utf-8' }
SimdUTF class >> utf8CharacterCountOf: bytes [
	"The characters of the UTF-8 bytes"

	self shouldBeImplemented
]

{ #category : 'utf-8' }
SimdUTF class >> utf8CharacterCountOf: bytes from: start to: stop [
	"The characters of the UTF-8 bytes start to stop"

	self shouldBeImplemented
]

{ #category : 'utf-16' }
SimdUTF class >> utf16LEEncode: aString [
	"A ByteArray of the UTF-16LE of aString, without BOM"

	self shouldBeImplemented
]

{ #category : 'utf-16' }
SimdUTF class >> utf16BEEncode: aString [
	"A ByteArray of the UTF-16BE of aString, without BOM"

	self shouldBeImplemented
]

{ #category : 'utf-16' }
SimdUTF class >> utf16SizeOf: aString [
	"The exact bytes of the UTF-16 of aString"

	self shouldBeImplemented
]

{ #category : 'utf-16' }
SimdUTF class >> utf16LEDecode: bytes [
	"The narrowest String of the UTF-16LE bytes (a BOM is U+FEFF)"

	self shouldBeImplemented
]

{ #category : 'utf-16' }
SimdUTF class >> utf16BEDecode: bytes [
	"The narrowest String of the UTF-16BE bytes (a BOM is U+FEFF)"

	self shouldBeImplemented
]

{ #category : 'converting' }
SimdUTF class >> encode: aString from: start to: stop encoding: anEncoding bom: aBoolean [
	"A ByteArray of the characters start to stop of aString in anEncoding, #utf8, #utf16le or #utf16be, with a BOM first when aBoolean"

	self shouldBeImplemented
]

{ #category : 'converting' }
SimdUTF class >> encode: aString from: start to: stop encoding: anEncoding bom: aBoolean into: aByteArray at: index [
	"Write the encoding of the characters start to stop of aString into aByteArray from index on; answer the bytes written"

	self shouldBeImplemented
]

{ #category : 'converting' }
SimdUTF class >> decode: bytes from: start to: stop encoding: anEncoding result: aSymbol skipBOM: aBoolean [
	"A String of the bytes start to stop in anEncoding: the narrowest, a WideString or a ByteString, as aSymbol says (#narrowest, #wide, #latin1)"

	self shouldBeImplemented
]

{ #category : 'converting' }
SimdUTF class >> decode: bytes from: start to: stop encoding: anEncoding skipBOM: aBoolean into: aString at: index [
	"Write the characters of the bytes start to stop in anEncoding into aString from index on; answer the characters written"

	self shouldBeImplemented
]

{ #category : 'converting' }
SimdUTF class >> sizeOf: aString from: start to: stop encoding: anEncoding bom: aBoolean [
	"The exact bytes of the characters start to stop of aString in anEncoding"

	self shouldBeImplemented
]

{ #category : 'validation' }
SimdUTF class >> isValidUTF8: bytes [
	"Whether bytes are valid UTF-8"

	self shouldBeImplemented
]

{ #category : 'validation' }
SimdUTF class >> isValidUTF8: bytes from: start to: stop [
	"Whether the bytes start to stop are valid UTF-8"

	self shouldBeImplemented
]

{ #category : 'validation' }
SimdUTF class >> validateUTF8: bytes [
	"Answer bytes, or signal SimdUTFInvalidUTF8"

	self shouldBeImplemented
]

{ #category : 'validation' }
SimdUTF class >> validateUTF8: bytes from: start to: stop [
	"Answer bytes, or signal SimdUTFInvalidUTF8 for the bytes start to stop"

	self shouldBeImplemented
]

{ #category : 'validation' }
SimdUTF class >> isValidUTF16LE: bytes [
	"Whether bytes are valid UTF-16LE (an odd size is not)"

	self shouldBeImplemented
]

{ #category : 'validation' }
SimdUTF class >> isValidUTF16BE: bytes [
	"Whether bytes are valid UTF-16BE (an odd size is not)"

	self shouldBeImplemented
]

{ #category : 'validation' }
SimdUTF class >> isValidUTF32: aString [
	"Whether every character of aString is a Unicode scalar value"

	self shouldBeImplemented
]

{ #category : 'validation' }
SimdUTF class >> isAscii: bytesOrString [
	"Whether every unit of bytesOrString is below 128"

	self shouldBeImplemented
]

{ #category : 'validation' }
SimdUTF class >> isAscii: bytesOrString from: start to: stop [
	"Whether every unit start to stop of bytesOrString is below 128"

	self shouldBeImplemented
]

{ #category : 'validation' }
SimdUTF class >> firstNonAsciiIndexIn: bytesOrString [
	"The index of the first unit of bytesOrString at or above 128, or 0"

	self shouldBeImplemented
]

{ #category : 'validation' }
SimdUTF class >> firstNonAsciiIndexIn: bytesOrString from: start to: stop [
	"The absolute index of the first unit start to stop at or above 128, or 0"

	self shouldBeImplemented
]

{ #category : 'base64' }
SimdUTF class >> base64Encode: bytes [
	"A ByteString of the base64 of bytes: standard alphabet, = padding, no lines"

	self shouldBeImplemented
]

{ #category : 'base64' }
SimdUTF class >> base64URLEncode: bytes [
	"A ByteString of the base64 of bytes: URL alphabet, no padding"

	self shouldBeImplemented
]

{ #category : 'base64' }
SimdUTF class >> base64Decode: aString [
	"A ByteArray of the base64 aString: standard alphabet, strict, ASCII white space skipped"

	self shouldBeImplemented
]

{ #category : 'base64' }
SimdUTF class >> base64URLDecode: aString [
	"A ByteArray of the base64 aString: URL alphabet, loose"

	self shouldBeImplemented
]

{ #category : 'base64' }
SimdUTF class >> base64Encode: bytes from: start to: stop options: options lineLength: lineLength lineEnd: lineEnd [
	"A ByteString of the base64 of the bytes start to stop"

	self shouldBeImplemented
]

{ #category : 'base64' }
SimdUTF class >> base64Encode: bytes from: start to: stop options: options lineLength: lineLength lineEnd: lineEnd into: aByteStringOrArray at: index [
	"Write the base64 of the bytes start to stop from index on; answer the characters written"

	self shouldBeImplemented
]

{ #category : 'base64' }
SimdUTF class >> base64Decode: aString from: start to: stop options: options lastChunk: mode [
	"A ByteArray of the base64 characters start to stop of aString"

	self shouldBeImplemented
]

{ #category : 'base64' }
SimdUTF class >> base64Decode: aString from: start to: stop options: options lastChunk: mode into: aByteArray at: index [
	"Write the bytes of the base64 characters start to stop of aString from index on; answer the bytes written"

	self shouldBeImplemented
]

{ #category : 'base64' }
SimdUTF class >> base64SizeOf: n options: options lineLength: lineLength lineEnd: lineEnd [
	"The characters of the base64 of n bytes (su_base64_encoded_size)"

	self shouldBeImplemented
]

{ #category : 'base64' }
SimdUTF class >> base64Encoder [
	"A configurable base64 encoder, as ZnBase64Encoder new"

	^ SimdUTFBase64Encoder new
]

{ #category : 'backend' }
SimdUTF class >> backend [
	"What a large input goes through: #plugin, #ffi or #smalltalk"

	self shouldBeImplemented
]

{ #category : 'backend' }
SimdUTF class >> pluginAvailable [
	"Whether the SimdUTFPlugin is used"

	self shouldBeImplemented
]

{ #category : 'backend' }
SimdUTF class >> pluginInfo [
	"What primitiveInfo answered, or nil without the plugin"

	self shouldBeImplemented
]

{ #category : 'backend' }
SimdUTF class >> implementationName [
	"The simdutf kernel of the plugin, else of the library, else smalltalk"

	self shouldBeImplemented
]

{ #category : 'backend' }
SimdUTF class >> simdutfVersion [
	"The version of simdutf, 9.4.0, or nil"

	self shouldBeImplemented
]

{ #category : 'backend' }
SimdUTF class >> forcedImplementation [
	"nil, the honoured SIMDUTF_FORCE_IMPLEMENTATION, or refused <value>"

	self shouldBeImplemented
]

{ #category : 'backend' }
SimdUTF class >> resetBackend [
	"Forget the choice of the backend, which is made again at the next call"

	self shouldBeImplemented
]

{ #category : 'test hooks' }
SimdUTF class >> testHook: aSymbol value: anObject [
	"Set the test hook aSymbol (#backend, #pluginMissing, #fallbackMissing) to anObject, nil removing it, and forget the choice of the backend"

	self shouldBeImplemented
]

{ #category : 'private' }
SimdUTF class >> backendFor: units [
	"The backend for a source of units units"

	self shouldBeImplemented
]

{ #category : 'private' }
SimdUTF class >> library [
	"SimdUTFLibrary when it is loaded and available, probed once a session, else nil"

	self shouldBeImplemented
]

{ #category : 'private' }
SimdUTF class >> roomFor: bytes [
	"Make room in old space for an object of bytes bytes, as SimdJSONLibrary>>roomFor:"

	self shouldBeImplemented
]

{ #category : 'private' }
SimdUTF class >> resolve: answer input: aSymbol units: n retry: aBlock [
	"The answer of a public method for the answer of a backend: a result, or a signal, after one retry on OVER_BUDGET or a missing module"

	self shouldBeImplemented
]

{ #category : 'private' }
SimdUTF class >> characterSource: anObject [
	"Signal SimdUTFArgumentError unless anObject is a source of characters (simdUTFUnits #latin1 or #utf32)"

	self shouldBeImplemented
]

{ #category : 'private' }
SimdUTF class >> byteSource: anObject [
	"Signal SimdUTFArgumentError unless anObject is a source of bytes (simdUTFUnits #bytes or #latin1)"

	self shouldBeImplemented
]
