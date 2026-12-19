"
I am the skin of a sector of a circular menu in the colored themes. I fill the sector with a color that differs from the page, and with another one under the mouse.

## Examples

```
ToColoredCircularMenuNodeContainerSkin instanceDefault
```

## Design Rationale

- The raw skin fills the sectors with `color-bg-container`. The circular menus have their own token, because a menu is opened over other widgets and a theme may need to make it stand out.
- The border of the sectors draws the outline of the menu and separates them.

## Usage

`ToCircularMenuNodeContainer>>newColoredSkin` creates me, at the request of `ToColoredTheme>>newSkinFor:`. My colors are the tokens of `ToColoredTheme class>>circularMenuTokens`.
"
Class {
	#name : #ToColoredCircularMenuNodeContainerSkin,
	#superclass : #ToCircularMenuNodeContainerSkin,
	#category : #'Toplo-Theme-Colored'
}

{ #category : #instances }
ToColoredCircularMenuNodeContainerSkin class >> instanceDefault [

	<sampleInstance>
	^ self new
]

{ #category : #'event handling' }
ToColoredCircularMenuNodeContainerSkin >> hoveredSkinEvent: anEvent [
	"A separator cannot be chosen, so it keeps its fill."

	super hoveredSkinEvent: anEvent.
	anEvent elementDo: [ :e |
		(e item isKindOf: ToSeparatorMenuItem) ifFalse: [ e background: (e valueOfTokenNamed: #'color-bg-circular-menu-hover') ] ]
]

{ #category : #'event handling' }
ToColoredCircularMenuNodeContainerSkin >> installSkinEvent: anEvent [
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
ToColoredCircularMenuNodeContainerSkin >> leftSkinEvent: anEvent [

	super leftSkinEvent: anEvent.
	anEvent elementDo: [ :e | e background: (e valueOfTokenNamed: #'color-bg-circular-menu') ]
]

{ #category : #'api - hooks' }
ToColoredCircularMenuNodeContainerSkin >> onUninstalledIn: anElement [

	super onUninstalledIn: anElement.
	anElement removeTokenNamed: #'color-primary'.
	anElement removeTokenNamed: #'color-primary-pressed'
]
