"
`SimdUTF-FFI` - SimdUTF without the SimdUTFPlugin, through the FFI of the image.

On a VM without the plugin, `SimdUTF` goes through `SimdUTFLibrary` for inputs of at least `SimdUTFLibrary minimumUnits` units: `libSimdUTFFFI`, the engine of the plugin built as a library of its own (`FEATURE_SIMDUTF_FFI` of https://github.com/massimo-nocentini/pharo-vm), which answers what the primitives answer. With the plugin, this package is not used.

Put the library next to the VM or the image, or give its path:

```smalltalk
SimdUTFLibrary libraryPath: '/path/to/libSimdUTFFFI.so'
```
"
Class {
	#name : 'ManifestSimdUTFFFI',
	#superclass : 'PackageManifest',
	#category : 'SimdUTF-FFI-Manifest',
	#package : 'SimdUTF-FFI',
	#tag : 'Manifest'
}
