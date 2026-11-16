"
I am libSimdUTFFFI, the engine of the SimdUTFPlugin built as a library of its own, which I call through the FFI of the image (plugins/SimdUTFPlugin/include/ffi/suFFI.h of https://github.com/massimo-nocentini/pharo-vm has the contract).

My class side answers the backend protocol of SimdUTF as the primitives answer it, with their checks run in Smalltalk first.  Callouts use the default same-thread runner: sources and destinations are pinned for the call only, which is correct there alone.
"
Class {
	#name : 'SimdUTFLibrary',
	#superclass : 'FFILibrary',
	#classVars : [
		'Availability',
		'LibraryPath',
		'MinimumUnits'
	],
	#category : 'SimdUTF-FFI-Library',
	#package : 'SimdUTF-FFI',
	#tag : 'Library'
}

{ #category : 'backend protocol' }
SimdUTFLibrary class >> encode: s from: a to: b flags: f into: d at: i [
	"As primitiveEncode"

	self shouldBeImplemented
]

{ #category : 'backend protocol' }
SimdUTFLibrary class >> decode: s from: a to: b flags: f wideStringClass: w into: d at: i [
	"As primitiveDecode"

	self shouldBeImplemented
]

{ #category : 'backend protocol' }
SimdUTFLibrary class >> measure: s from: a to: b flags: f [
	"As primitiveMeasure"

	self shouldBeImplemented
]

{ #category : 'backend protocol' }
SimdUTFLibrary class >> validate: s from: a to: b flags: f [
	"As primitiveValidate"

	self shouldBeImplemented
]

{ #category : 'backend protocol' }
SimdUTFLibrary class >> base64Encode: s from: a to: b options: o lineLength: l lineEnd: e into: d at: i [
	"As primitiveBase64Encode"

	self shouldBeImplemented
]

{ #category : 'backend protocol' }
SimdUTFLibrary class >> base64Decode: s from: a to: b options: o lastChunk: m into: d at: i [
	"As primitiveBase64Decode"

	self shouldBeImplemented
]

{ #category : 'accessing' }
SimdUTFLibrary class >> minimumUnits [
	"The smallest source, in units, that SimdUTF gives me; below it the Smalltalk backend is faster"

	^ MinimumUnits ifNil: [ 64 ]
]

{ #category : 'accessing' }
SimdUTFLibrary class >> minimumUnits: anInteger [
	MinimumUnits := anInteger
]

{ #category : 'testing' }
SimdUTFLibrary class >> isAvailable [
	"Whether the library is found and speaks the protocol, asked once a session"

	self shouldBeImplemented
]

{ #category : 'accessing' }
SimdUTFLibrary class >> libraryPath [
	"The path of the library, or nil when it is looked for"

	self shouldBeImplemented
]

{ #category : 'accessing' }
SimdUTFLibrary class >> libraryPath: aStringOrNil [
	"Use the library at aStringOrNil, or look for it when nil"

	self shouldBeImplemented
]

{ #category : 'private' }
SimdUTFLibrary class >> with: anObject address: aBlock [
	"The value of aBlock for the address of anObject, pinned meanwhile; pinInMemory answers the previous state"

	| wasPinned |
	wasPinned := anObject pinInMemory.
	^ [ aBlock value: (PointerUtils oopForObject: anObject) ]
		ensure: [ wasPinned ifFalse: [ anObject unpinInMemory ] ]
]
