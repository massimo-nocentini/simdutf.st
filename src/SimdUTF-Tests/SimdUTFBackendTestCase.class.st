"
I am the abstract test of a backend of `SimdUTF`: each subclass runs once per backend, hook `#backend` set to `backendObject`.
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

{ #category : 'accessing' }
SimdUTFBackendTestCase class >> defaultTimeLimit [
	"The tests that compare with Zinc convert strings of 64 KiB through Zinc, which takes 7 to 9 s in the WebAssembly VMs on its own: the default limit of 10 s is hit as soon as the machine is busy"

	^ 120 seconds
]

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

{ #category : 'helpers' }
SimdUTFBackendTestCase >> random [
	"A Random with a fixed seed, so that a failure can be replayed"

	^ Random seed: 20261116
]

{ #category : 'helpers' }
SimdUTFBackendTestCase >> wide: codePoints [
	"A WideString of the code points, whatever they are (WideString at:put: refuses no value)"

	| s |
	s := WideString new: codePoints size.
	codePoints withIndexDo: [ :each :index | s basicAt: index put: each ].
	^ s
]

{ #category : 'helpers' }
SimdUTFBackendTestCase >> zincUTF16: endianness [
	"A fresh ZnUTF16Encoder (it is stateful), #little or #big endian"

	^ endianness == #little
		ifTrue: [ ZnUTF16Encoder new beLittleEndian; yourself ]
		ifFalse: [ ZnUTF16Encoder new beBigEndian; yourself ]
]

{ #category : 'helpers' }
SimdUTFBackendTestCase >> should: aBlock raise: anErrorClass code: code position: position [
	"aBlock signals anErrorClass (exactly) with code and position"

	| error |
	error := [ aBlock value. nil ]
		on: SimdUTFEncodingError
		do: [ :e | e ].
	self assert: error notNil description: 'no SimdUTFEncodingError'.
	self assert: error class equals: anErrorClass.
	self assert: error code equals: code.
	self assert: error position equals: position
]
