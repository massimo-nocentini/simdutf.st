"
I am the backend of `SimdUTF` in pure Smalltalk, on my class side: I answer the backend protocol exactly as the primitives of the SimdUTFPlugin answer it, with the same checks in the same order, sizes, error codes, positions, line rule and handling of the BOM (a port of the scalar code of simdutf 9.4.0). I am the backend of every VM without the plugin and the library, and the oracle of the differential tests.

The kinds of my sources and destinations are those that `simdUTFUnits` names: `ByteArray`, `ByteString`, `ByteSymbol`, `WideString`, `WideSymbol` and their subclasses (`CompiledCode` excepted). The primitive takes any other byte or word object too (a `WordArray`, a `LargePositiveInteger`, a `Bitmap`...); for those I answer `#'bad argument'` at its check (2) or (7), where it answers a result. So the same answers hold for the kinds of `simdUTFUnits`, which are the only ones the facade passes, and which the differential tests use.

My check methods (`checkEncode:...`, `checkDecode:...`, `checkMeasure:...`, `checkValidate:...`, `checkBase64Encode:...`, `checkBase64Decode:...`) run the checks (1) to (7) of the primitive contract, in its order, and answer nil, or the `SimdUTFFailure` the primitive would fail with. `SimdUTFLibrary` runs them too, before it pins anything.

Every result is allocated once, at its exact size, after every validation that can fail (a base64 decode excepted, whose validation is the decode itself).
"
Class {
	#name : 'SimdUTFSmalltalk',
	#superclass : 'Object',
	#classVars : [
		'Tables'
	],
	#category : 'SimdUTF-Backends',
	#package : 'SimdUTF',
	#tag : 'Backends'
}

