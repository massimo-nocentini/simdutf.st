"
I am the backend of the SimdUTFPlugin: the primitives of the plugin, on my class side, answer the backend protocol of `SimdUTF` themselves (`docs/SimdUTF.md`, Primitive contract). A failed primitive answers a `SimdUTFFailure` with its error code; `primInfo` answers nil.
"
Class {
	#name : 'SimdUTFPrimitives',
	#superclass : 'Object',
	#category : 'SimdUTF-Backends',
	#package : 'SimdUTF',
	#tag : 'Backends'
}

{ #category : 'primitives' }
SimdUTFPrimitives class >> primInfo [
	"{ protocol. pluginVersion. simdutfVersion. kernel. platform. kernels. forced }, or nil without the plugin"

	<primitive: 'primitiveInfo' module: 'SimdUTFPlugin' error: ec>
	^ nil
]

{ #category : 'primitives' }
SimdUTFPrimitives class >> encode: aString from: start to: stop flags: flags into: destOrNil at: index [
	"A new ByteArray, the bytes written into destOrNil, or a status word"

	<primitive: 'primitiveEncode' module: 'SimdUTFPlugin' error: ec>
	^ SimdUTFFailure on: ec
]

{ #category : 'primitives' }
SimdUTFPrimitives class >> decode: bytes from: start to: stop flags: flags wideStringClass: wideClass into: destOrNil at: index [
	"A new ByteString or wideClass instance, the characters written into destOrNil, or a status word"

	<primitive: 'primitiveDecode' module: 'SimdUTFPlugin' error: ec>
	^ SimdUTFFailure on: ec
]

{ #category : 'primitives' }
SimdUTFPrimitives class >> measure: source from: start to: stop flags: flags [
	"A SmallInteger >= 0, or a status word"

	<primitive: 'primitiveMeasure' module: 'SimdUTFPlugin' error: ec>
	^ SimdUTFFailure on: ec
]

{ #category : 'primitives' }
SimdUTFPrimitives class >> validate: source from: start to: stop flags: flags [
	"0 when valid, or a status word"

	<primitive: 'primitiveValidate' module: 'SimdUTFPlugin' error: ec>
	^ SimdUTFFailure on: ec
]

{ #category : 'primitives' }
SimdUTFPrimitives class >> base64Encode: bytes from: start to: stop options: options lineLength: lineLength lineEnd: lineEnd into: destOrNil at: index [
	"A new ByteString, the characters written into destOrNil, or a status word"

	<primitive: 'primitiveBase64Encode' module: 'SimdUTFPlugin' error: ec>
	^ SimdUTFFailure on: ec
]

{ #category : 'primitives' }
SimdUTFPrimitives class >> base64Decode: source from: start to: stop options: options lastChunk: mode into: destOrNil at: index [
	"A new ByteArray, the bytes written into destOrNil, or a status word"

	<primitive: 'primitiveBase64Decode' module: 'SimdUTFPlugin' error: ec>
	^ SimdUTFFailure on: ec
]
