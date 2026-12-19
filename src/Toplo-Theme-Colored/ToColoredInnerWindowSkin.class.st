"
I am the skin of the inner windows in the colored themes. I make a window stand out from the page under it: a colored title bar, a darker body, a visible border and a shadow.

## Examples

```
ToColoredInnerWindowSkin instanceDefault
```

## Design Rationale

- The raw skin gives a window the background and border of any other container, so a window looks like a part of the page.
- My colors have their own tokens, so that they change without changing the other containers.

## Usage

`ToInnerWindow>>newColoredSkin` creates me, at the request of `ToColoredTheme>>newSkinFor:`. My tokens are defined by `ToColoredTheme class>>windowTokens`.
"
Class {
	#name : #ToColoredInnerWindowSkin,
	#superclass : #ToBasicWindowElementSkin,
	#instVars : [
		'previousEffect',
		'previousTitleBackground',
		'previousTitlePadding'
	],
	#category : #'Toplo-Theme-Colored'
}

{ #category : #instances }
ToColoredInnerWindowSkin class >> instanceDefault [

	<sampleInstance>
	^ self new
]

{ #category : #'event handling' }
ToColoredInnerWindowSkin >> installSkinEvent: anEvent [

	super installSkinEvent: anEvent.
	anEvent elementDo: [ :e |
		previousEffect := e effect.
		previousTitleBackground := e topBarElement background.
		previousTitlePadding := e topBarElement padding.
		e background: (e valueOfTokenNamed: #'color-bg-window').
		e border: (e valueOfTokenNamed: #'color-border-window').
		e effect: (e valueOfTokenNamed: #'effect-window').
		e topBarElement background: (e valueOfTokenNamed: #'color-bg-window-title').
		e topBarElement padding: (BlInsets horizontal: 0 vertical: 4) ]
]

{ #category : #'api - hooks' }
ToColoredInnerWindowSkin >> onUninstalledIn: anElement [
	"The skins of the other themes do not write the effect nor the title bar."

	super onUninstalledIn: anElement.
	previousEffect ifNil: [ ^ self ].
	anElement effect: previousEffect.
	anElement topBarElement background: previousTitleBackground.
	anElement topBarElement padding: previousTitlePadding
]
