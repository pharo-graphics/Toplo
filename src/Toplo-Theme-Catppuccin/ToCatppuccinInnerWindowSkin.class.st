"
I am the skin of the inner windows in the Catppuccin themes. I make a window stand out from the page under it: a colored title bar, a darker body, a visible border and a shadow.

## Examples

```
ToCatppuccinInnerWindowSkin instanceDefault
```

## Design Rationale

- The raw skin gives a window the background and border of any other container, so a window looks like a part of the page.
- My colors have their own tokens, so that they change without changing the other containers.

## Usage

`ToInnerWindow>>newCatppuccinSkin` creates me, at the request of `ToCatppuccinTheme>>newSkinFor:`. My tokens are defined by `ToCatppuccinTheme class>>windowTokens`.
"
Class {
	#name : #ToCatppuccinInnerWindowSkin,
	#superclass : #ToBasicWindowElementSkin,
	#instVars : [
		'previousEffect',
		'previousTitleBackground',
		'previousTitlePadding'
	],
	#category : #'Toplo-Theme-Catppuccin'
}

{ #category : #instances }
ToCatppuccinInnerWindowSkin class >> instanceDefault [

	<sampleInstance>
	^ self new
]

{ #category : #'event handling' }
ToCatppuccinInnerWindowSkin >> installSkinEvent: anEvent [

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
ToCatppuccinInnerWindowSkin >> onUninstalledIn: anElement [
	"The skins of the other themes do not write the effect nor the title bar."

	super onUninstalledIn: anElement.
	previousEffect ifNil: [ ^ self ].
	anElement effect: previousEffect.
	anElement topBarElement background: previousTitleBackground.
	anElement topBarElement padding: previousTitlePadding
]
