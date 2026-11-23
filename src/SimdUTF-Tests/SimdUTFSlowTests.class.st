"
I test SimdUTF: Large round trips, per backend; skipped unless the environment has `SU_SLOW`.
"
Class {
	#name : 'SimdUTFSlowTests',
	#superclass : 'SimdUTFBackendTestCase',
	#category : 'SimdUTF-Tests-Tests',
	#package : 'SimdUTF-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
SimdUTFSlowTests >> setUp [
	super setUp.
	(OSEnvironment current at: 'SU_SLOW' ifAbsent: [ '' ]) isEmpty ifTrue: [ self skip: 'SU_SLOW is not set' ]
]

{ #category : 'tests' }
SimdUTFSlowTests >> testASCII [
	| string bytes |
	string := ByteString new: 64 * 1048576 withAll: $a.
	string at: string size put: $z.
	bytes := SimdUTF utf8Encode: string.
	self assert: bytes size equals: string size.
	self assert: (SimdUTF utf8Decode: bytes) equals: string
]

{ #category : 'tests' }
SimdUTFSlowTests >> testBase64 [
	| bytes encoded |
	bytes := ByteArray new: 48 * 1048576.
	1 to: bytes size by: 4099 do: [ :i | bytes at: i put: i \\ 256 ].
	encoded := SimdUTF base64Encode: bytes.
	self assert: encoded size equals: 64 * 1048576.
	self assert: (SimdUTF base64Decode: encoded) equals: bytes
]

{ #category : 'tests' }
SimdUTFSlowTests >> testLatin [
	| string bytes |
	string := ByteString new: 64 * 1048576 withAll: $a.
	1 to: string size by: 8 do: [ :i | string at: i put: (Character value: 233) ].
	bytes := SimdUTF utf8Encode: string.
	self assert: bytes size equals: string size + (string size // 8).
	self assert: (SimdUTF utf8Decode: bytes) equals: string
]

{ #category : 'tests' }
SimdUTFSlowTests >> testWide [
	| string bytes |
	string := WideString new: 16 * 1048576 withAll: $a.
	1 to: string size by: 4 do: [ :i | string at: i put: (Character value: 16r4E2D) ].
	1 to: string size by: 16 do: [ :i | string at: i put: (Character value: 16r1F600) ].
	bytes := SimdUTF utf8Encode: string.
	self assert: (SimdUTF utf8Decode: bytes) equals: string.
	self assert: (SimdUTF utf16LEDecode: (SimdUTF utf16LEEncode: string)) equals: string
]
