"
I am an error of `SimdUTF`: Codes 1 to 6 (and 11) from UTF-8 input; `position` counts bytes.
"
Class {
	#name : 'SimdUTFInvalidUTF8',
	#superclass : 'SimdUTFEncodingError',
	#category : 'SimdUTF-Errors',
	#package : 'SimdUTF',
	#tag : 'Errors'
}

{ #category : 'accessing' }
SimdUTFInvalidUTF8 >> errorKind [
	^ 'invalid UTF-8'
]
