Extension { #name : 'WideSymbol' }

{ #category : '*SimdUTF-FFI' }
WideSymbol >> simdUTFPassableCopy [
	"A WideString of my units, which the library reads in place"

	^ (WideString new: self size) replaceFrom: 1 to: self size with: self startingAt: 1; yourself
]
