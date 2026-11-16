Extension { #name : 'ProtoObject' }

{ #category : '*SimdUTF-FFI' }
ProtoObject >> simdUTFFFIEncoding [
	"What the library reads in place: nil, not me"

	^ nil
]

{ #category : '*SimdUTF-FFI' }
ProtoObject >> simdUTFPassableCopy [
	"A ByteArray, ByteString or WideString of my units that the library reads in place: nil, none"

	^ nil
]
