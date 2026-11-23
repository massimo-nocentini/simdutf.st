"
I am a subclass of `WideString` for the tests of `SimdUTF-FFI`: the library reads and writes me through a `WideString` of my units (I am not exactly a `WideString`), and `SimdUTF` takes me as the class of its wide results (`decode:...wideStringClass:`).
"
Class {
	#name : 'SimdUTFTestWideString',
	#superclass : 'WideString',
	#type : 'words',
	#category : 'SimdUTF-FFI-Tests-Support',
	#package : 'SimdUTF-FFI-Tests',
	#tag : 'Support'
}
