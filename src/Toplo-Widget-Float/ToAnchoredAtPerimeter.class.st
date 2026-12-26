"
I place the center of an element on the perimeter of another one, the pivotal element, at a given angle. The angle 0 is at the top, and the angles grow clockwise.

## Examples

```
ToAnchoredAtPerimeter examplePerimeter
```

## Usage

`ToAnchoredElement>>atPerimeterAround:atDegrees:` creates me. The pivotal element is usually a float, attached to the same reference element as the elements placed around it.

## Invariants and Assumptions

- The pivotal element must be laid out with the element I place, so be another child of the same parent. With the reference element itself as the pivot, the layout raises an error.
- The offset is added as it is, not outwards.
"
Class {
	#name : #ToAnchoredAtPerimeter,
	#superclass : #ToAnchoredPlacement,
	#instVars : [
		'radians',
		'pivotalElement'
	],
	#category : #'Toplo-Widget-Float'
}

{ #category : #examples }
ToAnchoredAtPerimeter class >> examplePerimeter [
	"Floats around a circle, with their angle in degrees."

	<example>
	| space reference pivot |
	reference := ToElement new.
	reference extent: 300 @ 300.
	pivot := ToFloatElement new.
	pivot
		geometry: BlCircleGeometry new;
		border: (BlBorder paint: Color gray width: 1);
		extent: 200 @ 200;
		offset: 0 @ 0;
		atCenter;
		attachToElement: reference.
	0 to: 315 by: 45 do: [ :each |
		| float |
		float := (ToLabel text: each asString) asFloatElement.
		float offset: 0 @ 0.
		float atPerimeterAround: pivot atDegrees: each.
		float attachToElement: reference ].
	space := BlSpace new.
	space extent: 300 @ 300.
	space root addChild: reference.
	space show.
	^ space
]

{ #category : #instances }
ToAnchoredAtPerimeter class >> instanceDefault [
	"At the right of a circle."

	<sampleInstance>
	^ self new
		  around: (ToElement new
			   geometry: BlCircleGeometry new;
			   yourself)
		  atDegrees: 90;
		  yourself
]

{ #category : #accessing }
ToAnchoredAtPerimeter >> around: aPivotalElement atDegrees: anAngleInDegrees [

	self pivotalElement: aPivotalElement.
	self degrees: anAngleInDegrees
]

{ #category : #accessing }
ToAnchoredAtPerimeter >> around: aPivotalElement atRadians: anAngleInRadians [

	self pivotalElement: aPivotalElement.
	self radians: anAngleInRadians
]

{ #category : #configuration }
ToAnchoredAtPerimeter >> configure: anAnchored [

	anAnchored constraintsDo: [ :c |
			c anchors removeAll.
			c anchors add: (c anchors centerAnchor on:
					 (pivotalElement perimeterAnchor radians: radians)
					 + anAnchored offset) ]
]

{ #category : #accessing }
ToAnchoredAtPerimeter >> degrees: anAngleInDegrees [

	radians := anAngleInDegrees degreesToRadians 
]

{ #category : #accessing }
ToAnchoredAtPerimeter >> pivotalElement: anElement [

	pivotalElement := anElement
]

{ #category : #accessing }
ToAnchoredAtPerimeter >> radians: anAngleInRadians [

	radians := anAngleInRadians
]
