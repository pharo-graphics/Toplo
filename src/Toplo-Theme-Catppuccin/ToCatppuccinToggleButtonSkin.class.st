"
I am the skin of the toggle buttons in the Catppuccin and pastel themes, including the ones of a segmented list. I draw a checked button with the tokens `color-bg-button-checked` and `color-text-button-checked`.

## Examples

```
ToCatppuccinToggleButtonSkin instanceDefault
```

## Design Rationale

- The raw skin fills a checked button with `color-primary-checked`. The tab panes and the checkboxes of a segmented list use this token as a text color, so a theme with a pale selection cannot use it as a fill.
- In a segmented list, the label of the selected button follows the selection of the list and takes its text color. I set the selection tokens of the label so that it takes the text color of the button.

## Usage

`ToToggleButton>>newCatppuccinSkin` creates me, for the direct instances of `ToToggleButton` only: the checkboxes and tabs keep their raw skin. I remove the tokens of the label when I am uninstalled.
"
Class {
	#name : #ToCatppuccinToggleButtonSkin,
	#superclass : #ToToggleButtonSkin,
	#category : #'Toplo-Theme-Catppuccin'
}

{ #category : #instances }
ToCatppuccinToggleButtonSkin class >> instanceDefault [

	<sampleInstance>
	^ self new
]

{ #category : #'event handling' }
ToCatppuccinToggleButtonSkin >> checkedSkinEvent: anEvent [

	super checkedSkinEvent: anEvent.
	anEvent elementDo: [ :e |
		| foreground |
		foreground := e valueOfTokenNamed: #'color-text-button-checked'.
		e background: (e valueOfTokenNamed: #'color-bg-button-checked').
		e iconDo: [ :icon | icon adaptToColor: foreground ].
		e labelDo: [ :label |
			label addTokenNamed: #'color-text' withValue: foreground.
			label foreground: foreground ] ]
]

{ #category : #'event handling' }
ToCatppuccinToggleButtonSkin >> installSkinEvent: anEvent [

	super installSkinEvent: anEvent.
	anEvent elementDo: [ :e |
		e labelDo: [ :label |
			self labelTokens do: [ :each | label addTokenNamed: each withValue: (e valueOfTokenNamed: #'color-text-button-checked') ] ] ]
]

{ #category : #private }
ToCatppuccinToggleButtonSkin >> labelTokens [

	^ #( #'selected-focused-foreground' #'selected-unfocused-foreground' )
]

{ #category : #'api - hooks' }
ToCatppuccinToggleButtonSkin >> onUninstalledIn: anElement [

	super onUninstalledIn: anElement.
	anElement labelDo: [ :label |
		self labelTokens do: [ :each | label removeTokenNamed: each ].
		label removeTokenNamed: #'color-text' ]
]

{ #category : #'event handling' }
ToCatppuccinToggleButtonSkin >> selectedSkinEvent: anEvent [

	super selectedSkinEvent: anEvent.
	anEvent elementDo: [ :e |
		e labelDo: [ :label | label addTokenNamed: #'color-text' withValue: (e valueOfTokenNamed: #'color-text-button-checked') ] ]
]

{ #category : #'event handling' }
ToCatppuccinToggleButtonSkin >> uncheckedSkinEvent: anEvent [

	super uncheckedSkinEvent: anEvent.
	anEvent elementDo: [ :e | e labelDo: [ :label | label foreground: (e valueOfTokenNamed: #'color-text') ] ]
]
