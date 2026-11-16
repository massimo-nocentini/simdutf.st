"
I am the abstract test of a backend of SimdUTF: each subclass runs once per backend, hook #backend set to backendObject.
"
Class {
	#name : 'SimdUTFBackendTestCase',
	#superclass : 'ParametrizedTestCase',
	#instVars : [
		'backendName'
	],
	#category : 'SimdUTF-Tests-Support',
	#package : 'SimdUTF-Tests',
	#tag : 'Support'
}

{ #category : 'testing' }
SimdUTFBackendTestCase class >> isAbstract [
	^ self == SimdUTFBackendTestCase
]

{ #category : 'building suites' }
SimdUTFBackendTestCase class >> testParameters [
	^ ParametrizedTestMatrix new
		forSelector: #backendName addOptions: #( #plugin #smalltalk );
		yourself
]

{ #category : 'accessing' }
SimdUTFBackendTestCase >> backendName [
	^ backendName
]

{ #category : 'accessing' }
SimdUTFBackendTestCase >> backendName: aSymbol [
	backendName := aSymbol
]

{ #category : 'accessing' }
SimdUTFBackendTestCase >> backendObject [
	"The object that answers the backend protocol for backendName"

	backendName == #plugin ifTrue: [
		SimdUTF pluginAvailable ifFalse: [ self skip: 'no SimdUTFPlugin' ].
		^ SimdUTFPrimitives ].
	^ SimdUTFSmalltalk
]

{ #category : 'running' }
SimdUTFBackendTestCase >> setUp [
	super setUp.
	SimdUTF testHook: #backend value: self backendObject
]

{ #category : 'running' }
SimdUTFBackendTestCase >> tearDown [
	SimdUTF
		testHook: #backend value: nil;
		testHook: #pluginMissing value: nil;
		testHook: #fallbackMissing value: nil.
	super tearDown
]
