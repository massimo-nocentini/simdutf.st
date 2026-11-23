"
I run `SimdUTFBase64EncoderTests` on the `#ffi` backend, `SimdUTFLibrary`.
"
Class {
	#name : 'SimdUTFFFIBase64EncoderTests',
	#superclass : 'SimdUTFBase64EncoderTests',
	#category : 'SimdUTF-FFI-Tests-Tests',
	#package : 'SimdUTF-FFI-Tests',
	#tag : 'Tests'
}

{ #category : 'testing' }
SimdUTFFFIBase64EncoderTests class >> isAbstract [
	^ false
]

{ #category : 'building suites' }
SimdUTFFFIBase64EncoderTests class >> testParameters [
	^ ParametrizedTestMatrix new
		forSelector: #backendName addOptions: #( #ffi );
		yourself
]

{ #category : 'accessing' }
SimdUTFFFIBase64EncoderTests >> backendObject [
	SimdUTFLibrary isAvailable ifFalse: [ self skip: 'no libSimdUTFFFI' ].
	^ SimdUTFLibrary
]
