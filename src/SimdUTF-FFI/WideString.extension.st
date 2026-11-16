Extension { #name : 'WideString' }

{ #category : '*SimdUTF-FFI' }
WideString >> simdUTFFFIEncoding [
	"Exactly a WideString, read in place: an instance of a subclass is what my superclass makes of it"

	self class == WideString ifFalse: [ ^ super simdUTFFFIEncoding ].
	^ 1
]

{ #category : '*SimdUTF-FFI' }
WideString >> simdUTFPassableCopy [
	"A WideString of my units, which the library reads in place"

	^ (WideString new: self size) replaceFrom: 1 to: self size with: self startingAt: 1; yourself
]
