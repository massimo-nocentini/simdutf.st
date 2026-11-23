"
I am signalled by the `into:` methods of `SimdUTF` when the destination has less room than the result needs from the index on: `needed` is the units it must have free (bytes of a byte destination, characters of a `WideString`). Nothing was written.
"
Class {
	#name : 'SimdUTFOutputTooSmall',
	#superclass : 'Error',
	#instVars : [
		'needed'
	],
	#category : 'SimdUTF-Errors',
	#package : 'SimdUTF',
	#tag : 'Errors'
}

{ #category : 'accessing' }
SimdUTFOutputTooSmall >> needed [
	^ needed
]

{ #category : 'accessing' }
SimdUTFOutputTooSmall >> needed: anInteger [
	needed := anInteger
]
