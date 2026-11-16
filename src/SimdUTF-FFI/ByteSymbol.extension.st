Extension { #name : 'ByteSymbol' }

{ #category : '*SimdUTF-FFI' }
ByteSymbol >> simdUTFPassableCopy [
	"A ByteString of my units, which the library reads in place"

	^ (ByteString new: self size) replaceFrom: 1 to: self size with: self startingAt: 1; yourself
]
