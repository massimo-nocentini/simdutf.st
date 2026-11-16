"
I test SimdUTF: The choice of the backend: the test hooks, the session, the lazy probe of the library.
"
Class {
	#name : 'SimdUTFSelectionTests',
	#superclass : 'TestCase',
	#category : 'SimdUTF-Tests-Tests',
	#package : 'SimdUTF-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
SimdUTFSelectionTests >> tearDown [
	SimdUTF
		testHook: #backend value: nil;
		testHook: #pluginMissing value: nil;
		testHook: #fallbackMissing value: nil.
	super tearDown
]

{ #category : 'tests' }
SimdUTFSelectionTests >> testHookBackend [
	SimdUTF testHook: #backend value: SimdUTFSmalltalk.
	self assert: SimdUTF backend equals: #smalltalk.
	self assert: (SimdUTF utf8Encode: 'é') equals: #[195 169].
	SimdUTF testHook: #backend value: nil.
	self assert: (#( #plugin #ffi #smalltalk ) includes: SimdUTF backend).
	SimdUTF pluginAvailable ifTrue: [ self assert: SimdUTF backend equals: #plugin ]
]

{ #category : 'tests' }
SimdUTFSelectionTests >> testLibraryNotProbedWithThePlugin [
	SimdUTF pluginAvailable ifFalse: [ ^ self skip: 'no SimdUTFPlugin' ].
	SimdUTF resetBackend.
	SimdUTF utf8Encode: (String new: 100000 withAll: $a).
	self assert: SimdUTF backend equals: #plugin.
	self deny: (SimdUTF classVarNamed: #LibraryProbed).
	self assert: SimdUTF implementationName equals: (SimdUTF pluginInfo at: 4).
	self assert: SimdUTF simdutfVersion equals: '9.4.0'
]

{ #category : 'tests' }
SimdUTFSelectionTests >> testLibraryProbedLazily [
	SimdUTF testHook: #pluginMissing value: true.
	SimdUTF resetBackend.
	self deny: (SimdUTF classVarNamed: #LibraryProbed).
	SimdUTF utf8Encode: 'a'.
	self deny: (SimdUTF classVarNamed: #LibraryProbed)
]

{ #category : 'tests' }
SimdUTFSelectionTests >> testNeitherPluginNorLibrary [
	SimdUTF
		testHook: #pluginMissing value: true;
		testHook: #fallbackMissing value: true.
	self assert: SimdUTF backend equals: #smalltalk.
	self deny: SimdUTF pluginAvailable.
	self assert: SimdUTF pluginInfo isNil.
	self assert: SimdUTF implementationName equals: 'smalltalk'.
	self assert: SimdUTF simdutfVersion isNil.
	self assert: SimdUTF forcedImplementation isNil.
	self assert: (SimdUTF utf8Decode: (SimdUTF utf8Encode: 'aé€')) equals: 'aé€'
]

{ #category : 'tests' }
SimdUTFSelectionTests >> testPluginInfo [
	SimdUTF pluginAvailable ifFalse: [ ^ self skip: 'no SimdUTFPlugin' ].
	self assert: SimdUTF pluginInfo first equals: SimdUTF protocol.
	self assert: SimdUTF backend equals: #plugin.
	SimdUTF testHook: #pluginMissing value: true.
	self deny: SimdUTF pluginAvailable
]

{ #category : 'tests' }
SimdUTFSelectionTests >> testSessionReset [
	SimdUTF backend.
	self assert: (SimdUTF classVarNamed: #SessionToken) identicalTo: Smalltalk session.
	SimdUTF classVarNamed: #SessionToken put: Object new.
	SimdUTF classVarNamed: #Primary put: #stale.
	SimdUTF backend.
	self assert: (SimdUTF classVarNamed: #SessionToken) identicalTo: Smalltalk session.
	self deny: (SimdUTF classVarNamed: #Primary) equals: #stale.
	SimdUTF testHook: #fallbackMissing value: true.
	self assert: (SimdUTF classVarNamed: #SessionToken) isNil
]
