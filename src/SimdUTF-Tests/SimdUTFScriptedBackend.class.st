"
I am a fake backend for `SimdUTFFacadeTests`: I answer queued values to the backend protocol, and count the calls.
"
Class {
	#name : 'SimdUTFScriptedBackend',
	#superclass : 'Object',
	#instVars : [
		'answers',
		'calls'
	],
	#category : 'SimdUTF-Tests-Support',
	#package : 'SimdUTF-Tests',
	#tag : 'Support'
}

{ #category : 'instance creation' }
SimdUTFScriptedBackend class >> answering: aCollection [
	^ self new
		answers: aCollection;
		yourself
]

{ #category : 'accessing' }
SimdUTFScriptedBackend >> answers: aCollection [
	answers := aCollection asOrderedCollection.
	calls := 0
]

{ #category : 'accessing' }
SimdUTFScriptedBackend >> calls [
	^ calls
]

{ #category : 'private' }
SimdUTFScriptedBackend >> next [
	calls := calls + 1.
	^ answers removeFirst
]

{ #category : 'backend protocol' }
SimdUTFScriptedBackend >> base64Decode: s from: a to: b options: o lastChunk: m into: d at: i [
	^ self next
]

{ #category : 'backend protocol' }
SimdUTFScriptedBackend >> base64Encode: s from: a to: b options: o lineLength: l lineEnd: e into: d at: i [
	^ self next
]

{ #category : 'backend protocol' }
SimdUTFScriptedBackend >> decode: s from: a to: b flags: f wideStringClass: w into: d at: i [
	^ self next
]

{ #category : 'backend protocol' }
SimdUTFScriptedBackend >> encode: s from: a to: b flags: f into: d at: i [
	^ self next
]

{ #category : 'backend protocol' }
SimdUTFScriptedBackend >> measure: s from: a to: b flags: f [
	^ self next
]

{ #category : 'backend protocol' }
SimdUTFScriptedBackend >> validate: s from: a to: b flags: f [
	^ self next
]
