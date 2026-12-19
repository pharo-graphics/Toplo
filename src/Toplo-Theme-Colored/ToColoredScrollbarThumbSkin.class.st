"
I am the skin of the thumb of the scrollbars in the colored themes. The thumb takes the accent color under the mouse.

## Examples

```
ToColoredScrollbarThumbSkin instanceDefault
```

## Usage

`ToScrollbarThumbElement>>newColoredSkin` creates me, at the request of `ToColoredTheme>>newSkinFor:`. I set the color of the thumb through a token, for the reason given by `ToColoredScrollbarSkin`.
"
Class {
	#name : #ToColoredScrollbarThumbSkin,
	#superclass : #ToRawSkin,
	#category : #'Toplo-Theme-Colored'
}

{ #category : #instances }
ToColoredScrollbarThumbSkin class >> instanceDefault [

	<sampleInstance>
	^ self new
]

{ #category : #'event handling' }
ToColoredScrollbarThumbSkin >> hoveredSkinEvent: anEvent [

	super hoveredSkinEvent: anEvent.
	anEvent elementDo: [ :e | e background: (e valueOfTokenNamed: #'color-scrollbar-thumb-hover') ]
]

{ #category : #'event handling' }
ToColoredScrollbarThumbSkin >> installSkinEvent: anEvent [

	super installSkinEvent: anEvent.
	anEvent elementDo: [ :e |
		e addTokenNamed: #'scrollbar-thumb-background' withValue: (e valueOfTokenNamed: #'color-scrollbar-thumb') ]
]

{ #category : #'event handling' }
ToColoredScrollbarThumbSkin >> leftSkinEvent: anEvent [

	super leftSkinEvent: anEvent.
	anEvent elementDo: [ :e | e background: (e valueOfTokenNamed: #'color-scrollbar-thumb') ]
]

{ #category : #'api - hooks' }
ToColoredScrollbarThumbSkin >> onUninstalledIn: anElement [

	super onUninstalledIn: anElement.
	anElement removeTokenNamed: #'scrollbar-thumb-background'
]
