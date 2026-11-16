# simdutf.st

Transcoding between UTF-8, UTF-16LE, UTF-16BE, Latin-1 and UTF-32, validation, and base64 for Pharo 12 to 15, with [simdutf](https://github.com/simdutf/simdutf) 9.4.0.

The work is done, in order of preference, by the SimdUTFPlugin of the VM of [massimo-nocentini/pharo-vm](https://github.com/massimo-nocentini/pharo-vm) (`plugins/SimdUTFPlugin`, whose `docs/SimdUTF.md` is the contract), by the library `libSimdUTFFFI` of the same VM through the FFI (the package `SimdUTF-FFI`), or in pure Smalltalk: the three answer the same results.
The API is explicit, on the class side of `SimdUTF`, and nothing of Zinc is replaced.

This repository is the submodule `plugins/SimdUTFPlugin/simdutf.st` of that VM, whose commit is the version of the Smalltalk code that goes with the plugin.

## Loading

```smalltalk
Metacello new
	baseline: 'SimdUTF';
	repository: 'github://massimo-nocentini/simdutf.st:master/src';
	load: #( 'Core' )
```

Groups: `Core` (`SimdUTF`), `Tests` (`SimdUTF-Tests`), `FFI` (`SimdUTF-FFI`), `FFITests` (`SimdUTF-FFI-Tests`); `default` loads all of them.

## Licence

MIT, see `LICENSE`.
