"
I test what the badges share: how a badge is attached, detached, and follows its reference element with a `ToBadgedElementEventHandler`. I also test `ToLabelledBadge` and `ToCompositeBadge`. `ToNumericalBadgeTest` tests the numbers.
"
Class {
	#name : #ToBadgeTest,
	#superclass : #ToAnchoredElementTest,
	#category : #'Toplo-Widget-Float-Tests'
}

{ #category : #helpers }
ToBadgeTest >> newBadge [
	"Its extent is 16 @ 16."

	^ ToNumericalBadge new
		  count: 5;
		  yourself
]

{ #category : #tests }
ToBadgeTest >> testAttachedBadgeIsInTheRootOfTheSpace [

	| badge |
	badge := self newBadge.
	self deny: badge isAttached.
	self attach: badge.
	self assert: badge isAttached.
	self assert: badge referenceElement identicalTo: reference.
	self assert: badge parent identicalTo: space root
]

{ #category : #'tests - errors' }
ToBadgeTest >> testAttachingAnAttachedBadgeRaisesError [

	| badge |
	badge := self newBadge.
	self attach: badge.
	self
		should: [ badge attachToElement: ToElement new ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'Already attached to an element' ]
]

{ #category : #tests }
ToBadgeTest >> testBadgeAppearsAndDisappearsWithItsReference [

	| badge |
	space deferAndSettle: [ reference removeFromParent ].
	badge := self newBadge.
	self attach: badge.
	self assert: badge isAttached.
	self deny: badge isAttachedToSceneGraph.
	space deferAndSettle: [ space root addChild: reference ].
	self assert: badge isAttachedToSceneGraph.
	space deferAndSettle: [ reference removeFromParent ].
	self assert: badge isAttached.
	self deny: badge isAttachedToSceneGraph
]

{ #category : #tests }
ToBadgeTest >> testBadgeFollowsItsReference [

	| badge |
	badge := self newBadge.
	self attach: badge.
	space deferAndSettle: [ reference position: 50 @ 20 ].
	self assert: (self positionOf: badge) equals: 244 @ 10.
	space deferAndSettle: [ reference extent: 100 @ 100 ].
	self assert: (self positionOf: badge) equals: 144 @ 10
]

{ #category : #tests }
ToBadgeTest >> testBadgeHasRoundEnds [

	| badge |
	badge := self newBadge.
	self attach: badge.
	self assert: badge geometry cornerRadii topLeft equals: badge height / 2
]

{ #category : #tests }
ToBadgeTest >> testCompositeBadgePutsItsBadgesInARow [

	| badge first second |
	badge := ToCompositeBadge new.
	first := self newBadge.
	second := self newBadge.
	badge addChildren: {
		first.
		second }.
	self attach: badge.
	self assert: (self positionOf: second) equals: (self positionOf: first) + (16 @ 0)
]

{ #category : #tests }
ToBadgeTest >> testDefaultPlacementIsOverTheTopRightCorner [

	| badge |
	badge := self newBadge.
	self attach: badge.
	self assert: badge extent equals: 16 @ 16.
	self assert: (self positionOf: badge) equals: 294 @ 40
]

{ #category : #tests }
ToBadgeTest >> testDetachedBadgeCanBeAttachedAgain [

	| badge |
	badge := self newBadge.
	self attach: badge.
	space deferAndSettle: [ badge detachFromElement ].
	self deny: badge isAttached.
	self deny: badge isAttachedToSceneGraph.
	self attach: badge.
	self assert: badge isAttached.
	self assert: badge isAttachedToSceneGraph
]

{ #category : #tests }
ToBadgeTest >> testDetachedBadgeNoLongerFollowsTheRemovedReference [

	| badge |
	badge := self newBadge.
	self attach: badge.
	space deferAndSettle: [ badge detachFromElement ].
	space deferAndSettle: [ reference removeFromParent ].
	space deferAndSettle: [ space root addChild: reference ].
	self deny: badge isAttachedToSceneGraph
]

{ #category : #tests }
ToBadgeTest >> testDetachingABadgeKeepsTheOtherOnes [

	| badge other |
	badge := self newBadge.
	other := self newBadge.
	self attach: badge.
	self attach: other.
	space deferAndSettle: [ badge detachFromElement ].
	self deny: badge isAttached.
	self assert: other isAttached.
	self assert: other isAttachedToSceneGraph
]

{ #category : #tests }
ToBadgeTest >> testLabelledBadgeShowsItsText [

	| badge |
	badge := ToLabelledBadge new
		         labelText: 'new';
		         yourself.
	self attach: badge.
	self assert: badge label text asString equals: 'new'.
	self assert: badge label isAttachedToSceneGraph.
	self assert: badge width > 16
]
