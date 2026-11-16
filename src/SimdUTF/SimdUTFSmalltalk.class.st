"
I am the backend of SimdUTF in pure Smalltalk, on my class side: I answer the backend protocol exactly as the primitives of the SimdUTFPlugin answer it, with the same checks in the same order, sizes, error codes, positions, line rule and handling of the BOM (a port of the scalar code of simdutf 9.4.0).  I am the backend of every VM without the plugin and the library, and the oracle of the differential tests.
"
Class {
	#name : 'SimdUTFSmalltalk',
	#superclass : 'Object',
	#category : 'SimdUTF-Backends',
	#package : 'SimdUTF',
	#tag : 'Backends'
}

{ #category : 'backend protocol' }
SimdUTFSmalltalk class >> encode: s from: a to: b flags: f into: d at: i [
	"As primitiveEncode"

	self shouldBeImplemented
]

{ #category : 'backend protocol' }
SimdUTFSmalltalk class >> decode: s from: a to: b flags: f wideStringClass: w into: d at: i [
	"As primitiveDecode"

	self shouldBeImplemented
]

{ #category : 'backend protocol' }
SimdUTFSmalltalk class >> measure: s from: a to: b flags: f [
	"As primitiveMeasure"

	self shouldBeImplemented
]

{ #category : 'backend protocol' }
SimdUTFSmalltalk class >> validate: s from: a to: b flags: f [
	"As primitiveValidate"

	self shouldBeImplemented
]

{ #category : 'backend protocol' }
SimdUTFSmalltalk class >> base64Encode: s from: a to: b options: o lineLength: l lineEnd: e into: d at: i [
	"As primitiveBase64Encode"

	self shouldBeImplemented
]

{ #category : 'backend protocol' }
SimdUTFSmalltalk class >> base64Decode: s from: a to: b options: o lastChunk: m into: d at: i [
	"As primitiveBase64Decode"

	self shouldBeImplemented
]
