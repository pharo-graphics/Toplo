"
I am the skin of a sector of a circular menu in the Catppuccin themes. I fill the sector with a color that differs from the page, and with another one under the mouse.

## Examples

```
ToCatppuccinCircularMenuNodeContainerSkin instanceDefault
```

## Design Rationale

- The raw skin fills the sectors with `color-bg-container`, which is the color of the page in these themes: only the outline of the menu was visible.
- The sectors are separated by a border in the color of the page rather than by a line, so that the fill alone draws the menu.

## Usage

`ToCircularMenuNodeContainer>>newCatppuccinSkin` creates me, at the request of `ToCatppuccinTheme>>newSkinFor:`. My colors are the tokens of `ToCatppuccinTheme class>>circularMenuTokens`.
"
Class {
	#name : #ToCatppuccinCircularMenuNodeContainerSkin,
	#superclass : #ToCircularMenuNodeContainerSkin,
	#category : #'Toplo-Theme-Catppuccin'
}

{ #category : #instances }
ToCatppuccinCircularMenuNodeContainerSkin class >> instanceDefault [

	<sampleInstance>
	^ self new
]

{ #category : #'event handling' }
ToCatppuccinCircularMenuNodeContainerSkin >> hoveredSkinEvent: anEvent [
	"A separator cannot be chosen, so it keeps its fill."

	super hoveredSkinEvent: anEvent.
	anEvent elementDo: [ :e |
		(e item isKindOf: ToSeparatorMenuItem) ifFalse: [ e background: (e valueOfTokenNamed: #'color-bg-circular-menu-hover') ] ]
]

{ #category : #'event handling' }
ToCatppuccinCircularMenuNodeContainerSkin >> installSkinEvent: anEvent [
	"The menu items take color-primary under the mouse, which cannot be read on my hover fill."

	super installSkinEvent: anEvent.
	anEvent elementDo: [ :e |
		| hoveredText |
		hoveredText := e valueOfTokenNamed: #'color-text-circular-menu-hover'.
		e addTokenNamed: #'color-primary' withValue: hoveredText.
		e addTokenNamed: #'color-primary-pressed' withValue: hoveredText.
		e background: (e valueOfTokenNamed: #'color-bg-circular-menu').
		e border: (BlBorder paint: (e valueOfTokenNamed: #'color-border-circular-menu') width: 2) ]
]

{ #category : #'event handling' }
ToCatppuccinCircularMenuNodeContainerSkin >> leftSkinEvent: anEvent [

	super leftSkinEvent: anEvent.
	anEvent elementDo: [ :e | e background: (e valueOfTokenNamed: #'color-bg-circular-menu') ]
]

{ #category : #'api - hooks' }
ToCatppuccinCircularMenuNodeContainerSkin >> onUninstalledIn: anElement [

	super onUninstalledIn: anElement.
	anElement removeTokenNamed: #'color-primary'.
	anElement removeTokenNamed: #'color-primary-pressed'
]
