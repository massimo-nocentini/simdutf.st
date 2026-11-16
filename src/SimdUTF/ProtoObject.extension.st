Extension { #name : 'ProtoObject' }

{ #category : '*SimdUTF' }
ProtoObject >> simdUTFUnits [
	"What SimdUTF reads me as: nil, I am not a source"

	^ nil
]

{ #category : '*SimdUTF' }
ProtoObject >> simdUTFFailed [
	"Whether I am the answer of a failed backend call: no"

	^ false
]