{ #category : 'backend protocol' }
SimdUTFSmalltalk class >> base64Decode: s from: a to: b options: o lastChunk: m into: d at: i [
	"As primitiveBase64Decode"

	| failure size result at written |
	failure := self checkBase64Decode: s from: a to: b options: o lastChunk: m into: d at: i.
	failure ifNotNil: [ ^ failure ].
	size := self base64Measure: s from: a to: b.
	d
		ifNil: [
			result := ByteArray new: size.
			at := 1 ]
		ifNotNil: [
			size > (d basicSize - i + 1) ifTrue: [ ^ self tooLarge: size ].
			result := d.
			at := i ].
	written := self decodeBase64: s from: a to: b options: o lastChunk: m into: result at: at.
	written < 0 ifTrue: [ ^ written ].
	written = size ifFalse: [ ^ self errorWord: 11 at: (self lastNonWhiteSpaceIn: s from: a to: b) ].
	^ d ifNil: [ result ] ifNotNil: [ size ]
]

{ #category : 'backend protocol' }
SimdUTFSmalltalk class >> base64Encode: s from: a to: b options: o lineLength: l lineEnd: e into: d at: i [
	"As primitiveBase64Encode"

	| failure size result at |
	failure := self checkBase64Encode: s from: a to: b options: o lineLength: l lineEnd: e into: d at: i.
	failure ifNotNil: [ ^ failure ].
	size := self base64SizeOf: b - a + 1 options: o lineLength: l lineEnd: e.
	d
		ifNil: [
			result := ByteString new: size.
			at := 1 ]
		ifNotNil: [
			size > (d basicSize - i + 1) ifTrue: [ ^ self tooLarge: size ].
			result := d.
			at := i ].
	self encodeBase64: s from: a to: b options: o lineLength: l lineEnd: e into: result at: at.
	^ d ifNil: [ result ] ifNotNil: [ size ]
]

{ #category : 'backend protocol' }
SimdUTFSmalltalk class >> decode: s from: a to: b flags: f wideStringClass: w into: d at: i [
	"As primitiveDecode"

	| failure encoding first scan chars wideAt latin1 result at |
	failure := self checkDecode: s from: a to: b flags: f wideStringClass: w into: d at: i.
	failure ifNotNil: [ ^ failure ].
	encoding := f bitAnd: 7.
	first := self start: a to: b of: s afterBOM: (f bitAnd: 8) ~= 0 encoding: encoding.
	scan := self scan: s from: first to: b encoding: encoding.
	scan isArray ifFalse: [ ^ scan ].
	chars := scan first.
	wideAt := scan last.
	latin1 := d
		ifNil: [ (f bitAnd: 32) ~= 0 or: [ (f bitAnd: 16) = 0 and: [ wideAt = 0 ] ] ]
		ifNotNil: [ d simdUTFUnits ~~ #utf32 ].
	(latin1 and: [ wideAt > 0 ]) ifTrue: [ ^ self errorWord: 1002 at: wideAt ].
	d
		ifNil: [
			result := latin1
				ifTrue: [ ByteString new: chars ]
				ifFalse: [ w basicNew: chars ].
			at := 1 ]
		ifNotNil: [
			chars > (d basicSize - i + 1) ifTrue: [ ^ self tooLarge: chars ].
			result := d.
			at := i ].
	encoding = 0
		ifTrue: [ self decodeUTF8: s from: first to: b into: result at: at bytes: latin1 ]
		ifFalse: [ self decodeUTF16: s from: first to: b bigEndian: encoding = 4 into: result at: at ].
	^ d ifNil: [ result ] ifNotNil: [ chars ]
]

{ #category : 'backend protocol' }
SimdUTFSmalltalk class >> encode: s from: a to: b flags: f into: d at: i [
	"As primitiveEncode"

	| failure words size result at |
	failure := self checkEncode: s from: a to: b flags: f into: d at: i.
	failure ifNotNil: [ ^ failure ].
	words := s simdUTFUnits == #utf32.
	size := self encodedSize: s from: a to: b flags: f words: words.
	size < 0 ifTrue: [ ^ size ].
	d
		ifNil: [
			result := ByteArray new: size.
			at := 1 ]
		ifNotNil: [
			size > (d basicSize - i + 1) ifTrue: [ ^ self tooLarge: size ].
			result := d.
			at := i ].
	self encode: s from: a to: b flags: f words: words into: result at: at.
	^ d ifNil: [ result ] ifNotNil: [ size ]
]

{ #category : 'backend protocol' }
SimdUTFSmalltalk class >> measure: s from: a to: b flags: f [
	"As primitiveMeasure"

	| failure op encoding scan |
	failure := self checkMeasure: s from: a to: b flags: f.
	failure ifNotNil: [ ^ failure ].
	op := f bitAnd: 192.
	op = 0 ifTrue: [ ^ self encodedSize: s from: a to: b flags: f words: s simdUTFUnits == #utf32 ].
	op = 128 ifTrue: [ ^ self base64Measure: s from: a to: b ].
	encoding := f bitAnd: 7.
	scan := self
		scan: s
		from: (self start: a to: b of: s afterBOM: (f bitAnd: 8) ~= 0 encoding: encoding)
		to: b
		encoding: encoding.
	scan isArray ifFalse: [ ^ scan ].
	^ scan first * 2 + (scan last > 0 ifTrue: [ 1 ] ifFalse: [ 0 ])
]

{ #category : 'backend protocol' }
SimdUTFSmalltalk class >> validate: s from: a to: b flags: f [
	"As primitiveValidate"

	| failure scan at |
	failure := self checkValidate: s from: a to: b flags: f.
	failure ifNotNil: [ ^ failure ].
	f = 64 ifTrue: [
		at := s simdUTFUnits == #utf32
			ifTrue: [ self firstWordAbove: 127 in: s from: a to: b ]
			ifFalse: [ self firstNonAsciiIn: s from: a to: b ].
		^ at = 0
			ifTrue: [ 0 ]
			ifFalse: [ self errorWord: 5 at: at ] ].
	f = 2 ifTrue: [ ^ self validateUTF32: s from: a to: b ].
	scan := self scan: s from: a to: b encoding: f.
	^ scan isArray
		ifTrue: [ 0 ]
		ifFalse: [ scan ]
]

{ #category : 'base64' }
SimdUTFSmalltalk class >> decodeBase64: s from: a to: b options: o lastChunk: m into: r at: at [
	"Decode the base64 bytes a to b of s into r from at on, as simdutf's scalar
	base64_to_binary_details does (forgiving base64: ASCII white space is skipped anywhere, at
	most two = end the input): answer the bytes written, or the status word of an error.  Code 7
	is at the offending byte, or at the first = when the padding is wrong; codes 8 and 9 are at
	the last byte of the range that is not white space"

	| table end equalSigns equalAt k p idx buffer code written |
	table := self decodeTableFor: o.
	end := b.
	[ end >= a and: [ (table at: (s basicAt: end) + 1) = 64 ] ] whileTrue: [ end := end - 1 ].
	equalSigns := 0.
	equalAt := end + 1.
	(end >= a and: [ (s basicAt: end) = 61 ]) ifTrue: [
		equalAt := end.
		end := end - 1.
		equalSigns := 1.
		[ end >= a and: [ (table at: (s basicAt: end) + 1) = 64 ] ] whileTrue: [ end := end - 1 ].
		(end >= a and: [ (s basicAt: end) = 61 ]) ifTrue: [
			equalAt := end.
			end := end - 1.
			equalSigns := 2 ] ].
	end < a ifTrue: [
		^ equalSigns > 0
			ifTrue: [ self errorWord: 7 at: equalAt ]
			ifFalse: [ 0 ] ].
	buffer := Array new: 4.
	k := a.
	p := at.
	[
	idx := 0.
	[ idx < 4 and: [ k <= end ] ] whileTrue: [
		code := table at: (s basicAt: k) + 1.
		code < 64
			ifTrue: [ buffer at: (idx := idx + 1) put: code ]
			ifFalse: [ code > 64 ifTrue: [ ^ self errorWord: 7 at: k ] ].
		k := k + 1 ].
	idx = 4 ] whileTrue: [
		r basicAt: p put: ((buffer at: 1) bitShift: 2) + ((buffer at: 2) bitShift: -4).
		r basicAt: p + 1 put: (((buffer at: 2) bitAnd: 15) bitShift: 4) + ((buffer at: 3) bitShift: -2).
		r basicAt: p + 2 put: (((buffer at: 3) bitAnd: 3) bitShift: 6) + (buffer at: 4).
		p := p + 3 ].
	"the last chunk: idx characters, then equalSigns ="
	idx + equalSigns > 4 ifTrue: [ ^ self errorWord: 7 at: equalAt ].
	(m = 0 and: [ idx >= 2 and: [ equalSigns > 0 and: [ (idx + equalSigns) \\ 4 ~= 0 ] ] ])
		ifTrue: [ ^ self errorWord: 7 at: equalAt ].
	(m = 1 and: [ idx >= 2 and: [ (idx + equalSigns) \\ 4 ~= 0 ] ])
		ifTrue: [ ^ self errorWord: 8 at: (self lastNonWhiteSpaceIn: s from: a to: b) ].
	idx = 1 ifTrue: [ ^ self errorWord: 8 at: (self lastNonWhiteSpaceIn: s from: a to: b) ].
	(idx = 0 and: [ equalSigns > 0 ]) ifTrue: [ ^ self errorWord: 7 at: equalAt ].
	idx = 2 ifTrue: [
		(m = 1 and: [ ((buffer at: 2) bitAnd: 15) ~= 0 ])
			ifTrue: [ ^ self errorWord: 9 at: (self lastNonWhiteSpaceIn: s from: a to: b) ].
		r basicAt: p put: ((buffer at: 1) bitShift: 2) + ((buffer at: 2) bitShift: -4).
		p := p + 1 ].
	idx = 3 ifTrue: [
		(m = 1 and: [ ((buffer at: 3) bitAnd: 3) ~= 0 ])
			ifTrue: [ ^ self errorWord: 9 at: (self lastNonWhiteSpaceIn: s from: a to: b) ].
		r basicAt: p put: ((buffer at: 1) bitShift: 2) + ((buffer at: 2) bitShift: -4).
		r basicAt: p + 1 put: (((buffer at: 2) bitAnd: 15) bitShift: 4) + ((buffer at: 3) bitShift: -2).
		p := p + 2 ].
	written := p - at.
	"the padding must complete the last chunk"
	(equalSigns > 0 and: [ written \\ 3 = 0 or: [ written \\ 3 + 1 + equalSigns ~= 4 ] ])
		ifTrue: [ ^ self errorWord: 7 at: equalAt ].
	^ written
]

{ #category : 'base64' }
SimdUTFSmalltalk class >> encodeBase64: s from: a to: b options: o lineLength: l lineEnd: e into: r at: at [
	"Write the base64 of the bytes a to b of s into r from at on, with Zinc's line rule: a line
	end after each group of 4 characters (the last one counted as 4 even unpadded) that
	completes a line; answer the characters written"

	| alphabet pad groupsPerLine groups k p b1 b2 b3 |
	alphabet := (o = 1 or: [ o = 3 ])
		ifTrue: [ self tables at: 2 ]
		ifFalse: [ self tables at: 1 ].
	pad := o = 0 or: [ o = 3 ].
	groupsPerLine := l // 4.
	groups := 0.
	k := a.
	p := at.
	[ k <= b ] whileTrue: [
		b1 := s basicAt: k.
		r basicAt: p put: (alphabet at: (b1 bitShift: -2) + 1).
		k + 1 > b
			ifTrue: [
				r basicAt: p + 1 put: (alphabet at: ((b1 bitAnd: 3) bitShift: 4) + 1).
				p := p + 2.
				pad ifTrue: [
					r basicAt: p put: 61; basicAt: p + 1 put: 61.
					p := p + 2 ] ]
			ifFalse: [
				b2 := s basicAt: k + 1.
				r basicAt: p + 1 put: (alphabet at: ((b1 bitAnd: 3) bitShift: 4) + (b2 bitShift: -4) + 1).
				k + 2 > b
					ifTrue: [
						r basicAt: p + 2 put: (alphabet at: ((b2 bitAnd: 15) bitShift: 2) + 1).
						p := p + 3.
						pad ifTrue: [
							r basicAt: p put: 61.
							p := p + 1 ] ]
					ifFalse: [
						b3 := s basicAt: k + 2.
						r basicAt: p + 2 put: (alphabet at: ((b2 bitAnd: 15) bitShift: 2) + (b3 bitShift: -6) + 1).
						r basicAt: p + 3 put: (alphabet at: (b3 bitAnd: 63) + 1).
						p := p + 4 ] ].
		k := k + 3.
		(groupsPerLine > 0 and: [ (groups := groups + 1) \\ groupsPerLine = 0 ]) ifTrue: [
			e = 0 ifTrue: [ r basicAt: p put: 10 ].
			e = 1 ifTrue: [ r basicAt: p put: 13 ].
			e = 2 ifTrue: [ r basicAt: p put: 13; basicAt: p + 1 put: 10 ].
			p := p + (e = 2 ifTrue: [ 2 ] ifFalse: [ 1 ]) ] ].
	^ p - at
]

{ #category : 'base64' }
SimdUTFSmalltalk class >> base64Measure: s from: a to: b [
	"The portable base64 measure of the bytes a to b of s: the bytes in 16r21 to 16r7F, less up
	to two = at the end (bytes outside 16r21 to 16r7F skipped), times 3 / 4.  It is exact for
	every input that decodes"

	| count padding k c |
	count := 0.
	a to: b do: [ :each |
		c := s basicAt: each.
		(c > 32 and: [ c < 128 ]) ifTrue: [ count := count + 1 ] ].
	padding := 0.
	k := b.
	[ k >= a and: [ padding < 2 ] ] whileTrue: [
		c := s basicAt: k.
		c = 61
			ifTrue: [ padding := padding + 1 ]
			ifFalse: [ (c > 32 and: [ c < 128 ]) ifTrue: [ ^ count - padding * 3 // 4 ] ].
		k := k - 1 ].
	^ count - padding * 3 // 4
]

{ #category : 'base64' }
SimdUTFSmalltalk class >> base64SizeOf: n options: o lineLength: l lineEnd: e [
	"The characters of the base64 of n bytes (su_base64_encoded_size), for arguments in range:
	the base64 itself, plus a line end after each group of 4 characters that completes a line"

	| size |
	size := (o = 0 or: [ o = 3 ])
		ifTrue: [ n + 2 // 3 * 4 ]
		ifFalse: [ n // 3 * 4 + (n \\ 3 = 0 ifTrue: [ 0 ] ifFalse: [ n \\ 3 + 1 ]) ].
	l = 0 ifTrue: [ ^ size ].
	^ size + (n + 2 // 3 // (l // 4) * (e = 2 ifTrue: [ 2 ] ifFalse: [ 1 ]))
]

{ #category : 'base64' }
SimdUTFSmalltalk class >> decodeTableFor: options [
	"The values of the 256 bytes for the base64 decode options: 0 to 63 in the alphabet, 64 for
	ASCII white space, 255 otherwise"

	options = 0 ifTrue: [ ^ self tables at: 3 ].
	options = 1 ifTrue: [ ^ self tables at: 4 ].
	^ self tables at: 5
]

{ #category : 'base64' }
SimdUTFSmalltalk class >> lastNonWhiteSpaceIn: s from: a to: b [
	"The index of the last byte a to b of s that is not ASCII white space (space, tab, LF, FF,
	CR), where base64 errors 8 and 9 are reported; a when there is none"

	| c |
	b to: a by: -1 do: [ :k |
		c := s basicAt: k.
		(c = 32 or: [ c = 9 or: [ c = 10 or: [ c = 12 or: [ c = 13 ] ] ] ]) ifFalse: [ ^ k ] ].
	^ a
]

{ #category : 'base64' }
SimdUTFSmalltalk class >> tables [
	"The standard and URL alphabets as bytes, and the decode tables of the options 0 (standard),
	1 (URL) and 8 (either)"

	^ Tables ifNil: [
		| standard url decode |
		standard := 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'.
		url := 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_'.
		decode := [ :alphabets |
			| table |
			table := ByteArray new: 256 withAll: 255.
			#( 9 10 12 13 32 ) do: [ :each | table at: each + 1 put: 64 ].
			alphabets do: [ :alphabet |
				alphabet withIndexDo: [ :each :index | table at: each asInteger + 1 put: index - 1 ] ].
			table ].
		Tables := {
			standard asByteArray.
			url asByteArray.
			(decode value: { standard }).
			(decode value: { url }).
			(decode value: { standard. url }) } ]
]

{ #category : 'checks' }
SimdUTFSmalltalk class >> areSmallIntegers: anArray [
	^ anArray allSatisfy: [ :each | each class == SmallInteger ]
]

{ #category : 'checks' }
SimdUTFSmalltalk class >> badArgument [
	^ SimdUTFFailure on: #'bad argument'
]

{ #category : 'checks' }
SimdUTFSmalltalk class >> badIndex [
	^ SimdUTFFailure on: #'bad index'
]

{ #category : 'checks' }
SimdUTFSmalltalk class >> checkBase64Decode: s from: a to: b options: o lastChunk: m into: d at: i [
	"nil, or the failure of primitiveBase64Decode for these arguments"

	| units |
	units := s simdUTFUnits.
	units ifNil: [ ^ self badArgument ].
	(self areSmallIntegers: { a. b. o. m. i }) ifFalse: [ ^ self badArgument ].
	((o = 0 or: [ o = 1 or: [ o = 8 ] ]) and: [ (m = 0 or: [ m = 1 ]) and: [ units ~~ #utf32 ] ])
		ifFalse: [ ^ self badArgument ].
	(self isRange: a to: b in: s) ifFalse: [ ^ self badIndex ].
	^ self checkDestination: d at: i source: s bytes: true words: false even: false
]

{ #category : 'checks' }
SimdUTFSmalltalk class >> checkBase64Encode: s from: a to: b options: o lineLength: l lineEnd: e into: d at: i [
	"nil, or the failure of primitiveBase64Encode for these arguments"

	| units |
	units := s simdUTFUnits.
	units ifNil: [ ^ self badArgument ].
	(self areSmallIntegers: { a. b. o. l. e. i }) ifFalse: [ ^ self badArgument ].
	((o between: 0 and: 3)
		and: [ (l = 0 or: [ l > 0 and: [ l \\ 4 = 0 and: [ l < 1073741824 ] ] ])
		and: [ (e between: 0 and: 2) and: [ units ~~ #utf32 ] ] ])
			ifFalse: [ ^ self badArgument ].
	(self isRange: a to: b in: s) ifFalse: [ ^ self badIndex ].
	^ self checkDestination: d at: i source: s bytes: true words: false even: false
]

{ #category : 'checks' }
SimdUTFSmalltalk class >> checkDecode: s from: a to: b flags: f wideStringClass: w into: d at: i [
	"nil, or the failure of primitiveDecode for these arguments"

	| units encoding |
	units := s simdUTFUnits.
	units ifNil: [ ^ self badArgument ].
	(self areSmallIntegers: { a. b. f. i }) ifFalse: [ ^ self badArgument ].
	encoding := f bitAnd: 7.
	((f bitAnd: -64) = 0
		and: [ (f bitAnd: 48) ~= 48
		and: [ (encoding = 0 or: [ encoding = 3 or: [ encoding = 4 ] ]) and: [ units ~~ #utf32 ] ] ])
			ifFalse: [ ^ self badArgument ].
	(self isRange: a to: b in: s) ifFalse: [ ^ self badIndex ].
	(encoding ~= 0 and: [ a even ]) ifTrue: [ ^ self badIndex ].
	(self isWideStringClass: w) ifFalse: [ ^ self badArgument ].
	^ self
		checkDestination: d
		at: i
		source: s
		bytes: (f bitAnd: 16) = 0
		words: (f bitAnd: 32) = 0
		even: false
]

{ #category : 'checks' }
SimdUTFSmalltalk class >> checkDestination: d at: i source: s bytes: bytesTaken words: wordsTaken even: evenIndex [
	"nil, or the failure of a primitive for its destination: nil, or a byte object (when
	bytesTaken) or a word object (when wordsTaken), not the source, not read-only, with the
	index i from 1 to its size + 1, and i - 1 even when evenIndex (a UTF-16 target)"

	| units |
	d ifNil: [ ^ nil ].
	units := d simdUTFUnits.
	units ifNil: [ ^ self badArgument ].
	(units == #utf32
		ifTrue: [ wordsTaken ]
		ifFalse: [ bytesTaken ]) ifFalse: [ ^ self badArgument ].
	d == s ifTrue: [ ^ self badArgument ].
	d isReadOnlyObject ifTrue: [ ^ SimdUTFFailure on: #'no modification' ].
	(i < 1 or: [ i > (d basicSize + 1) ]) ifTrue: [ ^ self badIndex ].
	(evenIndex and: [ i even ]) ifTrue: [ ^ self badIndex ].
	^ nil
]

{ #category : 'checks' }
SimdUTFSmalltalk class >> checkEncode: s from: a to: b flags: f into: d at: i [
	"nil, or the failure of primitiveEncode for these arguments"

	| encoding |
	s simdUTFUnits ifNil: [ ^ self badArgument ].
	(self areSmallIntegers: { a. b. f. i }) ifFalse: [ ^ self badArgument ].
	encoding := f bitAnd: 7.
	((f bitAnd: -16) = 0 and: [ encoding = 0 or: [ encoding = 3 or: [ encoding = 4 ] ] ])
		ifFalse: [ ^ self badArgument ].
	(self isRange: a to: b in: s) ifFalse: [ ^ self badIndex ].
	^ self checkDestination: d at: i source: s bytes: true words: false even: encoding ~= 0
]

{ #category : 'checks' }
SimdUTFSmalltalk class >> checkMeasure: s from: a to: b flags: f [
	"nil, or the failure of primitiveMeasure for these arguments"

	| units op encoding |
	units := s simdUTFUnits.
	units ifNil: [ ^ self badArgument ].
	(self areSmallIntegers: { a. b. f }) ifFalse: [ ^ self badArgument ].
	op := f bitAnd: 192.
	encoding := f bitAnd: 7.
	op = 128
		ifTrue: [ (f = 128 and: [ units ~~ #utf32 ]) ifFalse: [ ^ self badArgument ] ]
		ifFalse: [
			((op = 0 or: [ op = 64 ])
				and: [ (f bitAnd: -256) = 0
				and: [ (f bitAnd: 48) = 0
				and: [ (encoding = 0 or: [ encoding = 3 or: [ encoding = 4 ] ])
				and: [ op = 0 or: [ units ~~ #utf32 ] ] ] ] ])
					ifFalse: [ ^ self badArgument ] ].
	(self isRange: a to: b in: s) ifFalse: [ ^ self badIndex ].
	(op = 64 and: [ encoding ~= 0 and: [ a even ] ]) ifTrue: [ ^ self badIndex ].
	^ nil
]

{ #category : 'checks' }
SimdUTFSmalltalk class >> checkValidate: s from: a to: b flags: f [
	"nil, or the failure of primitiveValidate for these arguments"

	| units |
	units := s simdUTFUnits.
	units ifNil: [ ^ self badArgument ].
	(self areSmallIntegers: { a. b. f }) ifFalse: [ ^ self badArgument ].
	(f = 64
		or: [ (f = 2 and: [ units == #utf32 ])
		or: [ (f = 0 or: [ f = 3 or: [ f = 4 ] ]) and: [ units ~~ #utf32 ] ] ])
			ifFalse: [ ^ self badArgument ].
	(self isRange: a to: b in: s) ifFalse: [ ^ self badIndex ].
	((f = 3 or: [ f = 4 ]) and: [ a even ]) ifTrue: [ ^ self badIndex ].
	^ nil
]

{ #category : 'checks' }
SimdUTFSmalltalk class >> isRange: a to: b in: s [
	"Whether a to b is a range of the units of s: 1 <= a <= b + 1 <= size + 1"

	^ a >= 1 and: [ a <= (b + 1) and: [ b <= s basicSize ] ]
]

{ #category : 'checks' }
SimdUTFSmalltalk class >> isWideStringClass: w [
	"The check of the primitive: a class (not a metaclass) of 32-bit words without fixed
	fields, not BoxedFloat64"

	^ w class class == Metaclass
		and: [ w instSpec = 10 and: [ w instSize = 0 and: [ w ~~ BoxedFloat64 ] ] ]
]

{ #category : 'answers' }
SimdUTFSmalltalk class >> errorWord: code at: position [
	"The status word of SU_ERROR: code at the absolute 1-based position"

	^ (2 + (4 * code) + (4096 * position)) negated
]

{ #category : 'answers' }
SimdUTFSmalltalk class >> tooLarge: units [
	"The status word of SU_TOO_LARGE: the destination needs units free from its index on"

	^ (3 + (4096 * units)) negated
]

{ #category : 'unicode' }
SimdUTFSmalltalk class >> decodeUTF16: s from: first to: b bigEndian: bigEndian into: r at: at [
	"Write the characters of the valid UTF-16 bytes first to b of s into r from at on"

	| k p unit |
	k := first.
	p := at.
	[ k < b ] whileTrue: [
		unit := self unitOf: s at: k bigEndian: bigEndian.
		(unit bitAnd: 16rFC00) = 16rD800
			ifTrue: [
				unit := 16r10000 + ((unit - 16rD800) bitShift: 10)
					+ ((self unitOf: s at: k + 2 bigEndian: bigEndian) - 16rDC00).
				k := k + 4 ]
			ifFalse: [ k := k + 2 ].
		r basicAt: p put: unit.
		p := p + 1 ]
]

{ #category : 'unicode' }
SimdUTFSmalltalk class >> decodeUTF8: s from: first to: b into: r at: at bytes: bytes [
	"Write the characters of the valid UTF-8 bytes first to b of s into r from at on; runs of
	ASCII are copied whole into a byte object r (bytes)"

	| k p byte next |
	k := first.
	p := at.
	[ k <= b ] whileTrue: [
		byte := s basicAt: k.
		byte < 16r80
			ifTrue: [
				bytes
					ifTrue: [
						next := self firstNonAsciiIn: s from: k to: b.
						next = 0 ifTrue: [ next := b + 1 ].
						r simdUTFReplaceFrom: p to: p + (next - k) - 1 with: s startingAt: k.
						p := p + (next - k).
						k := next ]
					ifFalse: [
						r basicAt: p put: byte.
						p := p + 1.
						k := k + 1 ] ]
			ifFalse: [
				byte < 16rE0
					ifTrue: [
						r basicAt: p put: ((byte bitAnd: 16r1F) bitShift: 6) + ((s basicAt: k + 1) bitAnd: 16r3F).
						k := k + 2 ]
					ifFalse: [
						byte < 16rF0
							ifTrue: [
								r basicAt: p put: ((byte bitAnd: 16r0F) bitShift: 12)
									+ (((s basicAt: k + 1) bitAnd: 16r3F) bitShift: 6) + ((s basicAt: k + 2) bitAnd: 16r3F).
								k := k + 3 ]
							ifFalse: [
								r basicAt: p put: ((byte bitAnd: 16r07) bitShift: 18)
									+ (((s basicAt: k + 1) bitAnd: 16r3F) bitShift: 12)
									+ (((s basicAt: k + 2) bitAnd: 16r3F) bitShift: 6) + ((s basicAt: k + 3) bitAnd: 16r3F).
								k := k + 4 ] ].
				p := p + 1 ] ]
]

{ #category : 'unicode' }
SimdUTFSmalltalk class >> encode: s from: a to: b flags: f words: words into: r at: at [
	"Write the encoding of the valid characters a to b of s (Latin-1 bytes, or UTF-32 words
	when words) into r from at on, a BOM first when f says so; runs of ASCII bytes are copied
	whole"

	| encoding bigEndian p k next unit |
	encoding := f bitAnd: 7.
	bigEndian := encoding = 4.
	p := at.
	(f bitAnd: 8) = 0 ifFalse: [
		p := encoding = 0
			ifTrue: [
				r basicAt: p put: 16rEF; basicAt: p + 1 put: 16rBB; basicAt: p + 2 put: 16rBF.
				p + 3 ]
			ifFalse: [ self putUnit: 16rFEFF into: r at: p bigEndian: bigEndian ] ].
	k := a.
	[ k <= b ] whileTrue: [
		unit := s basicAt: k.
		encoding = 0
			ifTrue: [
				unit < 16r80
					ifTrue: [
						words
							ifTrue: [
								r basicAt: p put: unit.
								p := p + 1 ]
							ifFalse: [
								next := self firstNonAsciiIn: s from: k to: b.
								next = 0 ifTrue: [ next := b + 1 ].
								r simdUTFReplaceFrom: p to: p + (next - k) - 1 with: s startingAt: k.
								p := p + (next - k).
								k := next - 1 ] ]
					ifFalse: [ p := self putUTF8: unit into: r at: p ] ]
			ifFalse: [
				unit < 16r10000
					ifTrue: [ p := self putUnit: unit into: r at: p bigEndian: bigEndian ]
					ifFalse: [
						p := self putUnit: 16rD800 + ((unit - 16r10000) bitShift: -10) into: r at: p bigEndian: bigEndian.
						p := self putUnit: 16rDC00 + ((unit - 16r10000) bitAnd: 16r3FF) into: r at: p bigEndian: bigEndian ] ].
		k := k + 1 ]
]

{ #category : 'unicode' }
SimdUTFSmalltalk class >> encodedSize: s from: a to: b flags: f words: words [
	"The bytes of the encoding that f names of the characters a to b of s (Latin-1 bytes, or
	UTF-32 words when words), a BOM included when f says so; or the status word of the first
	word that is not a Unicode scalar value"

	| encoding size unit |
	encoding := f bitAnd: 7.
	size := (f bitAnd: 8) = 0
		ifTrue: [ 0 ]
		ifFalse: [
			encoding = 0
				ifTrue: [ 3 ]
				ifFalse: [ 2 ] ].
	words ifFalse: [
		^ encoding = 0
			ifTrue: [ size + (b - a + 1) + (self countNonAsciiIn: s from: a to: b) ]
			ifFalse: [ size + (2 * (b - a + 1)) ] ].
	a to: b do: [ :k |
		unit := s basicAt: k.
		unit > 16r10FFFF ifTrue: [ ^ self errorWord: 5 at: k ].
		(unit >= 16rD800 and: [ unit <= 16rDFFF ]) ifTrue: [ ^ self errorWord: 6 at: k ].
		size := size + (encoding = 0
			ifTrue: [
				unit < 16r80
					ifTrue: [ 1 ]
					ifFalse: [
						unit < 16r800
							ifTrue: [ 2 ]
							ifFalse: [
								unit < 16r10000
									ifTrue: [ 3 ]
									ifFalse: [ 4 ] ] ] ]
			ifFalse: [
				unit < 16r10000
					ifTrue: [ 2 ]
					ifFalse: [ 4 ] ]) ].
	^ size
]

{ #category : 'unicode' }
SimdUTFSmalltalk class >> putUTF8: unit into: r at: p [
	"Write the UTF-8 of the code point unit (at least 16r80) into r at p; answer the next index"

	unit < 16r800 ifTrue: [
		r basicAt: p put: 16rC0 + (unit bitShift: -6); basicAt: p + 1 put: 16r80 + (unit bitAnd: 16r3F).
		^ p + 2 ].
	unit < 16r10000 ifTrue: [
		r
			basicAt: p put: 16rE0 + (unit bitShift: -12);
			basicAt: p + 1 put: 16r80 + ((unit bitShift: -6) bitAnd: 16r3F);
			basicAt: p + 2 put: 16r80 + (unit bitAnd: 16r3F).
		^ p + 3 ].
	r
		basicAt: p put: 16rF0 + (unit bitShift: -18);
		basicAt: p + 1 put: 16r80 + ((unit bitShift: -12) bitAnd: 16r3F);
		basicAt: p + 2 put: 16r80 + ((unit bitShift: -6) bitAnd: 16r3F);
		basicAt: p + 3 put: 16r80 + (unit bitAnd: 16r3F).
	^ p + 4
]

{ #category : 'unicode' }
SimdUTFSmalltalk class >> putUnit: unit into: r at: p bigEndian: bigEndian [
	"Write the 16-bit unit into r at p; answer the next index"

	bigEndian
		ifTrue: [ r basicAt: p put: (unit bitShift: -8); basicAt: p + 1 put: (unit bitAnd: 255) ]
		ifFalse: [ r basicAt: p put: (unit bitAnd: 255); basicAt: p + 1 put: (unit bitShift: -8) ].
	^ p + 2
]

{ #category : 'unicode' }
SimdUTFSmalltalk class >> scan: s from: first to: b encoding: encoding [
	"Validate the bytes first to b of s in the encoding (0 UTF-8, 3 UTF-16LE, 4 UTF-16BE): answer
	{ the characters. the index of the first byte of the first character beyond U+00FF, or 0 },
	or the status word of the first error"

	^ encoding = 0
		ifTrue: [ self scanUTF8: s from: first to: b ]
		ifFalse: [ self scanUTF16: s from: first to: b bigEndian: encoding = 4 ]
]

{ #category : 'unicode' }
SimdUTFSmalltalk class >> scanUTF16: s from: first to: b bigEndian: bigEndian [
	"As scan:from:to:encoding: for UTF-16, as simdutf's scalar validate_with_errors: an odd number
	of bytes is code 1001 at b, a lone surrogate code 6 at the first byte of its unit"

	| k chars wideAt unit |
	(b - first + 1) odd ifTrue: [ ^ self errorWord: 1001 at: b ].
	k := first.
	chars := 0.
	wideAt := 0.
	[ k < b ] whileTrue: [
		unit := self unitOf: s at: k bigEndian: bigEndian.
		(unit bitAnd: 16rF800) = 16rD800
			ifTrue: [
				(k + 2 > b or: [ unit > 16rDBFF or: [
					((self unitOf: s at: k + 2 bigEndian: bigEndian) bitAnd: 16rFC00) ~= 16rDC00 ] ])
						ifTrue: [ ^ self errorWord: 6 at: k ].
				wideAt = 0 ifTrue: [ wideAt := k ].
				k := k + 4 ]
			ifFalse: [
				(unit > 255 and: [ wideAt = 0 ]) ifTrue: [ wideAt := k ].
				k := k + 2 ].
		chars := chars + 1 ].
	^ { chars. wideAt }
]

{ #category : 'unicode' }
SimdUTFSmalltalk class >> scanUTF8: s from: first to: b [
	"As scan:from:to:encoding: for UTF-8, as simdutf's scalar validate_with_errors: an error is
	at the first byte of the offending sequence"

	| k chars wideAt byte n codePoint next |
	k := first.
	chars := 0.
	wideAt := 0.
	[ k <= b ] whileTrue: [
		byte := s basicAt: k.
		byte < 16r80
			ifTrue: [
				next := self firstNonAsciiIn: s from: k to: b.
				next = 0 ifTrue: [ ^ { chars + (b - k + 1). wideAt } ].
				chars := chars + (next - k).
				k := next ]
			ifFalse: [
				n := (byte bitAnd: 16rE0) = 16rC0
					ifTrue: [ 2 ]
					ifFalse: [
						(byte bitAnd: 16rF0) = 16rE0
							ifTrue: [ 3 ]
							ifFalse: [
								(byte bitAnd: 16rF8) = 16rF0
									ifTrue: [ 4 ]
									ifFalse: [
										^ self
											errorWord: ((byte bitAnd: 16rC0) = 16r80 ifTrue: [ 3 ] ifFalse: [ 1 ])
											at: k ] ] ].
				k + n - 1 > b ifTrue: [ ^ self errorWord: 2 at: k ].
				codePoint := byte bitAnd: (#( 0 16r1F 16r0F 16r07 ) at: n).
				1 to: n - 1 do: [ :each |
					next := s basicAt: k + each.
					(next bitAnd: 16rC0) = 16r80 ifFalse: [ ^ self errorWord: 2 at: k ].
					codePoint := (codePoint bitShift: 6) + (next bitAnd: 16r3F) ].
				codePoint < (#( 0 16r80 16r800 16r10000 ) at: n) ifTrue: [ ^ self errorWord: 4 at: k ].
				codePoint > 16r10FFFF ifTrue: [ ^ self errorWord: 5 at: k ].
				(codePoint >= 16rD800 and: [ codePoint <= 16rDFFF ]) ifTrue: [ ^ self errorWord: 6 at: k ].
				(codePoint > 255 and: [ wideAt = 0 ]) ifTrue: [ wideAt := k ].
				chars := chars + 1.
				k := k + n ] ].
	^ { chars. wideAt }
]

{ #category : 'unicode' }
SimdUTFSmalltalk class >> start: a to: b of: s afterBOM: skip encoding: encoding [
	"a, or the index after one leading U+FEFF in the encoding when skip"

	skip ifFalse: [ ^ a ].
	encoding = 0 ifTrue: [
		^ (b - a >= 2
			and: [ (s basicAt: a) = 16rEF and: [ (s basicAt: a + 1) = 16rBB and: [ (s basicAt: a + 2) = 16rBF ] ] ])
				ifTrue: [ a + 3 ]
				ifFalse: [ a ] ].
	^ (b - a >= 1 and: [ (self unitOf: s at: a bigEndian: encoding = 4) = 16rFEFF ])
		ifTrue: [ a + 2 ]
		ifFalse: [ a ]
]

{ #category : 'unicode' }
SimdUTFSmalltalk class >> unitOf: s at: k bigEndian: bigEndian [
	"The 16-bit unit of the bytes k and k + 1 of s"

	^ bigEndian
		ifTrue: [ ((s basicAt: k) bitShift: 8) + (s basicAt: k + 1) ]
		ifFalse: [ ((s basicAt: k + 1) bitShift: 8) + (s basicAt: k) ]
]

{ #category : 'unicode' }
SimdUTFSmalltalk class >> validateUTF32: s from: a to: b [
	"0, or the status word of the first word a to b of s that is not a Unicode scalar value:
	code 5 beyond U+10FFFF, code 6 for a surrogate"

	| unit |
	a to: b do: [ :k |
		unit := s basicAt: k.
		unit > 16r10FFFF ifTrue: [ ^ self errorWord: 5 at: k ].
		(unit >= 16rD800 and: [ unit <= 16rDFFF ]) ifTrue: [ ^ self errorWord: 6 at: k ] ].
	^ 0
]

{ #category : 'ascii' }
SimdUTFSmalltalk class >> countNonAsciiIn: s from: a to: b [
	"The bytes a to b of s at or above 128"

	| count k |
	count := 0.
	k := a.
	[ (k := self firstNonAsciiIn: s from: k to: b) > 0 ] whileTrue: [
		count := count + 1.
		k := k + 1 ].
	^ count
]

{ #category : 'ascii' }
SimdUTFSmalltalk class >> firstNonAsciiIn: s from: a to: b [
	"The index of the first byte a to b of s at or above 128, or 0, in a time of the order of
	b - a.  The primitive of MiscPrimitivePlugin (findFirstInString:inSet:startingAt:, which
	takes any byte object) has no stop index: it scans up to the first such byte or to the end
	of s.  It runs on s itself when the bytes past b are no more than the range (or 256);
	else a short range is scanned here, and a long one in windows copied out of s (256 bytes,
	doubling up to 64 KiB), so that a small range of a large buffer costs its own size"

	| k tail window buffer n map found |
	a > b ifTrue: [ ^ 0 ].
	map := self nonAsciiMap.
	tail := s basicSize - b.
	(tail <= 256 or: [ tail <= (b - a) ]) ifTrue: [
		k := ByteString findFirstInString: s inSet: map startingAt: a.
		^ k > b
			ifTrue: [ 0 ]
			ifFalse: [ k ] ].
	k := a.
	n := b min: a + 63.
	[ k <= n ] whileTrue: [
		(s basicAt: k) >= 128 ifTrue: [ ^ k ].
		k := k + 1 ].
	window := 256.
	[ k <= b ] whileTrue: [
		n := b - k + 1 min: window.
		(buffer isNil or: [ buffer size ~= n ]) ifTrue: [ buffer := ByteArray new: n ].
		buffer replaceFrom: 1 to: n with: s startingAt: k.
		found := ByteString findFirstInString: buffer inSet: map startingAt: 1.
		found > 0 ifTrue: [ ^ k + found - 1 ].
		k := k + n.
		window := window * 2 min: 65536 ].
	^ 0
]

{ #category : 'ascii' }
SimdUTFSmalltalk class >> firstWordAbove: limit in: s from: a to: b [
	"The index of the first word a to b of s above limit, or 0"

	a to: b do: [ :k | (s basicAt: k) > limit ifTrue: [ ^ k ] ].
	^ 0
]

{ #category : 'ascii' }
SimdUTFSmalltalk class >> nonAsciiMap [
	"The inclusion map of findFirstInString:inSet:startingAt: for the bytes at or above 128"

	^ #[0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
		0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
		0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
		0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
		1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
		1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
		1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
		1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1]
]
