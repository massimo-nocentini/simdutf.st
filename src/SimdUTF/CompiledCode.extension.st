Extension { #name : 'CompiledCode' }

{ #category : '*SimdUTF' }
CompiledCode >> simdUTFUnits [
	"nil: a byte object whose bytes start with literals and a header; the plugin refuses me, and the FFI would write over my header"

	^ nil
]
