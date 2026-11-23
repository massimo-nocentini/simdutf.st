"
`SimdUTF` - transcoding between UTF-8, UTF-16LE, UTF-16BE, Latin-1 and UTF-32, validation, and base64, with [simdutf](https://github.com/simdutf/simdutf) in the SimdUTFPlugin of the VM (`plugins/SimdUTFPlugin` and `docs/SimdUTF.md` of https://github.com/massimo-nocentini/pharo-vm), for Pharo 12 to 15.

The API is explicit, on the class side of `SimdUTF`, and opt-in: nothing of Zinc is replaced, and no method is added to a `Zn*` class. `SimdUTFBase64Encoder` takes the configuration of `ZnBase64Encoder`.

Without the plugin, the package `SimdUTF-FFI` calls the library `libSimdUTFFFI`, and without both, `SimdUTFSmalltalk` answers the same results in pure Smalltalk.
"
Class {
	#name : 'ManifestSimdUTF',
	#superclass : 'PackageManifest',
	#category : 'SimdUTF-Manifest',
	#package : 'SimdUTF',
	#tag : 'Manifest'
}
