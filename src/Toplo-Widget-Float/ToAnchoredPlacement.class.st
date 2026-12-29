"
I am the way a `ToAnchoredElement` is placed relatively to another element. I am abstract, and I have one subclass for each corner, each edge and the center, one for the perimeter of an element, and one for any other anchors.

## Examples

```
ToAnchoredPlacement examplePlacements
```

## Design Rationale

- I translate a placement into anchors of `BlAnchorLayout`, so an anchored element follows its reference when it moves or changes its extent, without any computation of positions in Toplo.
- The element is aligned inside its reference: `atTopLeft` puts the two top left corners at the same point. The offset is then added outwards, see `ToAnchoredElement`.
- I read the offset from the element, so except for the subclasses with a state of their own, I can be shared.

## Usage

1. `ToAnchoredElement` creates me in its messages `atTopLeft`, `atCenter`… or receives me with `placement:`.
2. `ToAnchoredElement>>applyConfiguration` sends me `configure:`, which replaces the anchors of the element.

To define a placement, subclass me and define `configure:`, or use `ToAnchoredExplicitPlacement`.
"
Class {
	#name : #ToAnchoredPlacement,
	#superclass : #Object,
	#category : #'Toplo-Widget-Float'
}

{ #category : #examples }
ToAnchoredPlacement class >> examplePlacements [
	"Nine floats over an element, one for each placement on its border and at its center."

	<example>
	| space reference |
	reference := ToElement new.
	reference
		extent: 300 @ 200;
		position: 50 @ 50;
		border: (BlBorder paint: Color gray width: 1).
	#( atTopLeft atTop atTopRight atLeft atCenter atRight atBottomLeft atBottom atBottomRight ) do: [ :each |
		| float |
		float := (ToLabel text: each) asFloatElement.
		float offset: 0 @ 0.
		float perform: each.
		float attachToElement: reference ].
	space := BlSpace new.
	space extent: 400 @ 300.
	space root addChild: reference.
	space show.
	^ space
]

{ #category : #instances }
ToAnchoredPlacement class >> instanceDefault [
	"When I am abstract, I answer an instance of one of my subclasses."

	<sampleInstance>
	^ self isAbstract
		  ifTrue: [ ToAnchoredAtCenter new ]
		  ifFalse: [ self new ]
]

{ #category : #testing }
ToAnchoredPlacement class >> isAbstract [

	^ self == ToAnchoredPlacement
]

{ #category : #configuration }
ToAnchoredPlacement >> configure: anAnchored [

	self subclassResponsibility 
]
