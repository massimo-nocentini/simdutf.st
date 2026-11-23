"
I forward the backend protocol to another backend, and count the calls and the `OVER_BUDGET` answers (`SimdUTFMemoryTests`).
"
Class {
	#name : 'SimdUTFCountingBackend',
	#superclass : 'Object',
	#instVars : [
		'backend',
		'calls',
		'overBudgets'
	],
	#category : 'SimdUTF-Tests-Support',
	#package : 'SimdUTF-Tests',
	#tag : 'Support'
}

{ #category : 'instance creation' }
SimdUTFCountingBackend class >> on: aBackend [
	^ self new
		backend: aBackend;
		yourself
]

{ #category : 'accessing' }
SimdUTFCountingBackend >> backend: aBackend [
	backend := aBackend.
	calls := overBudgets := 0
]

{ #category : 'accessing' }
SimdUTFCountingBackend >> calls [
	^ calls
]

{ #category : 'accessing' }
SimdUTFCountingBackend >> overBudgets [
	^ overBudgets
]

{ #category : 'private' }
SimdUTFCountingBackend >> count: answer [
	calls := calls + 1.
	(answer isInteger and: [ answer < 0 and: [ (answer negated bitAnd: 3) = 1 ] ])
		ifTrue: [ overBudgets := overBudgets + 1 ].
	^ answer
]

{ #category : 'backend protocol' }
SimdUTFCountingBackend >> base64Decode: s from: a to: b options: o lastChunk: m into: d at: i [
	^ self count: (backend base64Decode: s from: a to: b options: o lastChunk: m into: d at: i)
]

{ #category : 'backend protocol' }
SimdUTFCountingBackend >> base64Encode: s from: a to: b options: o lineLength: l lineEnd: e into: d at: i [
	^ self count: (backend base64Encode: s from: a to: b options: o lineLength: l lineEnd: e into: d at: i)
]

{ #category : 'backend protocol' }
SimdUTFCountingBackend >> decode: s from: a to: b flags: f wideStringClass: w into: d at: i [
	^ self count: (backend decode: s from: a to: b flags: f wideStringClass: w into: d at: i)
]

{ #category : 'backend protocol' }
SimdUTFCountingBackend >> encode: s from: a to: b flags: f into: d at: i [
	^ self count: (backend encode: s from: a to: b flags: f into: d at: i)
]

{ #category : 'backend protocol' }
SimdUTFCountingBackend >> measure: s from: a to: b flags: f [
	^ self count: (backend measure: s from: a to: b flags: f)
]

{ #category : 'backend protocol' }
SimdUTFCountingBackend >> validate: s from: a to: b flags: f [
	^ self count: (backend validate: s from: a to: b flags: f)
]
