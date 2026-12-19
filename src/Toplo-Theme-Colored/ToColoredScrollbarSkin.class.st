"
I am the skin of the scrollbars in the colored themes: I color the track. `ToColoredScrollbarThumbSkin` colors the thumb.

## Examples

```
ToColoredScrollbarSkin instanceDefault
```

## Design Rationale

- The colors of a scrollbar are written by the style rules that `ToScrollbarElement class>>initializeToRawTheme:` adds to a theme when it is installed. These rules are applied after me, so I set the token they read in the element instead of writing its background.

## Usage

`ToScrollbarElement>>newColoredSkin` creates me, at the request of `ToColoredTheme>>newSkinFor:`. I remove my token from the element when I am uninstalled, so that the next theme gets its own colors.
"
Class {
	#name : #ToColoredScrollbarSkin,
	#superclass : #ToRawSkin,
	#category : #'Toplo-Theme-Colored'
}

{ #category : #instances }
ToColoredScrollbarSkin class >> instanceDefault [

	<sampleInstance>
	^ self new
]

{ #category : #'event handling' }
ToColoredScrollbarSkin >> installSkinEvent: anEvent [

	super installSkinEvent: anEvent.
	anEvent elementDo: [ :e | e addTokenNamed: #'scrollbar-background' withValue: (e valueOfTokenNamed: #'color-scrollbar-track') ]
]

{ #category : #'api - hooks' }
ToColoredScrollbarSkin >> onUninstalledIn: anElement [

	super onUninstalledIn: anElement.
	anElement removeTokenNamed: #'scrollbar-background'
]
