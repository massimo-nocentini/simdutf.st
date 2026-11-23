"
I am an error of `SimdUTF`: Code 6 and 1001 (and 11) from UTF-16 input; `position` counts bytes.
"
Class {
	#name : 'SimdUTFInvalidUTF16',
	#superclass : 'SimdUTFEncodingError',
	#category : 'SimdUTF-Errors',
	#package : 'SimdUTF',
	#tag : 'Errors'
}

{ #category : 'accessing' }
SimdUTFInvalidUTF16 >> errorKind [
	^ 'invalid UTF-16'
]
