"
I am an error of `SimdUTF`: Codes 5 and 6 from a String, `position` counting characters, and 1002 `NOT_LATIN1`, `position` counting the bytes of the source.
"
Class {
	#name : 'SimdUTFInvalidCharacter',
	#superclass : 'SimdUTFEncodingError',
	#category : 'SimdUTF-Errors',
	#package : 'SimdUTF',
	#tag : 'Errors'
}

{ #category : 'accessing' }
SimdUTFInvalidCharacter >> errorKind [
	^ 'invalid character'
]

{ #category : 'accessing' }
SimdUTFInvalidCharacter >> unitName [
	"What position counts"

	^ code = 1002 ifTrue: [ 'byte' ] ifFalse: [ 'character' ]
]
