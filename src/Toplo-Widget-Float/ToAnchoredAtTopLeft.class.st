"
I place an element at the top left corner of its reference. `ToAnchoredElement>>atTopLeft` creates me. See `ToAnchoredPlacement` for the rest.

## Examples

```
ToAnchoredPlacement examplePlacements
```
"
Class {
	#name : #ToAnchoredAtTopLeft,
	#superclass : #ToAnchoredPlacement,
	#category : #'Toplo-Widget-Float'
}

{ #category : #configuration }
ToAnchoredAtTopLeft >> configure: anAnchored [

	anAnchored constraintsDo: [ :c |
			c anchors removeAll.
			c anchors add: (c anchors topLeftAnchor on:
					 c anchors parent topLeftAnchor - anAnchored offset) ]
]
