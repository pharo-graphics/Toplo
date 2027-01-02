"
I am the divider between two elements of a `ToPane`. The user drags me to give more room to one element and less to the other.

I am created with the two elements I separate, with `between:and:`; `new` is an error. `weight:` sets the weight of the first one. See `ToDivider` for the drag itself.

## Examples

```
ToPaneDivider exampleDefault
```

## Design Rationale

- I follow my elements instead of keeping a size of my own: after each layout I center myself in the gap between them, so resizing the window, or changing the orientation or direction of the pane, keeps me in place. I am gone while one of them is gone.
- Elements that match their parent keep their size as a weight. Only a drag changes it, so the proportions stay when the pane is resized, and an element that was hidden comes back with its size. Other elements get an explicit width or height.
- Dragging with Shift resizes only the first element, and gives both elements an explicit size instead of a weight.

## Usage

1. `ToPane>>addDividers` and `ToPane>>addDividerBetween:and:` create me and add me to the pane.
2. When I am added, `ToPaneDividerEventHandler` gives me the orientation across the one of the pane, and listens to the pane and to my two elements to place me again.
3. `ToPane>>dividers` answers me; `ToPane>>removeDividers` removes me.

## Implementation Notes

- `weightPerPixel` turns the size that a drag gives to an element into a weight that agrees with the ones of the other elements of the pane.

## Invariants and Assumptions

- My two elements are children of the same pane as me, and stay so as long as I am there. When `ToPane>>replaceChild:with:` replaces one of them, its replacement becomes mine.

## Variables

### Instance variables

- **firstResizedElement** (`BlElement`): the element whose weight or size a drag sets.
- **secondResizedElement** (`BlElement`): the element on my other side.
- **resizingHandler** (`ToPaneDividerEventHandler`): listens to the pane and to my two elements, and places me again when they change.
- **visibilityToRestore** (`BlVisibility`): the visibility I had before one of my elements was gone. It is nil while both are there.
"
Class {
	#name : #ToPaneDivider,
	#superclass : #ToDivider,
	#instVars : [
		'firstResizedElement',
		'secondResizedElement',
		'resizingHandler',
		'visibilityToRestore'
	],
	#category : #'Toplo-Widget-Pane-Core'
}

