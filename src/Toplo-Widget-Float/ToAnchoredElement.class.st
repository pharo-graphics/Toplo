"
I am an element placed over another one, my reference element, without taking part in its layout: a float (`ToBaseFloatElement`) or a badge (`ToBaseBadge`). I am abstract. My placement says to which point of the reference element I am aligned, and my offset how far from it I am.

## Examples

```
ToFloatElement exampleFloat.
ToBaseBadge exampleBadges
```

## Design Rationale

- The placement is an object (`ToAnchoredPlacement`) and not a symbol, so a client can define its own one.
- A positive offset moves me away from the center of the reference element, whatever the corner or the edge: with 5 @ 8, `atTopLeft` moves me to the left and up, `atBottomRight` to the right and down. `atCenter` moves me to the right and down.
- A float is a child of its reference element, and a badge is not. This is why `attachToElement:`, `detachFromElement` and `isAttached` are defined by my subclasses.
- I never take the focus.

## Usage

1. A client creates an instance of one of my concrete subclasses, and fills it with `builder:` or its own messages.
2. It chooses a placement (`atTopLeft`, `atCenter`, `atPerimeterAround:atDegrees:`, `placement:`…) and an `offset:`. They can be changed at any time.
3. It sends `attachToElement:` with the reference element. An element that is attached must be detached before it is attached to another one.
4. `detachFromElement` removes me from the reference element. I can be attached again.

## Implementation Notes

- A change of the placement or the offset requests a configuration. My anchors are computed by `applyConfiguration`, so in the next pulse.
"
Class {
	#name : #ToAnchoredElement,
	#superclass : #ToElement,
	#instVars : [
		'offset',
		'placement'
	],
	#category : #'Toplo-Widget-Float'
}

{ #category : #instances }
ToAnchoredElement class >> instanceDefault [
	"When I am abstract, I answer an instance of one of my subclasses."

	<sampleInstance>
	^ self isAbstract
		  ifTrue: [ ToFloatElement instanceDefault ]
		  ifFalse: [ self new ]
]

{ #category : #testing }
ToAnchoredElement class >> isAbstract [

	^ self == ToAnchoredElement
]

{ #category : #configuration }
ToAnchoredElement >> applyConfiguration [ 

	placement configure: self
]

{ #category : #configuration }
ToAnchoredElement >> atBottom [

	self placement: ToAnchoredAtBottom new
]

{ #category : #configuration }
ToAnchoredElement >> atBottomLeft [

	self placement: ToAnchoredAtBottomLeft new
]

{ #category : #configuration }
ToAnchoredElement >> atBottomRight [

	self placement: ToAnchoredAtBottomRight new
]

{ #category : #configuration }
ToAnchoredElement >> atCenter [

	self placement: ToAnchoredAtCenter new
]

{ #category : #configuration }
ToAnchoredElement >> atLeft [

	self placement: ToAnchoredAtLeft new
]

{ #category : #configuration }
ToAnchoredElement >> atPerimeterAround: aPivotalElement atDegrees: anAngleInDegrees [

	self placement: (ToAnchoredAtPerimeter new
			 around: aPivotalElement atDegrees: anAngleInDegrees;
			 yourself)
]

{ #category : #configuration }
ToAnchoredElement >> atRight [

	self placement: ToAnchoredAtRight new
]

{ #category : #configuration }
ToAnchoredElement >> atTop [

	self placement: ToAnchoredAtTop new
]

{ #category : #configuration }
ToAnchoredElement >> atTopLeft [

	self placement: ToAnchoredAtTopLeft new
]

{ #category : #configuration }
ToAnchoredElement >> atTopRight [

	self placement: ToAnchoredAtTopRight new
]

{ #category : #'attaching  / detaching' }
ToAnchoredElement >> attachToElement: anElement [

	self subclassResponsibility 
]

{ #category : #accessing }
ToAnchoredElement >> builder: aValuable [

	self subclassResponsibility 
]

{ #category : #initialization }
ToAnchoredElement >> defaultElevation [

	" to be over context menu selection element "
	^ BlRelativeElevation elevation: 16
]

{ #category : #initialization }
ToAnchoredElement >> defaultOffset [

	^ 0 @ 0

]

{ #category : #initialization }
ToAnchoredElement >> defaultPlacement [ 

	^ ToAnchoredAtCenter new
]

{ #category : #'attaching  / detaching' }
ToAnchoredElement >> detachFromElement [

	self subclassResponsibility 
]

{ #category : #initialization }
ToAnchoredElement >> initialize [ 

	super initialize.
	self focusability: BlFocusability none.
	self elevation: self defaultElevation.
	self fitContent.
	offset := self defaultOffset.
	placement := self defaultPlacement 

]

{ #category : #'attaching  / detaching' }
ToAnchoredElement >> isAttached [

	^ self subclassResponsibility 
]

{ #category : #accessing }
ToAnchoredElement >> offset [

	^ offset
]

{ #category : #accessing }
ToAnchoredElement >> offset: aPoint [

	offset := aPoint.
	self requestConfiguration 
]

{ #category : #accessing }
ToAnchoredElement >> placement: aPlacement [

	placement := aPlacement.
	self requestConfiguration 
]

{ #category : #accessing }
ToAnchoredElement >> referenceElement [ 

	^ self constraints anchors referenceElement
]

{ #category : #accessing }
ToAnchoredElement >> referenceElement: anElement [

	(anElement isNotNil and: [ self referenceElement isNotNil ]) ifTrue: [ 
			Error signal: 'Already attached to an element' ].
	self constraintsDo: [ :c | c anchors referenceElement: anElement ]
]
