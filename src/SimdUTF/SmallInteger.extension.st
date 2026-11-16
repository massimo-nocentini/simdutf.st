Extension { #name : 'SmallInteger' }

{ #category : '*SimdUTF' }
SmallInteger >> simdUTFFailed [
	"Whether I am the answer of a failed backend call: a status word is negative"

	^ self < 0
]
