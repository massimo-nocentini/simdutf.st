"
I am the abstract error of invalid input to `SimdUTF`:

- `code` is the error code of `docs/SimdUTF.md` (simdutf's `error_code`, or 1001 `ODD_UTF16_LENGTH`, 1002 `NOT_LATIN1`),
- `position` the absolute 1-based index of the offending unit in the source.

I am not resumable: a whole-buffer conversion has no result to resume with. `on: ZnCharacterEncodingError` catches me, as it catches Zinc's errors.
"
Class {
	#name : 'SimdUTFEncodingError',
	#superclass : 'ZnCharacterEncodingError',
	#instVars : [
		'code',
		'position'
	],
	#category : 'SimdUTF-Errors',
	#package : 'SimdUTF',
	#tag : 'Errors'
}

{ #category : 'accessing' }
SimdUTFEncodingError >> code [
	^ code
]

{ #category : 'accessing' }
SimdUTFEncodingError >> code: anInteger [
	code := anInteger
]

{ #category : 'accessing' }
SimdUTFEncodingError >> position [
	^ position
]

{ #category : 'accessing' }
SimdUTFEncodingError >> position: anInteger [
	position := anInteger
]

{ #category : 'accessing' }
SimdUTFEncodingError >> codeName [
	"The name of my code in docs/SimdUTF.md"

	code = 1 ifTrue: [ ^ 'HEADER_BITS' ].
	code = 2 ifTrue: [ ^ 'TOO_SHORT' ].
	code = 3 ifTrue: [ ^ 'TOO_LONG' ].
	code = 4 ifTrue: [ ^ 'OVERLONG' ].
	code = 5 ifTrue: [ ^ 'TOO_LARGE' ].
	code = 6 ifTrue: [ ^ 'SURROGATE' ].
	code = 7 ifTrue: [ ^ 'INVALID_BASE64_CHARACTER' ].
	code = 8 ifTrue: [ ^ 'BASE64_INPUT_REMAINDER' ].
	code = 9 ifTrue: [ ^ 'BASE64_EXTRA_BITS' ].
	code = 11 ifTrue: [ ^ 'OTHER' ].
	code = 1001 ifTrue: [ ^ 'ODD_UTF16_LENGTH' ].
	code = 1002 ifTrue: [ ^ 'NOT_LATIN1' ].
	^ code printString
]

{ #category : 'accessing' }
SimdUTFEncodingError >> unitName [
	"What position counts"

	^ 'byte'
]

{ #category : 'accessing' }
SimdUTFEncodingError >> errorKind [
	"What is invalid, a constant of each subclass"

	self subclassResponsibility
]

{ #category : 'accessing' }
SimdUTFEncodingError >> messageText [
	"Built from my fields, never from self description, which sends messageText"

	^ messageText ifNil: [ self errorKind , ' (' , self codeName , ') at ' , self unitName , ' ' , position printString ]
]

{ #category : 'testing' }
SimdUTFEncodingError >> isResumable [
	^ false
]
