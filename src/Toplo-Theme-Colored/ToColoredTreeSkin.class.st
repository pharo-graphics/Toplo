"
I am the skin of the trees in the colored themes. I draw the border of a focused tree with the token `focus-border-paint`, for the reason given by `ToColoredListSkin`.

## Examples

```
ToColoredTreeSkin instanceDefault
```

## Usage

`ToTreeElement>>newColoredSkin` creates me. The tree of a tree table keeps its own raw skin.
"
Class {
	#name : #ToColoredTreeSkin,
	#superclass : #ToBasicListElementSkin,
	#category : #'Toplo-Theme-Colored'
}

{ #category : #instances }
ToColoredTreeSkin class >> instanceDefault [

	<sampleInstance>
	^ self new
]

{ #category : #'event handling' }
ToColoredTreeSkin >> focusedSkinEvent: anEvent [

	super focusedSkinEvent: anEvent.
	anEvent elementDo: [ :e | e border: (e valueOfTokenNamed: #'focus-border-paint') ]
]
