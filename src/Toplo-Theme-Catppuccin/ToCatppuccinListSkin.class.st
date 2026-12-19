"
I am the skin of the lists in the Catppuccin and pastel themes. I draw the border of a focused list with the token `focus-border-paint`.

## Examples

```
ToCatppuccinListSkin instanceDefault
```

## Design Rationale

- The raw skin uses `color-primary`, which is also the color of the links and checkboxes: a theme could not choose the border alone.

## Usage

`ToListElement>>newCatppuccinSkin` creates me. The subclasses of `ToListElement` with their own raw skin keep it.
"
Class {
	#name : #ToCatppuccinListSkin,
	#superclass : #ToListElementSkin,
	#category : #'Toplo-Theme-Catppuccin'
}

{ #category : #instances }
ToCatppuccinListSkin class >> instanceDefault [

	<sampleInstance>
	^ self new
]

{ #category : #'event handling' }
ToCatppuccinListSkin >> focusedSkinEvent: anEvent [

	super focusedSkinEvent: anEvent.
	anEvent elementDo: [ :e | e border: (e valueOfTokenNamed: #'focus-border-paint') ]
]
