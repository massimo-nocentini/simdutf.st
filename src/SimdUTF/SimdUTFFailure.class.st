"
I am the error code of a failed primitive of the SimdUTFPlugin, or of a backend call that fails as the primitive would (`ec`: a Symbol, such as `#'bad argument'`, or nil when the module is missing).
"
Class {
	#name : 'SimdUTFFailure',
	#superclass : 'Object',
	#instVars : [
		'ec'
	],
	#category : 'SimdUTF-Backends',
	#package : 'SimdUTF',
	#tag : 'Backends'
}

{ #category : 'instance creation' }
SimdUTFFailure class >> on: errorCode [
	"The error code of a failed primitive of the plugin (nil when the plugin is missing)"

	^ self new
		ec: errorCode;
		yourself
]

{ #category : 'accessing' }
SimdUTFFailure >> ec [
	^ ec
]

{ #category : 'accessing' }
SimdUTFFailure >> ec: errorCode [
	ec := errorCode
]

{ #category : 'testing' }
SimdUTFFailure >> isNotFound [
	"The module could not be loaded, or it has no such primitive"

	^ ec isNil or: [ ec == #'not found' ]
]

{ #category : 'testing' }
SimdUTFFailure >> simdUTFFailed [
	"Whether a backend call failed: I am a failure"

	^ true
]
