"
I test SimdUTF: Large outputs and `OVER_BUDGET` through the plugin; skipped without the plugin.
"
Class {
	#name : 'SimdUTFMemoryTests',
	#superclass : 'TestCase',
	#category : 'SimdUTF-Tests-Tests',
	#package : 'SimdUTF-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
SimdUTFMemoryTests >> setUp [
	super setUp.
	SimdUTF pluginAvailable ifFalse: [ self skip: 'no SimdUTFPlugin' ]
]

{ #category : 'running' }
SimdUTFMemoryTests >> tearDown [
	SimdUTF testHook: #backend value: nil.
	super tearDown
]

{ #category : 'tests' }
SimdUTFMemoryTests >> testNoFullCollectionAfterRoomFor [
	"With room made first, the plugin allocates a 32 MiB result in old space without a full collection"

	| bytes collections string |
	bytes := ByteArray new: 32 * 1048576 withAll: 97.
	SimdUTF roomFor: bytes size.
	collections := Smalltalk vm parameterAt: 7.
	string := SimdUTF utf8Decode: bytes.
	self assert: (Smalltalk vm parameterAt: 7) equals: collections.
	self assert: string size equals: bytes size.
	self assert: (string at: bytes size) equals: $a
]

{ #category : 'tests' }
SimdUTFMemoryTests >> testOverBudget [
	"An output larger than the free old space: one OVER_BUDGET, the memory grown, a second call that succeeds"

	| counter source free result |
	Smalltalk garbageCollect.
	free := Smalltalk vm parameterAt: 54.
	source := ByteString new: free // 2 + 1048576 withAll: (Character value: 233).
	free := Smalltalk vm parameterAt: 54.
	source size * 2 > free ifFalse: [ ^ self skip: 'the free old space grew beyond the output' ].
	counter := SimdUTFCountingBackend on: SimdUTFPrimitives.
	SimdUTF testHook: #backend value: counter.
	result := SimdUTF utf8Encode: source.
	self assert: counter overBudgets equals: 1.
	self assert: counter calls equals: 2.
	self assert: result size equals: source size * 2.
	self assert: (result first: 2) equals: #[195 169].
	self assert: (result last: 2) equals: #[195 169]
]
