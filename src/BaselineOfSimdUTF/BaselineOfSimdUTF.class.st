"
The baseline of [SimdUTF](https://github.com/massimo-nocentini/simdutf.st): transcoding between UTF-8, UTF-16LE/BE, Latin-1 and UTF-32, validation and base64 for Pharo 12 to 15, on the SimdUTFPlugin of the VM, on the library `libSimdUTFFFI` through the FFI, or in pure Smalltalk.

Groups:

- `Core` (the package `SimdUTF`, which needs no other project),
- `Tests` (`SimdUTF-Tests`),
- `FFI` (`SimdUTF-FFI`: the library `libSimdUTFFFI` through the FFI, on a VM without the plugin),
- `FFITests` (`SimdUTF-FFI-Tests`);
- `default` loads the VM plugin groups (`Core` and `Tests`). `FFI` and `FFITests` remain opt-in groups.
"
Class {
	#name : 'BaselineOfSimdUTF',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfSimdUTF',
	#package : 'BaselineOfSimdUTF'
}

{ #category : 'baselines' }
BaselineOfSimdUTF >> baseline: spec [
	<baseline>
	spec for: #common do: [
		spec
			package: 'SimdUTF';
			package: 'SimdUTF-Tests' with: [ spec requires: #( 'SimdUTF' ) ];
			package: 'SimdUTF-FFI' with: [ spec requires: #( 'SimdUTF' ) ];
			package: 'SimdUTF-FFI-Tests' with: [ spec requires: #( 'SimdUTF-FFI' 'SimdUTF-Tests' ) ].
		spec
			group: 'Core' with: #( 'SimdUTF' );
			group: 'Tests' with: #( 'SimdUTF-Tests' );
			group: 'FFI' with: #( 'SimdUTF-FFI' );
			group: 'FFITests' with: #( 'SimdUTF-FFI-Tests' );
			group: 'default' with: #( 'Core' 'Tests' ) ]
]
