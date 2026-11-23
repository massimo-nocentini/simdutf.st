"
I am an error of `SimdUTF`: Codes 7 to 9 (and 11) from base64 input; `position` counts bytes, or the characters of a `WideString` source.
"
Class {
	#name : 'SimdUTFInvalidBase64',
	#superclass : 'SimdUTFEncodingError',
	#category : 'SimdUTF-Errors',
	#package : 'SimdUTF',
	#tag : 'Errors'
}

{ #category : 'accessing' }
SimdUTFInvalidBase64 >> errorKind [
	^ 'invalid base64'
]
