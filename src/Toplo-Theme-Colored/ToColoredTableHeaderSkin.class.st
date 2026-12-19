"
I am the skin of the header of a table in the colored themes. I fill the header with the token `color-bg-header`.

## Examples

```
ToColoredTableHeaderSkin instanceDefault
```

## Usage

`ToTableHeaderElement>>newColoredSkin` creates me. I give its background back to the header when I am uninstalled, because the skins of the other themes do not write it.
"
Class {
	#name : #ToColoredTableHeaderSkin,
	#superclass : #ToRawSkin,
	#instVars : [
		'previousBackground'
	],
	#category : #'Toplo-Theme-Colored'
}

{ #category : #instances }
ToColoredTableHeaderSkin class >> instanceDefault [

	<sampleInstance>
	^ self new
]

{ #category : #'event handling' }
ToColoredTableHeaderSkin >> installSkinEvent: anEvent [

	super installSkinEvent: anEvent.
	anEvent elementDo: [ :e |
		previousBackground := e background.
		e background: (e valueOfTokenNamed: #'color-bg-header') ]
]

{ #category : #'api - hooks' }
ToColoredTableHeaderSkin >> onUninstalledIn: anElement [

	super onUninstalledIn: anElement.
	previousBackground ifNotNil: [ :background | anElement background: background ]
]
