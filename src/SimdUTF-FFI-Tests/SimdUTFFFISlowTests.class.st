"
I run `SimdUTFSlowTests` on the `#ffi` backend, `SimdUTFLibrary`: large results made pinned in old space; skipped unless the environment has `SU_SLOW`.
"
Class {
	#name : 'SimdUTFFFISlowTests',
	#superclass : 'SimdUTFSlowTests',
	#category : 'SimdUTF-FFI-Tests-Tests',
	#package : 'SimdUTF-FFI-Tests',
	#tag : 'Tests'
}

{ #category : 'testing' }
SimdUTFFFISlowTests class >> isAbstract [
	^ false
]

{ #category : 'building suites' }
SimdUTFFFISlowTests class >> testParameters [
	^ ParametrizedTestMatrix new
		forSelector: #backendName addOptions: #( #ffi );
		yourself
]

{ #category : 'accessing' }
SimdUTFFFISlowTests >> backendObject [
	SimdUTFLibrary isAvailable ifFalse: [ self skip: 'no libSimdUTFFFI' ].
	^ SimdUTFLibrary
]