{ #category : #'instance creation' }
ToPaneDivider class >> between: aFirstElement and: aSecondElement [

	^ self basicNew
		  firstResizedElement: aFirstElement;
		  secondResizedElement: aSecondElement;
		  initialize;
		  yourself
]

{ #category : #examples }
ToPaneDivider class >> exampleDefault [
	"A pane whose two elements are resized by dragging their divider."

	<example>
	^ self instanceDefault parent openInSpace
]

{ #category : #instances }
ToPaneDivider class >> instanceDefault [

	<sampleInstance>
	^ self instanceInHorizontalPane
]

{ #category : #instances }
ToPaneDivider class >> instanceInHorizontalPane [
	"Answer the first divider of a pane of three elements side by side."

	<sampleInstance>
	| pane |
	pane := ToPane horizontal matchParent.
	pane addChildren: ({
		 Color blue.
		 Color red.
		 Color green } collect: [ :color | ToPane demoElementColored: color ]).
	^ pane addDividers first
]

{ #category : #instances }
ToPaneDivider class >> instanceInVerticalPane [
	"Answer the first divider of a pane of three stacked elements."

	<sampleInstance>
	| pane |
	pane := ToPane vertical matchParent.
	pane addChildren: ({
		 Color blue.
		 Color red.
		 Color green } collect: [ :color | ToPane demoElementColored: color ]).
	^ pane addDividers first
]

{ #category : #instances }
ToPaneDivider class >> instanceWeighted [
	"Answer a divider that gives a smaller weight to the first of two elements."

	<sampleInstance>
	| pane |
	pane := ToPane horizontal matchParent.
	pane addChildren: ({
		 Color blue.
		 Color red } collect: [ :color | ToPane demoElementColored: color ]).
	^ pane addDividers first
		  weight: 0.3;
		  yourself
]

{ #category : #'instance creation' }
ToPaneDivider class >> new [

	^ self error: 'Use between:and:'
]

{ #category : #accessing }
ToPaneDivider >> bottomResizedElement [

	^ self topResizedElement = self firstResizedElement
		  ifTrue: [ self secondResizedElement ]
		  ifFalse: [ self firstResizedElement ]
]

{ #category : #layout }
ToPaneDivider >> canApplyLayoutOnPanes [
	"An element that is being replaced has no parent. I keep my place until its replacement is there."

	^ self hasParent and: [ self parent width isZero not and: [ self firstResizedElement hasParent and: [ self secondResizedElement hasParent ] ] ]
]

{ #category : #initialization }
ToPaneDivider >> defaultEventHandler [
	"I keep it, because it has to listen to the elements that replace mine"

	^ resizingHandler := ToPaneDividerEventHandler new
]

{ #category : #accessing }
ToPaneDivider >> firstResizedElement [

	^ firstResizedElement
]

{ #category : #accessing }
ToPaneDivider >> firstResizedElement: anElement [

	firstResizedElement := anElement
]

{ #category : #testing }
ToPaneDivider >> isWeighted: anElement [
	"Answer whether my pane gives a size to this element in proportion to its weight."

	^ self isVertical ifTrue: [ anElement isHMatchParent ] ifFalse: [ anElement isVMatchParent ]
]

{ #category : #layout }
ToPaneDivider >> layoutHorizontally [

	| firstY secondY gap |
	firstY := self topResizedElement bounds bottom
	          + self topResizedElement margin bottom.
	secondY := self bottomResizedElement bounds top
	           - self bottomResizedElement margin top.

	gap := secondY - firstY / 2 - (self thickness / 2).
	" since I'm ignored by layout, I can set my position explicitely here "
	self position: 0 @ (firstY + gap)
]

{ #category : #layout }
ToPaneDivider >> layoutVertically [

	| gap firstX secondX |
	firstX := self leftResizedElement bounds right
	          + self leftResizedElement margin right.

	secondX := self rightResizedElement bounds left
	           - self rightResizedElement margin left.

	gap := secondX - firstX - self thickness / 2.
	" since I'm ignored by layout, I can set my position explicitely here "
	self position: (firstX + gap) @ 0
]

{ #category : #accessing }
ToPaneDivider >> leftResizedElement [

	^ self firstResizedElement bounds left < self secondResizedElement bounds left
		  ifTrue: [ self firstResizedElement ]
		  ifFalse: [ self secondResizedElement ]
]

{ #category : #accessing }
ToPaneDivider >> lengthOf: anElement [
	"Answer the size that I change when I am dragged."

	^ self isVertical ifTrue: [ anElement width ] ifFalse: [ anElement height ]
]

{ #category : #layout }
ToPaneDivider >> onLayout: aBounds context: aBlElementBoundsUpdateContext [

	super onLayout: aBounds context: aBlElementBoundsUpdateContext.
	self canApplyLayoutOnPanes ifFalse: [ ^ self ].

	self isHorizontal
		ifTrue: [ self layoutHorizontally ]
		ifFalse: [ self layoutVertically ].


]

{ #category : #accessing }
ToPaneDivider >> replaceResizedElement: anElement with: anotherElement [

	firstResizedElement == anElement ifTrue: [ firstResizedElement := anotherElement ].
	secondResizedElement == anElement ifTrue: [ secondResizedElement := anotherElement ].
	resizingHandler replaceResizedElement: anElement with: anotherElement.
	self updateVisibility
]

{ #category : #accessing }
ToPaneDivider >> rightResizedElement [

	^ self leftResizedElement = self firstResizedElement
		  ifTrue: [ self secondResizedElement ]
		  ifFalse: [ self firstResizedElement ]
]

{ #category : #accessing }
ToPaneDivider >> secondResizedElement [

	^ secondResizedElement
]

{ #category : #accessing }
ToPaneDivider >> secondResizedElement: anElement [

	secondResizedElement := anElement
]

{ #category : #accessing }
ToPaneDivider >> topResizedElement [

	^ self firstResizedElement bounds top < self secondResizedElement bounds top
		  ifTrue: [ self firstResizedElement ]
		  ifFalse: [ self secondResizedElement ]
]

{ #category : #accessing }
ToPaneDivider >> updateVisibility [
	"I have nothing to separate while one of my elements is gone.
	I restore the visibility that I had, so the one given by the program stays."

	({
		 self firstResizedElement.
		 self secondResizedElement } anySatisfy: [ :element | element visibility = BlVisibility gone ])
		ifTrue: [
			visibilityToRestore ifNotNil: [ ^ self ].
			visibilityToRestore := self visibility.
			self visibility: BlVisibility gone ]
		ifFalse: [
			visibilityToRestore ifNil: [ ^ self ].
			self visibility: visibilityToRestore.
			visibilityToRestore := nil ]
]

{ #category : #accessing }
ToPaneDivider >> weight: aFloat [

	self constraints linear weight: aFloat.
	self firstResizedElement constraints linear weight: aFloat.
]

{ #category : #accessing }
ToPaneDivider >> weightPerPixel [
	"The weighted elements of my pane share it in proportion to their weights, so a pixel has the same weight in all of them. With the weights that it gives, a drag resizes my two elements without any effect on the other ones."

	| weightedElements length weight |
	weightedElements := {
		                    self firstResizedElement.
		                    self secondResizedElement } select: [ :element | self isWeighted: element ].
	length := weightedElements sumNumbers: [ :element | self lengthOf: element ].
	weight := weightedElements sumNumbers: [ :element | element constraints linear weight ].
	^ (length isZero or: [ weight isZero ]) ifTrue: [ 1 ] ifFalse: [ weight / length ]
]
