"
I run `SimdUTFZincEquivalenceTests` on the `#ffi` backend, `SimdUTFLibrary`.
"
Class {
	#name : 'SimdUTFFFIZincEquivalenceTests',
	#superclass : 'SimdUTFZincEquivalenceTests',
	#category : 'SimdUTF-FFI-Tests-Tests',
	#package : 'SimdUTF-FFI-Tests',
	#tag : 'Tests'
}

{ #category : 'testing' }
SimdUTFFFIZincEquivalenceTests class >> isAbstract [
	^ false
]

{ #category : 'building suites' }
SimdUTFFFIZincEquivalenceTests class >> testParameters [
	^ ParametrizedTestMatrix new
		forSelector: #backendName addOptions: #( #ffi );
		yourself
]

{ #category : 'accessing' }
SimdUTFFFIZincEquivalenceTests >> backendObject [
	SimdUTFLibrary isAvailable ifFalse: [ self skip: 'no libSimdUTFFFI' ].
	^ SimdUTFLibrary
]
