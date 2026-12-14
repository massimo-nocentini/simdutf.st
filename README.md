# simdutf.st

Transcoding between UTF-8, UTF-16LE, UTF-16BE, Latin-1 and UTF-32, validation, and base64 for Pharo 12 to 15, with [simdutf](https://github.com/simdutf/simdutf) 9.4.0.

The work is done, in order of preference, by the SimdUTFPlugin of the VM of [massimo-nocentini/pharo-vm](https://github.com/massimo-nocentini/pharo-vm) (`plugins/SimdUTFPlugin`, whose `docs/SimdUTF.md` is the contract), by the library `libSimdUTFFFI` of the same VM through the FFI (the package `SimdUTF-FFI`), or in pure Smalltalk (`SimdUTFSmalltalk`): the three answer the same results, errors and positions.
The API is explicit, on the class side of `SimdUTF`, and opt-in: nothing of Zinc is replaced, no method is added to a `Zn*` class, and every extension selector begins with `simd`.

This repository is the submodule `plugins/SimdUTFPlugin/simdutf.st` of that VM, whose commit is the version of the Smalltalk code that goes with the plugin.

## Requirements

- Pharo 12, 13, 14 or 15, 64-bit (the answers of the primitives need 64-bit SmallIntegers).
- For speed, a VM with the SimdUTFPlugin (built in on the web VMs of that fork), or `libSimdUTFFFI` and the package `SimdUTF-FFI`. Without either, everything works in pure Smalltalk.

## Loading

```smalltalk
Metacello new
	baseline: 'SimdUTF';
	repository: 'github://massimo-nocentini/simdutf.st:master/src';
	load: #( 'Core' )
```

Groups: `Core` (`SimdUTF`), `Tests` (`SimdUTF-Tests`), `FFI` (`SimdUTF-FFI`), `FFITests` (`SimdUTF-FFI-Tests`); `default` loads the VM plugin groups (`Core` and `Tests`).
From a checkout of the VM, `plugins/SimdUTFPlugin/tests/load-simdutf.st` loads the submodule, and `plugins/SimdUTFPlugin/tests/run-st-tests.sh` runs the tests.

## API

Ranges are 1-based and inclusive; a range or an index out of bounds signals `SubscriptOutOfBounds`.

```smalltalk
SimdUTF utf8Encode: 'aé€'.                    "#[97 195 169 226 130 172]"
SimdUTF utf8Decode: #[97 195 169].            "'aé', the narrowest String; every U+FEFF is kept"
SimdUTF utf8DecodeSkippingBOM: bytes.         "without one leading U+FEFF"
SimdUTF utf8DecodeWide: bytes.                "always a WideString"
SimdUTF utf8DecodeLatin1: bytes.              "always a ByteString, else SimdUTFInvalidCharacter"
SimdUTF utf8SizeOf: aString.                  "exact bytes, without encoding"
SimdUTF utf8CharacterCountOf: bytes.
SimdUTF utf16LEEncode: aString.               "and utf16BEEncode:, utf16LEDecode:, utf16BEDecode:"
SimdUTF isValidUTF8: bytes.                   "and validateUTF8:, isValidUTF16LE:, isValidUTF32:"
SimdUTF isAscii: bytesOrString.               "and firstNonAsciiIndexIn:"
SimdUTF base64Encode: bytes.                  "as ByteArray>>base64Encoded"
SimdUTF base64Decode: 'AQID'.                 "strict; ASCII white space is skipped anywhere"
SimdUTF base64URLEncode: bytes.               "and base64URLDecode:"
SimdUTF base64Encoder breakLines; encode: bytes.   "configured as ZnBase64Encoder"
```

Every conversion has a `from:to:` form, an `into:at:` form that writes into an existing ByteArray or String and answers the units written (`SimdUTFOutputTooSmall` says how many are needed, and nothing is written), and a general form (`encode:from:to:encoding:bom:`, `decode:from:to:encoding:result:skipBOM:`, `sizeOf:from:to:encoding:bom:`, `base64Encode:from:to:options:lineLength:lineEnd:`, `base64Decode:from:to:options:lastChunk:`).
Conveniences: `String>>simdUTF8Encoded`, `ByteArray>>simdUTF8Decoded` and their siblings.

Invalid input signals `SimdUTFInvalidUTF8`, `SimdUTFInvalidUTF16`, `SimdUTFInvalidCharacter` or `SimdUTFInvalidBase64`, with the error `code` of simdutf and the absolute `position` of the offending unit. They are `ZnCharacterEncodingError`s, so code that handles Zinc's errors handles them too, and they are not resumable. Arguments of the wrong kind, bad options and read-only destinations signal `SimdUTFArgumentError`.

Where SimdUTF deliberately differs from Zinc (U+FEFF kept, overlong and surrogate encodings refused, U+FFFF taking 3 bytes in UTF-8, explicit UTF-16 endianness, strict base64): `docs/SimdUTF.md` of the VM, "Semantics against Zinc".

`SimdUTF backend` says what large inputs go through (`#plugin`, `#ffi` or `#smalltalk`), `SimdUTF implementationName` which simdutf kernel runs.

## Licence

MIT, see `LICENSE`.
