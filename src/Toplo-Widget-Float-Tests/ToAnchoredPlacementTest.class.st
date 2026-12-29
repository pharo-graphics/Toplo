"
I test the subclasses of `ToAnchoredPlacement`, with a `ToFloatElement` of 20 @ 20. I check the position in the space, so the anchors made by a placement and their use by the layout.
"
Class {
	#name : #ToAnchoredPlacementTest,
	#superclass : #ToAnchoredElementTest,
	#category : #'Toplo-Widget-Float-Tests'
}

{ #category : #helpers }
ToAnchoredPlacementTest >> assertPlacementsWithOffset: aPoint are: associations [
	"The keys are the messages that choose a placement, and the values the positions in the space."

	associations do: [ :each |
		| float |
		float := self newFloat.
		float offset: aPoint.
		float perform: each key.
		self attach: float.
		self assert: each key -> (self positionOf: float) equals: each ]
]

{ #category : #helpers }
ToAnchoredPlacementTest >> newFloat [

	^ ToFloatElement new
		  extent: 20 @ 20;
		  offset: 0 @ 0;
		  yourself
]

{ #category : #tests }
ToAnchoredPlacementTest >> testChangingThePlacementOrTheOffsetMovesTheElement [

	| float |
	float := self newFloat
		         atTopLeft;
		         yourself.
	self attach: float.
	space deferAndSettle: [ float atBottomRight ].
	self assert: (self positionOf: float) equals: 280 @ 130.
	space deferAndSettle: [ float offset: 5 @ 5 ].
	self assert: (self positionOf: float) equals: 285 @ 135
]

{ #category : #tests }
ToAnchoredPlacementTest >> testExplicitPlacementUsesTheAnchorsOfItsAction [

	| neighbor float |
	neighbor := self newFloat
		            atTopLeft;
		            yourself.
	self attach: neighbor.
	float := self newFloat.
	float placement: (ToAnchoredExplicitPlacement new
		 constraintsAction: [ :c | c anchors add: (c anchors topLeftAnchor on: neighbor bottomRightAnchor) ];
		 yourself).
	self attach: float.
	self assert: (self positionOf: float) equals: 120 @ 70
]

{ #category : #tests }
ToAnchoredPlacementTest >> testPerimeterPlacementTurnsClockwiseFromTheTop [

	| pivot |
	pivot := self newFloat
		         geometry: BlCircleGeometry new;
		         extent: 60 @ 60;
		         atCenter;
		         yourself.
	self attach: pivot.
	self assert: (self positionOf: pivot) equals: 170 @ 70.
	{
		(0 -> (190 @ 60)).
		(90 -> (220 @ 90)).
		(180 -> (190 @ 120)).
		(270 -> (160 @ 90)) } do: [ :each |
			| float |
			float := self newFloat.
			float atPerimeterAround: pivot atDegrees: each key.
			self attach: float.
			self assert: (self positionOf: float) rounded equals: each value ]
]

{ #category : #tests }
ToAnchoredPlacementTest >> testPlacementsAlignTheElementWithItsReference [

	self assertPlacementsWithOffset: 0 @ 0 are: {
		(#atTopLeft -> (100 @ 50)).
		(#atTop -> (190 @ 50)).
		(#atTopRight -> (280 @ 50)).
		(#atLeft -> (100 @ 90)).
		(#atCenter -> (190 @ 90)).
		(#atRight -> (280 @ 90)).
		(#atBottomLeft -> (100 @ 130)).
		(#atBottom -> (190 @ 130)).
		(#atBottomRight -> (280 @ 130)) }
]

{ #category : #tests }
ToAnchoredPlacementTest >> testPositiveOffsetsMoveTheElementOutwards [

	self assertPlacementsWithOffset: 5 @ 8 are: {
		(#atTopLeft -> (95 @ 42)).
		(#atTop -> (195 @ 42)).
		(#atTopRight -> (285 @ 42)).
		(#atLeft -> (95 @ 98)).
		(#atCenter -> (195 @ 98)).
		(#atRight -> (285 @ 98)).
		(#atBottomLeft -> (95 @ 138)).
		(#atBottom -> (195 @ 138)).
		(#atBottomRight -> (285 @ 138)) }
]
