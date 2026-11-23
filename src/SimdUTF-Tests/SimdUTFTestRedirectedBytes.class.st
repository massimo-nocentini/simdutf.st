"
I am a subclass of `ByteArray` for the tests whose `replaceFrom:to:with:startingAt:` does not write my own bytes, as `ExternalAddress` writes through the address it holds: a backend must write a destination as the plugin does, into its own bytes, whatever its class overrides.
"
Class {
	#name : 'SimdUTFTestRedirectedBytes',
	#superclass : 'ByteArray',
	#type : 'bytes',
	#category : 'SimdUTF-Tests-Support',
	#package : 'SimdUTF-Tests',
	#tag : 'Support'
}

{ #category : 'accessing' }
SimdUTFTestRedirectedBytes >> replaceFrom: start to: stop with: replacement startingAt: repStart [
	"Not into my bytes: elsewhere, as ExternalAddress"

	self error: 'SimdUTFTestRedirectedBytes: written through replaceFrom:to:with:startingAt:'
]

{ #category : 'accessing' }
SimdUTFTestRedirectedBytes >> unitsUpTo: n [
	"My first n bytes, in an Array"

	^ (1 to: n) collect: [ :k | self basicAt: k ]
]
