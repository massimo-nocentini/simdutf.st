"
I run `SimdUTFSemanticsTests` on the `#ffi` backend, `SimdUTFLibrary`.
"
Class {
	#name : 'SimdUTFFFISemanticsTests',
	#superclass : 'SimdUTFSemanticsTests',
	#category : 'SimdUTF-FFI-Tests-Tests',
	#package : 'SimdUTF-FFI-Tests',
	#tag : 'Tests'
}

{ #category : 'testing' }
SimdUTFFFISemanticsTests class >> isAbstract [
	^ false
]

{ #category : 'building suites' }
SimdUTFFFISemanticsTests class >> testParameters [
	^ ParametrizedTestMatrix new
		forSelector: #backendName addOptions: #( #ffi );
		yourself
]

{ #category : 'accessing' }
SimdUTFFFISemanticsTests >> backendObject [
	SimdUTFLibrary isAvailable ifFalse: [ self skip: 'no libSimdUTFFFI' ].
	^ SimdUTFLibrary
]
