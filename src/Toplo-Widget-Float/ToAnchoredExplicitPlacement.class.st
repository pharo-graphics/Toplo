"
I am a placement whose anchors are made by a block of the client. Use me when the other subclasses of `ToAnchoredPlacement` do not fit, for example to put a float next to another one.

## Examples

```
ToAnchoredExplicitPlacement instanceDefault
```

## Usage

A client creates me, gives me with `constraintsAction:` a block that receives the constraints of the element and adds anchors to them, and gives me to `ToAnchoredElement>>placement:`. The previous anchors are removed before the block is evaluated.

## Implementation Notes

- The offset of the element is ignored, unless the block uses it.
"
Class {
	#name : #ToAnchoredExplicitPlacement,
	#superclass : #ToAnchoredPlacement,
	#instVars : [
		'constraintsAction'
	],
	#category : #'Toplo-Widget-Float'
}

{ #category : #instances }
ToAnchoredExplicitPlacement class >> instanceDefault [
	"At the top left corner, 5 pixels inside."

	<sampleInstance>
	^ self new
		  constraintsAction: [ :c | c anchors add: (c anchors topLeftAnchor on: c anchors parent topLeftAnchor + (5 @ 5)) ];
		  yourself
]

{ #category : #configuration }
ToAnchoredExplicitPlacement >> configure: anAnchored [

	anAnchored constraintsDo: [ :c |
			c anchors removeAll.
			constraintsAction value: c ]
]

{ #category : #accessing }
ToAnchoredExplicitPlacement >> constraintsAction: aValuable [ 

	constraintsAction := aValuable
]
