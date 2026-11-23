"
`SimdUTF-Tests` - the SUnit tests of the package `SimdUTF`.

The suites of `SimdUTFBackendTestCase` run on every backend (`#plugin`, `#smalltalk`; `SimdUTF-FFI-Tests` adds `#ffi`):

- `SimdUTFZincEquivalenceTests`,
- `SimdUTFSemanticsTests`,
- `SimdUTFErrorTests`,
- `SimdUTFIntoTests`,
- `SimdUTFBase64EncoderTests`,
- `SimdUTFSlowTests`.

`SimdUTFSelectionTests` and `SimdUTFFacadeTests` test the choice of the backend and the facade; `SimdUTFPrimitiveTests`, `SimdUTFDifferentialTests` and `SimdUTFMemoryTests` need the plugin. This package never names `SimdUTFLibrary`.
"
Class {
	#name : 'ManifestSimdUTFTests',
	#superclass : 'PackageManifest',
	#category : 'SimdUTF-Tests-Manifest',
	#package : 'SimdUTF-Tests',
	#tag : 'Manifest'
}
