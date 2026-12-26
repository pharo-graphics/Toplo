"
I place an element at the top right corner of its reference. `ToAnchoredElement>>atTopRight` creates me. See `ToAnchoredPlacement` for the rest.

## Examples

```
ToAnchoredPlacement examplePlacements
```
"
Class {
	#name : #ToAnchoredAtTopRight,
	#superclass : #ToAnchoredPlacement,
	#category : #'Toplo-Widget-Float'
}

{ #category : #configuration }
ToAnchoredAtTopRight >> configure: anAnchored [

	anAnchored constraintsDo: [ :c |
			c anchors removeAll.
			c anchors add: (c anchors topRightAnchor on:
					 c anchors parent topRightAnchor + (anAnchored offset x @ anAnchored offset y negated )) ]
]
