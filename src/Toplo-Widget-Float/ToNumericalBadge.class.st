"
I am a badge showing a number, my count. My tooltip shows the whole number when I show only a part of it.

## Examples

```
ToBaseBadge exampleBadges
```

## Design Rationale

- A count over my `overflowCount`, 99 by default, is shown as ""99+"", so that I stay small. My `count` keeps its value.
- A count of zero usually means that there is nothing to notice, so I show no text then, unless `showZero:` is true. I am still displayed, as a disc without text.

## Usage

Change my count with `count:`, `increment`, `decrement`, `incrementBy:` or `decrementBy:`, even when I am attached: my label is updated at once. See `ToBaseBadge` for the rest.

## Implementation Notes

- My slots are observable: my label is built again each time `count`, `overflowCount` or `showZero` changes.
"
Class {
	#name : #ToNumericalBadge,
	#superclass : #ToBadge,
	#traits : 'TObservable',
	#classTraits : 'TObservable classTrait',
	#instVars : [
		'#count => ObservableSlot',
		'#overflowCount => ObservableSlot',
		'#showZero => ObservableSlot'
	],
	#category : #'Toplo-Widget-Float'
}

{ #category : #instances }
ToNumericalBadge class >> instanceDefault [

	<sampleInstance>
	^ self new
		  count: 5;
		  yourself
]

{ #category : #accessing }
ToNumericalBadge >> count [

	^ count ifNil: [ count := 0 ]
]

{ #category : #accessing }
ToNumericalBadge >> count: aNumber [

	count := aNumber
]

{ #category : #'private - accessing' }
ToNumericalBadge >> countChanged [

	| n t label |
	n := self count min: self overflowCount.
	self children reverseDo: [ :child | child removeFromParent ].
	(n isZero not or: [ showZero ]) ifFalse: [
			self extent: self minWidth asPoint.
			^ self ].
	self fitContent.
	t := String streamContents: [ :str |
			     str nextPutAll: n asString.
			     count > overflowCount ifTrue: [ str nextPut: $+ ] ].
	label := ToLabel text: t.
	label constraintsDo: [ :c |
			c frame horizontal alignCenter.
			c frame vertical alignCenter ].
	self addChild: label
]

{ #category : #accessing }
ToNumericalBadge >> decrement [

	self decrementBy: 1
]

{ #category : #accessing }
ToNumericalBadge >> decrementBy: aNumber [

	count := self count - aNumber
]

{ #category : #accessing }
ToNumericalBadge >> increment [

	self incrementBy: 1
]

{ #category : #accessing }
ToNumericalBadge >> incrementBy: aNumber [

	count := self count + aNumber
]

{ #category : #initialization }
ToNumericalBadge >> initialize [

	super initialize.
	self class initializeSlots: self.
	showZero := false.
	self property: #count whenChangedDo: [ self countChanged ].
	self property: #overflowCount whenChangedDo: [ self countChanged ].
	self property: #showZero whenChangedDo: [ self countChanged ].
	self tooltipBuilder: [ :window :request |
		window root addChild: (ToLabel text: self count asString) ].
	self countChanged
]

{ #category : #accessing }
ToNumericalBadge >> overflowCount [

	^ overflowCount ifNil: [ overflowCount := 99 ]
]

{ #category : #accessing }
ToNumericalBadge >> overflowCount: aNumber [

	overflowCount := aNumber
]

{ #category : #accessing }
ToNumericalBadge >> showZero: aBoolean [

	showZero := aBoolean 
]
