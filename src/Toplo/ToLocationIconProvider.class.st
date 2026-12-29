"
I provide icons from the files of one or more folders, my locations. The files are SVG by default, and can be PNG. The name of an icon is the name of its file, without the extension.

## Examples

```
ToLocationIconProvider instanceDefault
```

## Design Rationale

- An icon is loaded the first time it is asked for, and kept. `loadAllIcons` loads all of them at once.
- A file that cannot be loaded does not stop `loadAllIcons`: I note it in my own log, and go on. I do not write to a global log such as the Transcript, so that a client can read the problems of one provider with `loadingLog`.

## Usage

1. A client creates me with `newLocation:forExtension:`, and can add other folders with `addLocation:`.
2. It asks for an icon with `iconNamed:ifAbsent:`. I look for the file in my locations, in the order in which they were added.
3. After `loadAllIcons`, it can read `loadingLog`. It is empty when every icon was loaded.

## Implementation Notes

- `loadingLog` is a stream, and the message `loadingLog` answers its contents. `iconNamed:ifAbsent:` does not write in it.
- `loaderMap` gives for each extension the block that reads a file. The SVG one answers nil when the file is not valid.
"
Class {
	#name : #ToLocationIconProvider,
	#superclass : #ToIconProvider,
	#instVars : [
		'icons',
		'locations',
		'fileNameExtension',
		'loaderMap',
		'loadingLog'
	],
	#category : #'Toplo-Core-Theme'
}

{ #category : #instances }
ToLocationIconProvider class >> instanceDefault [
	"A provider without location: add one with addLocation:."

	<sampleInstance>
	^ self new
]

{ #category : #'instance creation' }
ToLocationIconProvider class >> newLocation: aLocation forExtension: aFilenameExtension [

	^ self new
		  fileNameExtension: aFilenameExtension;
		  addLocation: aLocation;
		  yourself
]

{ #category : #accessing }
ToLocationIconProvider >> addLocation: aReference [

	locations := locations copyWith: aReference
]

{ #category : #accessing }
ToLocationIconProvider >> defaultFilenameExtension [

	^ 'svg'
]

{ #category : #accessing }
ToLocationIconProvider >> fileNameExtension: aString [

	fileNameExtension := aString
]

{ #category : #accessing }
ToLocationIconProvider >> filenameExtension [

	^ fileNameExtension ifNil: [ fileNameExtension := self defaultFilenameExtension ]
]

{ #category : #accessing }
ToLocationIconProvider >> iconNamed: aName ifAbsent: aBlock [
	| icon |
	
	aName ifNil: [ ^ aBlock value ].
	icon := icons at: aName ifAbsent: [ nil ].
	icon ifNil: [ 
		icon := self loadIconNamed: aName.
		icon ifNil: [ ^ aBlock value ].
		icons at: aName put: icon ].
	^ ToImage inner: icon
]

{ #category : #accessing }
ToLocationIconProvider >> icons [

	^ icons
]

{ #category : #initialization }
ToLocationIconProvider >> initialize [

	super initialize.
	locations := #(  ).
	self initializeLoaderMap.
	icons := Dictionary new.
	loadingLog := String new writeStream
]

{ #category : #initialization }
ToLocationIconProvider >> initializeLoaderMap [

	loaderMap := IdentityDictionary new.
	loaderMap at: 'png' asSymbol put: [ :aFileReference |
		aFileReference binaryReadStreamDo: [ :stream |
			Form fromBinaryStream: stream ] ].
	loaderMap at: 'svg' asSymbol put: [ :aFileReference |
		| contents |
		([
		 BlSvgConverter convertFromString:
			 (contents := aFileReference readStream contents) ]
			 on: Error
			 do: [  ]) ifNotNil: [ contents ] ]
]

{ #category : #inspecting }
ToLocationIconProvider >> inspectionIcons: aBuilder [
	<inspectorPresentationOrder: 0 title: 'Icons'> 

	^ SpListPresenter new
		items: (icons associations sorted: [ :a :b | a key < b key ]);
		displayIcon: [ :each | each value ];
		display: [ :each | each key ];
		yourself
]

{ #category : #utilities }
ToLocationIconProvider >> loadAllIcons [
	"Load the icons of all my locations. Those that cannot be loaded are in the loadingLog."

	self locations do: [ :eachLocation |
		(eachLocation filesMatching: '*.' , self filenameExtension) do: [ :each |
			[
				(self loadIcon: each)
					ifNil: [ self logNotLoaded: each because: 'invalid file' ]
					ifNotNil: [ :loaded | icons at: each basename put: loaded ] ]
				on: Error
				do: [ :error | self logNotLoaded: each because: error description ] ] ]
]

{ #category : #utilities }
ToLocationIconProvider >> loadIcon: fileReference [

	fileReference exists ifFalse: [
		self error:
			('Icon {1} does not exit' format: { fileReference fullName }) ].
	^ ((loaderMap at: fileNameExtension asSymbol) value: fileReference)
		  ifNotNil: [ :loaded | loaded ]
]

{ #category : #utilities }
ToLocationIconProvider >> loadIconNamed: aSymbol [

	self locations do: [ :each | | ref |
		ref := (each / aSymbol) withExtension: self filenameExtension.
		ref exists ifTrue: [ 
			^ self loadIcon: ref ] ].
	^ nil
]

{ #category : #accessing }
ToLocationIconProvider >> loadingLog [
	"Answer a line for each icon that loadAllIcons could not load."

	^ loadingLog contents
]

{ #category : #accessing }
ToLocationIconProvider >> locations [

	^ locations
]

{ #category : #private }
ToLocationIconProvider >> logNotLoaded: aFileReference because: aString [

	loadingLog
		nextPutAll: 'Icon not loaded: ';
		nextPutAll: aFileReference fullName;
		nextPutAll: ' (';
		nextPutAll: aString;
		nextPut: $);
		cr
]
