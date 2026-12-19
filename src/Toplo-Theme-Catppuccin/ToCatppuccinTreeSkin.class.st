"
I am the skin of the trees in the Catppuccin and pastel themes. I draw the border of a focused tree with the token `focus-border-paint`, for the reason given by `ToCatppuccinListSkin`.

## Examples

```
ToCatppuccinTreeSkin instanceDefault
```

## Usage

`ToTreeElement>>newCatppuccinSkin` creates me. The tree of a tree table keeps its own raw skin.
"
Class {
	#name : #ToCatppuccinTreeSkin,
	#superclass : #ToBasicListElementSkin,
	#category : #'Toplo-Theme-Catppuccin'
}

{ #category : #instances }
ToCatppuccinTreeSkin class >> instanceDefault [

	<sampleInstance>
	^ self new
]

{ #category : #'event handling' }
ToCatppuccinTreeSkin >> focusedSkinEvent: anEvent [

	super focusedSkinEvent: anEvent.
	anEvent elementDo: [ :e | e border: (e valueOfTokenNamed: #'focus-border-paint') ]
]
