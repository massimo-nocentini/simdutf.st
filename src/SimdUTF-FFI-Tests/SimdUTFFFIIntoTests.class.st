"
I run `SimdUTFIntoTests` on the `#ffi` backend, `SimdUTFLibrary`.
"
Class {
	#name : 'SimdUTFFFIIntoTests',
	#superclass : 'SimdUTFIntoTests',
	#category : 'SimdUTF-FFI-Tests-Tests',
	#package : 'SimdUTF-FFI-Tests',
	#tag : 'Tests'
}

{ #category : 'testing' }
SimdUTFFFIIntoTests class >> isAbstract [
	^ false
]

{ #category : 'building suites' }
SimdUTFFFIIntoTests class >> testParameters [
	^ ParametrizedTestMatrix new
		forSelector: #backendName addOptions: #( #ffi );
		yourself
]

{ #category : 'accessing' }
SimdUTFFFIIntoTests >> backendObject [
	SimdUTFLibrary isAvailable ifFalse: [ self skip: 'no libSimdUTFFFI' ].
	^ SimdUTFLibrary
]
