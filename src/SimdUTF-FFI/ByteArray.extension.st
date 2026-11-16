Extension { #name : 'ByteArray' }

{ #category : '*SimdUTF-FFI' }
ByteArray >> simdUTFFFIEncoding [
	"Exactly a ByteArray, read in place: an instance of a subclass is what my superclass makes of it"

	self class == ByteArray ifFalse: [ ^ super simdUTFFFIEncoding ].
	^ 0
]

{ #category : '*SimdUTF-FFI' }
ByteArray >> simdUTFPassableCopy [
	"A ByteArray of my units, which the library reads in place"

	^ (ByteArray new: self size) replaceFrom: 1 to: self size with: self startingAt: 1; yourself
]
