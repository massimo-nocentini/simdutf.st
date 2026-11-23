"
`SimdUTF-FFI-Tests` - the tests of the package `SimdUTF-FFI`: the suites of `SimdUTF-Tests` again on the `#ffi` backend, `SimdUTFLibrary` (one subclass each: `SimdUTFFFIZincEquivalenceTests`, `SimdUTFFFISemanticsTests`, `SimdUTFFFIErrorTests`, `SimdUTFFFIIntoTests`, `SimdUTFFFIBase64EncoderTests`, `SimdUTFFFISlowTests`), and `SimdUTFLibraryTests`, the tests of the library itself. Everything is skipped when the library is not found.

`SimdUTFTestWideString` is a subclass of `WideString` for the tests.
"
Class {
	#name : 'ManifestSimdUTFFFITests',
	#superclass : 'PackageManifest',
	#category : 'SimdUTF-FFI-Tests-Manifest',
	#package : 'SimdUTF-FFI-Tests',
	#tag : 'Manifest'
}
