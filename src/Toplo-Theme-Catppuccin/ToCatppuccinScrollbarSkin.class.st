"
I am the skin of the scrollbars in the Catppuccin themes: I color the track. `ToCatppuccinScrollbarThumbSkin` colors the thumb.

## Examples

```
ToCatppuccinScrollbarSkin instanceDefault
```

## Design Rationale

- The colors of a scrollbar are written by the style rules that `ToScrollbarElement class>>initializeToRawTheme:` adds to a theme when it is installed. These rules are applied after me, so I set the token they read in the element instead of writing its background.

## Usage

`ToScrollbarElement>>newCatppuccinSkin` creates me, at the request of `ToCatppuccinTheme>>newSkinFor:`. I remove my token from the element when I am uninstalled, so that the next theme gets its own colors.
"
Class {
	#name : #ToCatppuccinScrollbarSkin,
	#superclass : #ToRawSkin,
	#category : #'Toplo-Theme-Catppuccin'
}

{ #category : #instances }
ToCatppuccinScrollbarSkin class >> instanceDefault [

	<sampleInstance>
	^ self new
]

{ #category : #'event handling' }
ToCatppuccinScrollbarSkin >> installSkinEvent: anEvent [

	super installSkinEvent: anEvent.
	anEvent elementDo: [ :e | e addTokenNamed: #'scrollbar-background' withValue: (e valueOfTokenNamed: #'color-scrollbar-track') ]
]

{ #category : #'api - hooks' }
ToCatppuccinScrollbarSkin >> onUninstalledIn: anElement [

	super onUninstalledIn: anElement.
	anElement removeTokenNamed: #'scrollbar-background'
]
