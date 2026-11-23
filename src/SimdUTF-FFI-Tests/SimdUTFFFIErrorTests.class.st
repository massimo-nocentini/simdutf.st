"
I run `SimdUTFErrorTests` on the `#ffi` backend, `SimdUTFLibrary`.
"
Class {
	#name : 'SimdUTFFFIErrorTests',
	#superclass : 'SimdUTFErrorTests',
	#category : 'SimdUTF-FFI-Tests-Tests',
	#package : 'SimdUTF-FFI-Tests',
	#tag : 'Tests'
}

{ #category : 'testing' }
SimdUTFFFIErrorTests class >> isAbstract [
	^ false
]

{ #category : 'building suites' }
SimdUTFFFIErrorTests class >> testParameters [
	^ ParametrizedTestMatrix new
		forSelector: #backendName addOptions: #( #ffi );
		yourself
]

{ #category : 'accessing' }
SimdUTFFFIErrorTests >> backendObject [
	SimdUTFLibrary isAvailable ifFalse: [ self skip: 'no libSimdUTFFFI' ].
	^ SimdUTFLibrary
]
