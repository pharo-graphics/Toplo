"
I am the skin of the plain buttons in the colored themes. I fill a button with the token `color-bg-button`, and draw the buttons stamped `#primary`, `#danger` and `#dashed` differently.

## Examples

```
ToColoredButtonSkin instanceDefault
```

## Design Rationale

- The buttons have their own token, because with `color-bg-container` they have the color of the lists and of the checkboxes.
- A `#primary` button is filled with `color-primary`, or with `color-error` when it is also stamped `#danger`.
- A `#danger` button has a border and a text in `color-error`. It is filled with this color under the mouse.
- A `#dashed` button has a dashed border and the fill of the widgets.
- A button stamped `#iconic`, `#borderless`, `#text` or `#link` has no fill of mine: it has no visible shape, or belongs to another widget.

## Usage

`ToButton>>newColoredSkin` creates me for the plain buttons only: the checkboxes, tabs, tags and other subclasses of `ToButton` keep their raw skin.
"
Class {
	#name : #ToColoredButtonSkin,
	#superclass : #ToButtonSkin,
	#category : #'Toplo-Theme-Colored'
}

{ #category : #instances }
ToColoredButtonSkin class >> instanceDefault [

	<sampleInstance>
	^ self new
]

{ #category : #private }
ToColoredButtonSkin >> draw: aButton fill: fillToken border: borderToken text: textToken [
	"The skin of the label may be installed after me, so it must find my text color in its token."

	| foreground |
	foreground := aButton valueOfTokenNamed: textToken.
	aButton background: (aButton valueOfTokenNamed: fillToken).
	aButton border: (BlBorder paint: (aButton valueOfTokenNamed: borderToken) width: (aButton valueOfTokenNamed: #'line-width')).
	aButton iconDo: [ :icon | icon adaptToColor: foreground ].
	aButton endElementDo: [ :end | (end respondsTo: #adaptToColor:) ifTrue: [ end adaptToColor: foreground ] ].
	aButton labelDo: [ :label |
		label addTokenNamed: #'color-text' withValue: foreground.
		label foreground: foreground ]
]

{ #category : #private }
ToColoredButtonSkin >> drawDanger: aButton active: aBoolean [

	aBoolean
		ifTrue: [ self draw: aButton fill: #'color-error' border: #'color-error' text: #'color-text-light-solid' ]
		ifFalse: [ self draw: aButton fill: #'color-bg-container' border: #'color-error' text: #'color-error' ]
]

{ #category : #private }
ToColoredButtonSkin >> drawDashed: aButton active: aBoolean [

	| color |
	color := aBoolean ifTrue: [ #'color-primary' ] ifFalse: [ #'color-text' ].
	self draw: aButton fill: #'color-bg-container' border: color text: color.
	aButton border: (aButton border copyWithStyle: BlStrokeStyle dashed)
]

{ #category : #private }
ToColoredButtonSkin >> drawKindOf: aButton active: aBoolean [
	"Draw what distinguishes a primary, danger or dashed button. It is active under the mouse. The raw skin changes its border and text at each event, so I set them each time."

	(aButton isEnabled and: [ self isFilled: aButton ]) ifFalse: [ ^ self ].
	(aButton hasStamp: #primary) ifTrue: [ ^ self drawPrimary: aButton active: aBoolean ].
	(aButton hasStamp: #danger) ifTrue: [ ^ self drawDanger: aButton active: aBoolean ].
	(aButton hasStamp: #dashed) ifTrue: [ self drawDashed: aButton active: aBoolean ]
]

{ #category : #private }
ToColoredButtonSkin >> drawPrimary: aButton active: aBoolean [

	| fill |
	fill := (aButton hasStamp: #danger)
		        ifTrue: [ aBoolean ifTrue: [ #'color-error-pressed' ] ifFalse: [ #'color-error' ] ]
		        ifFalse: [ aBoolean ifTrue: [ #'color-primary-pressed' ] ifFalse: [ #'color-primary' ] ].
	self draw: aButton fill: fill border: fill text: #'color-text-light-solid'
]

{ #category : #'event handling' }
ToColoredButtonSkin >> enabledSkinEvent: anEvent [
	"The raw skin fills the button here, and not when it is installed."

	super enabledSkinEvent: anEvent.
	anEvent elementDo: [ :e |
		(self isFilled: e) ifTrue: [ e background: (e valueOfTokenNamed: #'color-bg-button') ].
		self drawKindOf: e active: false ]
]

{ #category : #'event handling' }
ToColoredButtonSkin >> hoveredSkinEvent: anEvent [

	super hoveredSkinEvent: anEvent.
	anEvent elementDo: [ :e | self drawKindOf: e active: true ]
]

{ #category : #testing }
ToColoredButtonSkin >> isFilled: aButton [

	^ (aButton isMenuButton or: [ #( iconic borderless text link ) anySatisfy: [ :each | aButton hasStamp: each ] ]) not
]

{ #category : #'event handling' }
ToColoredButtonSkin >> leftSkinEvent: anEvent [

	super leftSkinEvent: anEvent.
	anEvent elementDo: [ :e | self drawKindOf: e active: false ]
]

{ #category : #'api - hooks' }
ToColoredButtonSkin >> onUninstalledIn: anElement [

	super onUninstalledIn: anElement.
	anElement labelDo: [ :label | label removeTokenNamed: #'color-text' ]
]

{ #category : #'event handling' }
ToColoredButtonSkin >> pressedSkinEvent: anEvent [

	super pressedSkinEvent: anEvent.
	anEvent elementDo: [ :e | self drawKindOf: e active: true ]
]

{ #category : #'event handling' }
ToColoredButtonSkin >> releasedSkinEvent: anEvent [

	super releasedSkinEvent: anEvent.
	anEvent elementDo: [ :e | self drawKindOf: e active: true ]
]
