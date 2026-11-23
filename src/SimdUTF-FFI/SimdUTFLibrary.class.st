"
I am `libSimdUTFFFI`, the engine of the SimdUTFPlugin built as a library of its own, which I call through the FFI of the image (`plugins/SimdUTFPlugin/include/ffi/suFFI.h` of https://github.com/massimo-nocentini/pharo-vm has the contract).

## The backend protocol

My class side answers the backend protocol of `SimdUTF` as the primitives answer it: the same results, status words and failures, in the same order, for the sources and destinations whose kinds `simdUTFUnits` names (`ByteArray`, `ByteString`, `ByteSymbol`, `WideString`, `WideSymbol` and their subclasses, `CompiledCode` excepted), the only ones the facade passes. Any other byte or word object, which the primitive takes (a `WordArray`, a `LargePositiveInteger`...), is `#'bad argument'` here, as in `SimdUTFSmalltalk`.

The library sees addresses, not objects, so the checks of the primitive run in Smalltalk first (`SimdUTFSmalltalk class>>checkEncode:...` and the like), before anything is pinned or copied:

- the kinds of the arguments,
- the numbers,
- the ranges,
- the class argument,
- and the destination (its kind, not the source, not read-only, the index).

## Sources, results and destinations

- A source is read in place when it is exactly a `ByteArray`, a `ByteString` or a `WideString` (`simdUTFFFIEncoding`), else from a copy of its units (`simdUTFPassableCopy`: a Symbol, an instance of a subclass).
- A result is made in two calls: one that sizes it (`su_ffi_measure`, or the base64 formula), then one that writes it into a new object, made pinned and unpinned once the call returns.
- A destination is written in place when it is exactly a `ByteArray`, a `ByteString` or a `WideString`, else through a copy of its units, copied back when the call succeeds.

An object is pinned for the call only, and left as pinned as it was.

## Threads and processes

Callouts use the default same-thread runner (`FFILibrary>>runner`), which the pinning needs: under a runner of another thread one process could unpin an object while the callout of another one reads it. The same can happen between the green threads of one OS thread (a process preempted inside its bracket lets the others of its priority run): an object is pinned, used and unpinned under a reentrant Mutex (`pinLock`), so that a process never unpins what another one still reads.

Code outside me that unpins an object I am given is its own business.

## The library

I look for the library in the directories of the VM, the image and the system (`FFIUnix64LibraryFinder` and the like), as `libSimdUTFFFI.so`, `libSimdUTFFFI.dylib`, `SimdUTFFFI.dll` or `libSimdUTFFFI.dll`; `libraryPath:` names it instead.
"
Class {
	#name : 'SimdUTFLibrary',
	#superclass : 'FFILibrary',
	#classVars : [
		'Availability',
		'LibraryPath',
		'MinimumUnits',
		'PinLock'
	],
	#category : 'SimdUTF-FFI-Library',
	#package : 'SimdUTF-FFI',
	#tag : 'Library'
}

