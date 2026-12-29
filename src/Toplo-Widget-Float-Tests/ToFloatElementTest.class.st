"
I test `ToFloatElement` and the `ToFloatOverlay` that holds it: how a float is attached, detached, and follows its reference element. `ToAnchoredPlacementTest` tests the placements.
"
Class {
	#name : #ToFloatElementTest,
	#superclass : #ToAnchoredElementTest,
	#category : #'Toplo-Widget-Float-Tests'
}

{ #category : #helpers }
ToFloatElementTest >> newFloat [

	^ ToFloatElement new
		  extent: 20 @ 20;
		  yourself
]

{ #category : #tests }
ToFloatElementTest >> testAsFloatElementHoldsTheElement [

	| button float |
	button := ToElement new
		          extent: 25 @ 25;
		          yourself.
	float := button asFloatElement.
	self attach: float.
	self assert: float extent equals: 25 @ 25.
	self assert: button parent parent identicalTo: float
]

{ #category : #tests }
ToFloatElementTest >> testAttachedFloatIsInTheOverlayOfItsReference [

	| float other |
	float := self newFloat.
	other := self newFloat.
	self deny: float isAttached.
	self attach: float.
	self attach: other.
	self assert: float isAttached.
	self assert: float parent class equals: ToFloatOverlay.
	self assert: float parent parent identicalTo: reference.
	self assert: other parent identicalTo: float parent
]

{ #category : #'tests - errors' }
ToFloatElementTest >> testAttachingAnAttachedFloatRaisesError [

	| float |
	float := self newFloat.
	float attachToElement: ToElement new.
	self should: [ float attachToElement: ToElement new ] raise: BlAlreadyAddedAsChildError
]

{ #category : #tests }
ToFloatElementTest >> testDefaultPlacementIsInsideTheBottomRightCorner [

	| float |
	float := self newFloat.
	self attach: float.
	self assert: (self positionOf: float) equals: 270 @ 120
]

{ #category : #tests }
ToFloatElementTest >> testDetachedFloatCanBeAttachedAgain [

	| float |
	float := self newFloat.
	self attach: float.
	space deferAndSettle: [ float detachFromElement ].
	self deny: float isAttached.
	self deny: float isAttachedToSceneGraph.
	self attach: float.
	self assert: float isAttached.
	self assert: (self positionOf: float) equals: 270 @ 120
]

{ #category : #tests }
ToFloatElementTest >> testDetachingAFloatThatIsNotAttachedDoesNothing [

	| float |
	float := self newFloat.
	float detachFromElement.
	self deny: float isAttached
]

{ #category : #tests }
ToFloatElementTest >> testFloatFollowsItsReference [

	| float |
	float := self newFloat.
	self attach: float.
	space deferAndSettle: [ reference position: 50 @ 20 ].
	self assert: (self positionOf: float) equals: 220 @ 90.
	space deferAndSettle: [ reference extent: 100 @ 60 ].
	self assert: (self positionOf: float) equals: 120 @ 50
]

{ #category : #tests }
ToFloatElementTest >> testInnerElementMatchesTheFloatThatMatchesItsParent [

	| float inner |
	inner := nil.
	float := ToFloatElement new.
	float builder: [ :e | inner := e ].
	self attach: float.
	self assert: inner extent equals: 0 @ 0.
	space deferAndSettle: [ float hMatchParent ].
	self assert: inner extent equals: 200 @ 0.
	space deferAndSettle: [ float vMatchParent ].
	self assert: inner extent equals: 200 @ 100
]
