Extension { #name : 'CompiledCode' }

{ #category : '*SimdUTF-FFI' }
CompiledCode >> simdUTFPassableCopy [
	"nil, not a copy of my bytes as ByteArray's: SimdUTF reads no CompiledCode (simdUTFUnits)"

	^ nil
]