{ #category : 'backend protocol' }
SimdUTFLibrary class >> encode: s from: a to: b flags: f into: d at: i [
	"As primitiveEncode"

	^ self uniqueInstance encode: s from: a to: b flags: f into: d at: i
]

{ #category : 'backend protocol' }
SimdUTFLibrary class >> decode: s from: a to: b flags: f wideStringClass: w into: d at: i [
	"As primitiveDecode"

	^ self uniqueInstance decode: s from: a to: b flags: f wideStringClass: w into: d at: i
]

{ #category : 'backend protocol' }
SimdUTFLibrary class >> measure: s from: a to: b flags: f [
	"As primitiveMeasure"

	^ self uniqueInstance measure: s from: a to: b flags: f
]

{ #category : 'backend protocol' }
SimdUTFLibrary class >> validate: s from: a to: b flags: f [
	"As primitiveValidate"

	^ self uniqueInstance validate: s from: a to: b flags: f
]

{ #category : 'backend protocol' }
SimdUTFLibrary class >> base64Encode: s from: a to: b options: o lineLength: l lineEnd: e into: d at: i [
	"As primitiveBase64Encode"

	^ self uniqueInstance base64Encode: s from: a to: b options: o lineLength: l lineEnd: e into: d at: i
]

{ #category : 'backend protocol' }
SimdUTFLibrary class >> base64Decode: s from: a to: b options: o lastChunk: m into: d at: i [
	"As primitiveBase64Decode"

	^ self uniqueInstance base64Decode: s from: a to: b options: o lastChunk: m into: d at: i
]

{ #category : 'class initialization' }
SimdUTFLibrary class >> initialize [
	PinLock := Mutex new
]

{ #category : 'private' }
SimdUTFLibrary class >> pinLock [
	"The Mutex under which an object is pinned, its address used and the object unpinned (with:address:); reentrant for its owner.  Callouts of the same-thread runner stop the whole VM anyway, so serializing them costs no parallelism"

	^ PinLock ifNil: [ PinLock := Mutex new ]
]

{ #category : 'accessing' }
SimdUTFLibrary class >> minimumUnits [
	"The smallest source, in units, that SimdUTF gives me; below it the Smalltalk backend is faster"

	^ MinimumUnits ifNil: [ 64 ]
]

{ #category : 'accessing' }
SimdUTFLibrary class >> minimumUnits: anIntegerOrNil [
	"The smallest source, in units, that SimdUTF gives me; nil for the default"

	MinimumUnits := anIntegerOrNil
]

{ #category : 'accessing' }
SimdUTFLibrary class >> protocol [
	"The version of suFFI.h that I speak (SU_FFI_PROTOCOL); a library that answers another one, or 0 (no usable kernel), is not used"

	^ 1
]

{ #category : 'testing' }
SimdUTFLibrary class >> isAvailable [
	"Whether the library is found and speaks my protocol, asked once a session"

	(Availability notNil and: [ Availability first == Smalltalk session ]) ifTrue: [ ^ Availability last ].
	Availability := {
		Smalltalk session.
		[ self uniqueInstance primProtocol = self protocol ]
			on: Error
			do: [ :error | error return: false ] }.
	^ Availability last
]

{ #category : 'accessing' }
SimdUTFLibrary class >> libraryPath [
	"The path of the library, or nil when it is looked for"

	^ LibraryPath
]

{ #category : 'accessing' }
SimdUTFLibrary class >> libraryPath: aStringOrNil [
	"Use the library at aStringOrNil, or look for it when nil.  The callouts made so far keep the library they found until they are reset, which is done here, and SimdUTF probes the library again.  Once a library is loaded its functions stay in the process: a callout whose library is not found finds them there, until the image is started again"

	LibraryPath := aStringOrNil.
	Availability := nil.
	self resetCallouts.
	SimdUTF resetBackend
]

{ #category : 'private' }
SimdUTFLibrary class >> resetCallouts [
	"Put back the methods of my callouts as written, so that each one is made again, for the library named now, at its next call.  Not FFIMethodRegistry>>resetSingleClass:, which removes the methods from its set while it walks the set: a removal can move a method of mine to a slot already walked, and that callout keeps the library it found"

	| registry methods |
	registry := FFIMethodRegistry uniqueInstance.
	methods := (registry compiledMethods select: [ :each | each methodClass == self ]) asArray.
	methods do: [ :each |
		registry resetMethod: each.
		registry compiledMethods remove: each ifAbsent: [ nil ] ]
]

{ #category : 'accessing' }
SimdUTFLibrary class >> implementationName [
	"The simdutf kernel of the library, after its SIMDUTF_FORCE_IMPLEMENTATION guard: haswell, westmere, arm64, fallback..."

	^ self uniqueInstance primImplementation
]

{ #category : 'accessing' }
SimdUTFLibrary class >> simdutfVersion [
	"The version of simdutf in the library, 9.4.0"

	^ self uniqueInstance primSimdutfVersion
]

{ #category : 'accessing' }
SimdUTFLibrary class >> forcedImplementation [
	"'' when SIMDUTF_FORCE_IMPLEMENTATION is unset or empty, the kernel it names when the library honours it, else 'refused <value>'"

	^ self uniqueInstance primForced
]

{ #category : 'backend protocol' }
SimdUTFLibrary >> encode: s from: a to: b flags: f into: d at: i [
	"As primitiveEncode: the bytes are measured (su_ffi_measure, ENCODED), then written (su_ffi_encode) into a new ByteArray of that size, or into d"

	| source |
	(SimdUTFSmalltalk checkEncode: s from: a to: b flags: f into: d at: i) ifNotNil: [ :failure | ^ failure ].
	source := self passable: s.
	^ self with: source address: [ :address |
		| words units |
		words := source simdUTFFFIEncoding.
		units := source basicSize.
		d
			ifNil: [
				self
					new: ByteArray
					units: (self primMeasure: address words: words units: units start0: a - 1 stop0: b flags: f)
					unitBytes: 1
					during: [ :dst :dstUnits |
						self primEncode: address words: words units: units start0: a - 1 stop0: b flags: f
							dst: dst dstUnits: dstUnits at0: 0 ] ]
			ifNotNil: [
				self into: d at: i during: [ :dst :dstWords :dstUnits |
					self primEncode: address words: words units: units start0: a - 1 stop0: b flags: f
						dst: dst dstUnits: dstUnits at0: i - 1 ] ] ]
]

{ #category : 'backend protocol' }
SimdUTFLibrary >> decode: s from: a to: b flags: f wideStringClass: w into: d at: i [
	"As primitiveDecode: the characters are measured (su_ffi_measure, DECODED with the encoding and the BOM flag of f, which answers chars * 2 + wide), then written (su_ffi_decode) into a new instance of w (for wide characters, or SU_F_WIDE) or of ByteString, or into d.  With SU_F_LATIN1 and wide characters, the decode into an empty ByteString answers NOT_LATIN1 at its position, as the primitive does, and nothing of the size of the text is made"

	| source |
	(SimdUTFSmalltalk checkDecode: s from: a to: b flags: f wideStringClass: w into: d at: i)
		ifNotNil: [ :failure | ^ failure ].
	source := self passable: s.
	^ self with: source address: [ :address |
		| units measure wide |
		units := source basicSize.
		d
			ifNil: [
				measure := self primMeasure: address words: 0 units: units start0: a - 1 stop0: b flags: 64 + (f bitAnd: 15).
				"SU_F_LATIN1, and the text is wide: the decode into an empty ByteString answers NOT_LATIN1 at its position, which the engine checks before the room; no result of the size of the text is made"
				(measure >= 0 and: [ (f bitAnd: 32) ~= 0 and: [ measure odd ] ]) ifTrue: [
					^ self new: ByteString units: 0 unitBytes: 1 during: [ :dst :dstUnits |
						self primDecode: address units: units start0: a - 1 stop0: b flags: f
							dst: dst dstWords: 0 dstUnits: dstUnits at0: 0 ] ].
				wide := (f bitAnd: 16) ~= 0 or: [ (f bitAnd: 32) = 0 and: [ measure odd ] ].
				self
					new: (wide ifTrue: [ w ] ifFalse: [ ByteString ])
					units: (measure < 0 ifTrue: [ measure ] ifFalse: [ measure bitShift: -1 ])
					unitBytes: (wide ifTrue: [ 4 ] ifFalse: [ 1 ])
					during: [ :dst :dstUnits |
						self primDecode: address units: units start0: a - 1 stop0: b flags: f
							dst: dst dstWords: (wide ifTrue: [ 1 ] ifFalse: [ 0 ]) dstUnits: dstUnits at0: 0 ] ]
			ifNotNil: [
				self into: d at: i during: [ :dst :dstWords :dstUnits |
					self primDecode: address units: units start0: a - 1 stop0: b flags: f
						dst: dst dstWords: dstWords dstUnits: dstUnits at0: i - 1 ] ] ]
]

{ #category : 'backend protocol' }
SimdUTFLibrary >> measure: s from: a to: b flags: f [
	"As primitiveMeasure"

	| source |
	(SimdUTFSmalltalk checkMeasure: s from: a to: b flags: f) ifNotNil: [ :failure | ^ failure ].
	source := self passable: s.
	^ self answer: (self with: source address: [ :address |
		self primMeasure: address words: source simdUTFFFIEncoding units: source basicSize start0: a - 1 stop0: b flags: f ])
]

{ #category : 'backend protocol' }
SimdUTFLibrary >> validate: s from: a to: b flags: f [
	"As primitiveValidate"

	| source |
	(SimdUTFSmalltalk checkValidate: s from: a to: b flags: f) ifNotNil: [ :failure | ^ failure ].
	source := self passable: s.
	^ self answer: (self with: source address: [ :address |
		self primValidate: address words: source simdUTFFFIEncoding units: source basicSize start0: a - 1 stop0: b flags: f ])
]

{ #category : 'backend protocol' }
SimdUTFLibrary >> base64Encode: s from: a to: b options: o lineLength: l lineEnd: e into: d at: i [
	"As primitiveBase64Encode: the characters are counted by the formula of su_ffi_base64_encoded_size (SimdUTFSmalltalk class>>base64SizeOf:options:lineLength:lineEnd:), then written (su_ffi_base64_encode) into a new ByteString of that size, or into d"

	| source |
	(SimdUTFSmalltalk checkBase64Encode: s from: a to: b options: o lineLength: l lineEnd: e into: d at: i)
		ifNotNil: [ :failure | ^ failure ].
	source := self passable: s.
	^ self with: source address: [ :address |
		| units |
		units := source basicSize.
		d
			ifNil: [
				self
					new: ByteString
					units: (SimdUTFSmalltalk base64SizeOf: b - a + 1 options: o lineLength: l lineEnd: e)
					unitBytes: 1
					during: [ :dst :dstUnits |
						self primBase64Encode: address units: units start0: a - 1 stop0: b options: o lineLength: l lineEnd: e
							dst: dst dstUnits: dstUnits at0: 0 ] ]
			ifNotNil: [
				self into: d at: i during: [ :dst :dstWords :dstUnits |
					self primBase64Encode: address units: units start0: a - 1 stop0: b options: o lineLength: l lineEnd: e
						dst: dst dstUnits: dstUnits at0: i - 1 ] ] ]
]

{ #category : 'backend protocol' }
SimdUTFLibrary >> base64Decode: s from: a to: b options: o lastChunk: m into: d at: i [
	"As primitiveBase64Decode: the bytes are measured (su_ffi_measure, BASE64: the portable measure, exact for every input that decodes), then written (su_ffi_base64_decode) into a new ByteArray of that size, or into d.  On an invalid input the new ByteArray is left to the garbage collector, as the primitive leaves its own"

	| source |
	(SimdUTFSmalltalk checkBase64Decode: s from: a to: b options: o lastChunk: m into: d at: i)
		ifNotNil: [ :failure | ^ failure ].
	source := self passable: s.
	^ self with: source address: [ :address |
		| units |
		units := source basicSize.
		d
			ifNil: [
				self
					new: ByteArray
					units: (self primMeasure: address words: 0 units: units start0: a - 1 stop0: b flags: 128)
					unitBytes: 1
					during: [ :dst :dstUnits |
						self primBase64Decode: address units: units start0: a - 1 stop0: b options: o lastChunk: m
							dst: dst dstUnits: dstUnits at0: 0 ] ]
			ifNotNil: [
				self into: d at: i during: [ :dst :dstWords :dstUnits |
					self primBase64Decode: address units: units start0: a - 1 stop0: b options: o lastChunk: m
						dst: dst dstUnits: dstUnits at0: i - 1 ] ] ]
]

{ #category : 'private' }
SimdUTFLibrary >> answer: anInteger [
	"The answer of the backend protocol for an answer of the library: anInteger, unless it is a status word of status 0, a failure of the primitive (SU_FFI_BAD_ARGUMENT, SU_FFI_BAD_INDEX), which the checks in Smalltalk make impossible: then that SimdUTFFailure"

	(anInteger < 0 and: [ (anInteger negated bitAnd: 3) = 0 ]) ifFalse: [ ^ anInteger ].
	^ SimdUTFFailure on: (anInteger = -8
		ifTrue: [ #'bad index' ]
		ifFalse: [ #'bad argument' ])
]

{ #category : 'private' }
SimdUTFLibrary >> into: d at: i during: aBlock [
	"The answer of aBlock for the address of the destination d, whether the library writes words into it (0 or 1) and its units: d itself, pinned meanwhile, when the FFI passes it in place (exactly a ByteArray, a ByteString or a WideString); else a copy of its units (simdUTFPassableCopy), copied back into the units of d from i on when aBlock answers the units written (simdUTFReplaceFrom:to:with:startingAt:, which no subclass overrides: ExternalAddress>>replaceFrom:to:with:startingAt: would write through the address that d holds)"

	| target written |
	target := self passable: d.
	target ifNil: [ ^ SimdUTFFailure on: #'bad argument' ].
	written := self with: target address: [ :address |
		aBlock value: address value: target simdUTFFFIEncoding value: target basicSize ].
	(target ~~ d and: [ written > 0 ]) ifTrue: [
		d simdUTFReplaceFrom: i to: i + written - 1 with: target startingAt: i ].
	^ self answer: written
]

{ #category : 'private' }
SimdUTFLibrary >> new: aClass units: units unitBytes: unitBytes during: aBlock [
	"A new instance of aClass with units units (of unitBytes bytes each), made pinned in old space for aBlock, which answers what the library wrote into it from its address, and unpinned once aBlock returns: the instance when aBlock answers a count, else that status word.  A negative units is the status word of the sizing call, answered as it is, and nothing is made"

	| result written |
	units < 0 ifTrue: [ ^ self answer: units ].
	SimdUTF roomFor: units * unitBytes.
	result := aClass basicNewPinned: units.
	written := [ aBlock value: (PointerUtils oopForObject: result) value: units ]
		ensure: [ result unpinInMemory ].
	^ written < 0
		ifTrue: [ self answer: written ]
		ifFalse: [ result ]
]

{ #category : 'private' }
SimdUTFLibrary >> passable: anObject [
	"anObject, which the FFI passes in place, pinned, when it has a simdUTFFFIEncoding (exactly a ByteArray, a ByteString or a WideString); else its simdUTFPassableCopy, a ByteArray, ByteString or WideString of the same units, or nil"

	^ anObject simdUTFFFIEncoding
		ifNil: [ anObject simdUTFPassableCopy ]
		ifNotNil: [ anObject ]
]

{ #category : 'private' }
SimdUTFLibrary >> with: anObject address: aBlock [
	"The value of aBlock for the address of the first unit of anObject, pinned meanwhile (pinInMemory answers the previous state, which is restored).  Pinning a young object copies it to old space and leaves a forwarder in anObject; the send of yourself follows it, so that the primitive of oopForObject: gets the object, not the forwarder on which it would fail and be retried (some 17 us a call).
	The whole of it runs under pinLock: the previous state is the truth only when no other process pins and unpins anObject meanwhile.  Without the lock, a process B that pinned an object that a process A had pinned would leave the unpinning to A, which could unpin it while B still uses its address (processPreemptionYields: a process preempted between its callouts lets the others of its priority run).  The lock is reentrant, so the destination of an into: form is pinned inside the bracket of the source"

	^ self class pinLock critical: [
		| wasPinned |
		wasPinned := anObject pinInMemory.
		[ aBlock value: (PointerUtils oopForObject: anObject yourself) ]
			ensure: [ wasPinned ifFalse: [ anObject unpinInMemory ] ] ]
]

{ #category : 'accessing - platform' }
SimdUTFLibrary >> libraryNamed: aString finder: aFinderClass [
	^ LibraryPath ifNil: [ aFinderClass findLibrary: aString ]
]

{ #category : 'accessing - platform' }
SimdUTFLibrary >> macLibraryName [
	^ self libraryNamed: 'libSimdUTFFFI.dylib' finder: FFIMacLibraryFinder
]

{ #category : 'accessing - platform' }
SimdUTFLibrary >> unix64LibraryName [
	^ self unixLibraryName
]

{ #category : 'accessing - platform' }
SimdUTFLibrary >> unixLibraryName [
	^ self libraryNamed: 'libSimdUTFFFI.so' finder: FFIUnix64LibraryFinder
]

{ #category : 'accessing - platform' }
SimdUTFLibrary >> win32LibraryName [
	^ LibraryPath ifNil: [ FFIWindowsLibraryFinder findAnyLibrary: #( 'SimdUTFFFI.dll' 'libSimdUTFFFI.dll' ) ]
]

{ #category : 'primitives' }
SimdUTFLibrary >> primProtocol [
	^ self ffiCall: #( int64 su_ffi_protocol ( ) )
]

{ #category : 'primitives' }
SimdUTFLibrary >> primSimdutfVersion [
	^ self ffiCall: #( String su_ffi_simdutf_version ( ) )
]

{ #category : 'primitives' }
SimdUTFLibrary >> primImplementation [
	^ self ffiCall: #( String su_ffi_implementation ( ) )
]

{ #category : 'primitives' }
SimdUTFLibrary >> primForced [
	^ self ffiCall: #( String su_ffi_forced ( ) )
]

{ #category : 'primitives' }
SimdUTFLibrary >> primEncode: source words: words units: units start0: start0 stop0: stop0 flags: flags dst: dst dstUnits: dstUnits at0: at0 [
	^ self ffiCall: #( int64 su_ffi_encode ( void * source , int64 words , int64 units , int64 start0 , int64 stop0 , int64 flags , void * dst , int64 dstUnits , int64 at0 ) )
]

{ #category : 'primitives' }
SimdUTFLibrary >> primDecode: source units: units start0: start0 stop0: stop0 flags: flags dst: dst dstWords: dstWords dstUnits: dstUnits at0: at0 [
	^ self ffiCall: #( int64 su_ffi_decode ( void * source , int64 units , int64 start0 , int64 stop0 , int64 flags , void * dst , int64 dstWords , int64 dstUnits , int64 at0 ) )
]

{ #category : 'primitives' }
SimdUTFLibrary >> primMeasure: source words: words units: units start0: start0 stop0: stop0 flags: flags [
	^ self ffiCall: #( int64 su_ffi_measure ( void * source , int64 words , int64 units , int64 start0 , int64 stop0 , int64 flags ) )
]

{ #category : 'primitives' }
SimdUTFLibrary >> primValidate: source words: words units: units start0: start0 stop0: stop0 flags: flags [
	^ self ffiCall: #( int64 su_ffi_validate ( void * source , int64 words , int64 units , int64 start0 , int64 stop0 , int64 flags ) )
]

{ #category : 'primitives' }
SimdUTFLibrary >> primBase64Encode: source units: units start0: start0 stop0: stop0 options: options lineLength: lineLength lineEnd: lineEnd dst: dst dstUnits: dstUnits at0: at0 [
	^ self ffiCall: #( int64 su_ffi_base64_encode ( void * source , int64 units , int64 start0 , int64 stop0 , int64 options , int64 lineLength , int64 lineEnd , void * dst , int64 dstUnits , int64 at0 ) )
]

{ #category : 'primitives' }
SimdUTFLibrary >> primBase64Decode: source units: units start0: start0 stop0: stop0 options: options lastChunk: lastChunk dst: dst dstUnits: dstUnits at0: at0 [
	^ self ffiCall: #( int64 su_ffi_base64_decode ( void * source , int64 units , int64 start0 , int64 stop0 , int64 options , int64 lastChunk , void * dst , int64 dstUnits , int64 at0 ) )
]

{ #category : 'primitives' }
SimdUTFLibrary >> primBase64EncodedSize: n options: options lineLength: lineLength lineEnd: lineEnd [
	^ self ffiCall: #( int64 su_ffi_base64_encoded_size ( int64 n , int64 options , int64 lineLength , int64 lineEnd ) )
]
