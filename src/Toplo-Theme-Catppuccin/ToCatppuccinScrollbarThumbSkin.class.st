"
I am the skin of the thumb of the scrollbars in the Catppuccin themes. The thumb takes the accent color under the mouse.

## Examples

```
ToCatppuccinScrollbarThumbSkin instanceDefault
```

## Usage

`ToScrollbarThumbElement>>newCatppuccinSkin` creates me, at the request of `ToCatppuccinTheme>>newSkinFor:`. I set the color of the thumb through a token, for the reason given by `ToCatppuccinScrollbarSkin`.
"
Class {
	#name : #ToCatppuccinScrollbarThumbSkin,
	#superclass : #ToRawSkin,
	#category : #'Toplo-Theme-Catppuccin'
}

{ #category : #instances }
ToCatppuccinScrollbarThumbSkin class >> instanceDefault [

	<sampleInstance>
	^ self new
]

{ #category : #'event handling' }
ToCatppuccinScrollbarThumbSkin >> hoveredSkinEvent: anEvent [

	super hoveredSkinEvent: anEvent.
	anEvent elementDo: [ :e | e background: (e valueOfTokenNamed: #'color-scrollbar-thumb-hover') ]
]

{ #category : #'event handling' }
ToCatppuccinScrollbarThumbSkin >> installSkinEvent: anEvent [

	super installSkinEvent: anEvent.
	anEvent elementDo: [ :e |
		e addTokenNamed: #'scrollbar-thumb-background' withValue: (e valueOfTokenNamed: #'color-scrollbar-thumb') ]
]

{ #category : #'event handling' }
ToCatppuccinScrollbarThumbSkin >> leftSkinEvent: anEvent [

	super leftSkinEvent: anEvent.
	anEvent elementDo: [ :e | e background: (e valueOfTokenNamed: #'color-scrollbar-thumb') ]
]

{ #category : #'api - hooks' }
ToCatppuccinScrollbarThumbSkin >> onUninstalledIn: anElement [

	super onUninstalledIn: anElement.
	anElement removeTokenNamed: #'scrollbar-thumb-background'
]
