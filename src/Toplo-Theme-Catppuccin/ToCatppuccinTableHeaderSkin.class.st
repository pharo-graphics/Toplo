"
I am the skin of the header of a table in the Catppuccin and pastel themes. I fill the header with the token `color-bg-header`.

## Examples

```
ToCatppuccinTableHeaderSkin instanceDefault
```

## Usage

`ToTableHeaderElement>>newCatppuccinSkin` creates me. I give its background back to the header when I am uninstalled, because the skins of the other themes do not write it.
"
Class {
	#name : #ToCatppuccinTableHeaderSkin,
	#superclass : #ToRawSkin,
	#instVars : [
		'previousBackground'
	],
	#category : #'Toplo-Theme-Catppuccin'
}

{ #category : #instances }
ToCatppuccinTableHeaderSkin class >> instanceDefault [

	<sampleInstance>
	^ self new
]

{ #category : #'event handling' }
ToCatppuccinTableHeaderSkin >> installSkinEvent: anEvent [

	super installSkinEvent: anEvent.
	anEvent elementDo: [ :e |
		previousBackground := e background.
		e background: (e valueOfTokenNamed: #'color-bg-header') ]
]

{ #category : #'api - hooks' }
ToCatppuccinTableHeaderSkin >> onUninstalledIn: anElement [

	super onUninstalledIn: anElement.
	previousBackground ifNotNil: [ :background | anElement background: background ]
]
