Extension { #name : 'ByteString' }

{ #category : '*SimdUTF-FFI' }
ByteString >> simdUTFFFIEncoding [
	"Exactly a ByteString, read in place: an instance of a subclass is what my superclass makes of it"

	self class == ByteString ifFalse: [ ^ super simdUTFFFIEncoding ].
	^ 0
]

{ #category : '*SimdUTF-FFI' }
ByteString >> simdUTFPassableCopy [
	"A ByteString of my units, which the library reads in place"

	^ (ByteString new: self size) replaceFrom: 1 to: self size with: self startingAt: 1; yourself
]
