"
I am the skin of the lists in the colored themes. I draw the border of a focused list with the token `focus-border-paint`.

## Examples

```
ToColoredListSkin instanceDefault
```

## Design Rationale

- The raw skin uses `color-primary`, which is also the color of the links and checkboxes: a theme could not choose the border alone.

## Usage

`ToListElement>>newColoredSkin` creates me. The subclasses of `ToListElement` with their own raw skin keep it.
"
Class {
	#name : #ToColoredListSkin,
	#superclass : #ToListElementSkin,
	#category : #'Toplo-Theme-Colored'
}

{ #category : #instances }
ToColoredListSkin class >> instanceDefault [

	<sampleInstance>
	^ self new
]

{ #category : #'event handling' }
ToColoredListSkin >> focusedSkinEvent: anEvent [

	super focusedSkinEvent: anEvent.
	anEvent elementDo: [ :e | e border: (e valueOfTokenNamed: #'focus-border-paint') ]
]
