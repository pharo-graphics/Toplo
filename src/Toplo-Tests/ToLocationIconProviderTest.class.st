"
I test how `ToLocationIconProvider` loads icons from a folder, and what it logs. The folder is in memory, with a valid file, `check.svg`; the tests add the broken ones.
"
Class {
	#name : #ToLocationIconProviderTest,
	#superclass : #TestCase,
	#instVars : [
		'folder',
		'provider'
	],
	#category : #'Toplo-Tests'
}

{ #category : #running }
ToLocationIconProviderTest >> setUp [

	super setUp.
	folder := FileSystem memory root / 'icons'.
	folder ensureCreateDirectory.
	self write: '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 10 10"><path d="M0 0L10 10"/></svg>' in: 'check.svg'.
	provider := ToLocationIconProvider newLocation: folder forExtension: 'svg'
]

{ #category : #tests }
ToLocationIconProviderTest >> testBrokenPngDoesNotStopTheLoading [

	folder / 'a-broken.png' binaryWriteStreamDo: [ :stream | stream nextPutAll: #[ 1 2 3 4 5 6 7 8 9 ] ].
	folder / 'valid.png' binaryWriteStreamDo: [ :stream | PNGReadWriter putForm: (Form extent: 2 @ 2 depth: 32) onStream: stream ].
	provider := ToLocationIconProvider newLocation: folder forExtension: 'png'.
	provider loadAllIcons.
	self assert: provider icons size equals: 1.
	self assert: (provider loadingLog includesSubstring: (folder / 'a-broken.png') fullName)
]

{ #category : #tests }
ToLocationIconProviderTest >> testEachProviderHasItsOwnLoadingLog [

	self write: 'not an svg' in: 'broken.svg'.
	provider loadAllIcons.
	self assert: (ToLocationIconProvider newLocation: folder forExtension: 'svg') loadingLog equals: ''
]

{ #category : #tests }
ToLocationIconProviderTest >> testIconNamedLoadsTheIconFromTheLocation [

	self assert: ((provider iconNamed: 'check' ifAbsent: [ nil ]) isKindOf: ToImage).
	self assert: (provider iconNamed: 'missing' ifAbsent: [ #absent ]) equals: #absent
]

{ #category : #tests }
ToLocationIconProviderTest >> testLoadingLogHasALineForEachIconNotLoaded [

	self write: 'not an svg' in: 'broken.svg'.
	self write: 'not an svg either' in: 'wrong.svg'.
	provider loadAllIcons.
	self assert: provider icons size equals: 1.
	self assert: provider loadingLog lines size equals: 2.
	self assert: (provider loadingLog includesSubstring: (folder / 'broken.svg') fullName).
	self assert: (provider loadingLog includesSubstring: (folder / 'wrong.svg') fullName)
]

{ #category : #tests }
ToLocationIconProviderTest >> testLoadingLogIsEmptyWhenEveryIconIsLoaded [

	self assert: provider loadingLog equals: ''.
	provider loadAllIcons.
	self assert: provider icons size equals: 1.
	self assert: provider loadingLog equals: ''
]

{ #category : #helpers }
ToLocationIconProviderTest >> write: aString in: aFileName [

	folder / aFileName writeStreamDo: [ :stream | stream nextPutAll: aString ]
]
