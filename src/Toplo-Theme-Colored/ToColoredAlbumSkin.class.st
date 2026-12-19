"
I am the skin of the text fields and text areas in the colored themes. I fill them with the token `color-bg-text-field`.

## Examples

```
ToColoredAlbumSkin instanceDefault
```

## Design Rationale

- The raw skin draws only a border: a field has the color of what is behind it.
- The fields have their own token, so that a theme can give them another color than the one of the containers.

## Usage

`ToAlbum>>newColoredSkin` creates me. `ToSelectableLabel` and `ToSelectFilterTextField` keep their raw skin. I give its background back to the field when I am uninstalled, because the skins of the other themes do not write it.
"
Class {
	#name : #ToColoredAlbumSkin,
	#superclass : #ToAlbumSkin,
	#instVars : [
		'previousBackground'
	],
	#category : #'Toplo-Theme-Colored'
}

{ #category : #instances }
ToColoredAlbumSkin class >> instanceDefault [

	<sampleInstance>
	^ self new
]

{ #category : #'event handling' }
ToColoredAlbumSkin >> installSkinEvent: anEvent [

	super installSkinEvent: anEvent.
	anEvent elementDo: [ :e |
		previousBackground := e background.
		e background: (e valueOfTokenNamed: #'color-bg-text-field') ]
]

{ #category : #'api - hooks' }
ToColoredAlbumSkin >> onUninstalledIn: anElement [

	super onUninstalledIn: anElement.
	previousBackground ifNotNil: [ :background | anElement background: background ]
]
