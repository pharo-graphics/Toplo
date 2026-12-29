"
I place an element at the bottom right corner of its reference. `ToAnchoredElement>>atBottomRight` creates me. See `ToAnchoredPlacement` for the rest.

## Examples

```
ToAnchoredPlacement examplePlacements
```
"
Class {
	#name : #ToAnchoredAtBottomRight,
	#superclass : #ToAnchoredPlacement,
	#category : #'Toplo-Widget-Float'
}

{ #category : #configuration }
ToAnchoredAtBottomRight >> configure: anAnchored [

	anAnchored constraintsDo: [ :c |
			c anchors removeAll.
			c anchors add: (c anchors bottomRightAnchor on:
					 c anchors parent bottomRightAnchor + anAnchored offset ) ]
]
