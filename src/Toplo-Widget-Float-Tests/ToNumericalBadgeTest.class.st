"
I test the text shown by `ToNumericalBadge`. No space is needed, because the badge changes its label as soon as its count changes.
"
Class {
	#name : #ToNumericalBadgeTest,
	#superclass : #TestCase,
	#instVars : [
		'badge'
	],
	#category : #'Toplo-Widget-Float-Tests'
}

{ #category : #running }
ToNumericalBadgeTest >> setUp [

	super setUp.
	badge := ToNumericalBadge new
]

{ #category : #helpers }
ToNumericalBadgeTest >> shownText [
	"Answer nil when the badge shows no text."

	badge hasChildren ifFalse: [ ^ nil ].
	^ badge firstChild text asString
]

{ #category : #tests }
ToNumericalBadgeTest >> testCountOverTheOverflowCountIsFollowedByAPlus [

	badge count: 99.
	self assert: self shownText equals: '99'.
	badge increment.
	self assert: self shownText equals: '99+'.
	self assert: badge count equals: 100.
	badge overflowCount: 500.
	self assert: self shownText equals: '100'
]

{ #category : #tests }
ToNumericalBadgeTest >> testShowsItsCount [

	badge count: 5.
	self assert: self shownText equals: '5'.
	badge increment.
	self assert: self shownText equals: '6'.
	badge decrementBy: 4.
	self assert: self shownText equals: '2'.
	self assert: badge childrenCount equals: 1
]

{ #category : #tests }
ToNumericalBadgeTest >> testTextDisappearsWhenTheCountIsBackToZero [

	badge increment.
	self assert: self shownText equals: '1'.
	badge decrement.
	self assert: self shownText isNil
]

{ #category : #tests }
ToNumericalBadgeTest >> testZeroIsShownOnlyOnDemand [

	self assert: badge count equals: 0.
	self assert: self shownText isNil.
	badge showZero: true.
	self assert: self shownText equals: '0'.
	badge showZero: false.
	self assert: self shownText isNil
]
