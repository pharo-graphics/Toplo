"
I am the event handler of a `ToPaneDivider`: I add to the drag the resizing of the two elements it separates. See `ToDividerEventHandler` for the drag requests and events.

When the drag starts I remember the bounds of both elements, and each step resizes them from there. I also keep the divider in step with its pane: orientation, extent, and position and visibility of its elements.

## Examples

```
ToPaneDivider exampleDefault
```

## Design Rationale

- I listen to the pane and to the elements only while the divider is in the pane: the listeners are added when it is added to its parent and removed with it.
- Minimum extents stop an element from collapsing when the pointer goes past it.

## Usage

1. `ToPaneDivider>>defaultEventHandler` creates me and the divider adds me in `initialize`.
2. The divider sends me the drag events and the events of being added to and removed from its parent.

## Implementation Notes

- The elements are resized in `dragElementsFromEvent:`, which runs only when the drag request is accepted: a denied request leaves them as they are.
- In a left-to-right pane the delta is negated because `resizeBounds:by:onEvent:` subtracts the horizontal delta.
"
Class {
	#name : #ToPaneDividerEventHandler,
	#superclass : #ToDividerEventHandler,
	#instVars : [
		'additionalHandlers',
		'globalSideStartBounds',
		'weightPerPixel'
	],
	#category : #'Toplo-Widget-Pane-Core'
}

{ #category : #accessing }
ToPaneDividerEventHandler >> dragDeltaFromEvent: anEvent [
	"Stop where one of the elements has its minimum extent. Further, the other one would take its place from the rest of the pane."

	| delta divider firstRoom secondRoom |
	delta := super dragDeltaFromEvent: anEvent.
	anEvent modifiers isShift ifTrue: [ ^ delta ].
	divider := anEvent currentTarget.
	firstRoom := globalSideStartBounds first extent - self minimumExtent.
	secondRoom := globalSideStartBounds second extent - self minimumExtent.
	^ (divider isVertical and: [ divider parent isRightToLeft ]) ifTrue: [ delta min: firstRoom max: secondRoom negated ] ifFalse: [ delta min: secondRoom max: firstRoom negated ]
]

{ #category : #'dnd handlers' }
ToPaneDividerEventHandler >> dragElementsFromEvent: anEvent [

	| firstTargetBounds secondTargetBounds dragDelta divider secondDragDelta |
	divider := anEvent currentTarget.
	firstTargetBounds := globalSideStartBounds first copy.
	secondTargetBounds := globalSideStartBounds second copy.

	dragDelta := self dragDeltaFromEvent: anEvent.

	(divider isVertical and: [ divider parent isLeftToRight ]) ifTrue: [
		dragDelta := dragDelta negated ].

	self
		dragEvent: anEvent
		resizedElement: divider firstResizedElement
		bounds: firstTargetBounds
		by: dragDelta.

	secondDragDelta := anEvent modifiers isShift
		                   ifTrue: [ 0 @ 0 ]
		                   ifFalse: [ dragDelta negated ].
	self
		dragEvent: anEvent
		resizedElement: divider secondResizedElement
		bounds: secondTargetBounds
		by: secondDragDelta.

	divider requestLayout
]

{ #category : #'dnd handlers' }
ToPaneDividerEventHandler >> dragEvent: anEvent [
	"Consume the event even when the drag is denied."

	anEvent consume.
	super dragEvent: anEvent
]

{ #category : #'dnd handlers' }
ToPaneDividerEventHandler >> dragEvent: anEvent resizedElement: aResizedElement bounds: aTargetBounds by: aDelta [

	| divider  |
	divider := anEvent currentTarget.

	" compute the new extent "
	self resizeBounds: aTargetBounds by: aDelta onEvent: anEvent.
	aResizedElement globalBoundsToLocal: aTargetBounds.
	aResizedElement localBoundsToParent: aTargetBounds.

	" in case of matchParent, the width/height must be converted as a weight "
	divider isVertical
		ifTrue: [
				self
					horizontalDragEvent: anEvent
					resizedElement: aResizedElement
					width: aTargetBounds width ]
		ifFalse: [
				self
					verticalDragEvent: anEvent
					resizedElement: aResizedElement
					height: aTargetBounds height ]
]

{ #category : #'dnd handlers' }
ToPaneDividerEventHandler >> dragStartEvent: anEvent [
	" consume before super send to ensure dragged state "

	| divider |
	super dragStartEvent: anEvent.
	divider := anEvent currentTarget.

	"side element's original bounds"
	globalSideStartBounds := {
		                         divider firstResizedElement bounds.
		                         divider secondResizedElement bounds } collect: [ :bnds | bnds inSpace bounds ].
	weightPerPixel := divider weightPerPixel
]

{ #category : #'event handling' }
ToPaneDividerEventHandler >> elementAddedToParentEvent: anEvent [

	| divider pane |
	divider := anEvent currentTarget.
	pane := divider parent.

	divider horizontal: pane isVertical.
	additionalHandlers := OrderedCollection new.
	additionalHandlers add: pane -> (BlEventHandler
		 on: BlElementExtentChangedEvent
		 do: [ divider requestLayout ]).
	additionalHandlers add: pane -> (BlEventHandler
		 on: ToLayoutOrientationChangedEvent
		 do: [ divider horizontal: pane isVertical ]).
	{
		divider firstResizedElement.
		divider secondResizedElement } do: [ :element |
			additionalHandlers add: element -> (BlEventHandler
				 on: BlElementPositionChangedEvent
				 do: [ divider requestLayout ]).
			additionalHandlers add: element -> (BlEventHandler
				 on: BlElementVisibilityChangedEvent
				 do: [ divider updateVisibility ]) ].

	additionalHandlers do: [ :assoc | assoc key addEventHandler: assoc value ].
	divider updateVisibility
]

{ #category : #'event handling' }
ToPaneDividerEventHandler >> elementRemovedFromParentEvent: anEvent [

	additionalHandlers do: [ :assoc | assoc key removeEventHandler: assoc value ].
	additionalHandlers := nil
]

{ #category : #'api - accessing' }
ToPaneDividerEventHandler >> eventsToHandle [

	^ super eventsToHandle , {
		  BlElementAddedToParentEvent.
		  BlElementRemovedFromParentEvent }
]

{ #category : #'dnd handlers' }
ToPaneDividerEventHandler >> horizontalDragEvent: anEvent resizedElement: aResizedElement width: aWidth [

	(aResizedElement isHMatchParent not or: [ anEvent modifiers isShift ]) ifTrue: [
		aResizedElement width: aWidth.
		^ self ].
	aResizedElement constraints linear weight: aWidth * weightPerPixel
]

{ #category : #accessing }
ToPaneDividerEventHandler >> minimumExtent [

	^ 1@1
]

{ #category : #accessing }
ToPaneDividerEventHandler >> otherResizedElementFrom: aResizedElement event: anEvent [

	| divider |
	divider := anEvent currentTarget.
	^ aResizedElement = divider firstResizedElement
		  ifTrue: [ divider secondResizedElement ]
		  ifFalse: [ divider firstResizedElement ]
]

{ #category : #'event handling' }
ToPaneDividerEventHandler >> replaceResizedElement: anElement with: anotherElement [
	"Listen to anotherElement in place of anElement"

	additionalHandlers := additionalHandlers collect: [ :association |
		                      association key == anElement
			                      ifTrue: [
				                      anElement removeEventHandler: association value.
				                      anotherElement addEventHandler: association value.
				                      anotherElement -> association value ]
			                      ifFalse: [ association ] ]
]

{ #category : #'dnd handlers' }
ToPaneDividerEventHandler >> resizeBounds: aBlBounds by: aPoint onEvent: anEvent [

	| divider |
	divider := anEvent currentTarget.
	divider isHorizontal
		ifTrue: [
				aBlBounds extent:
					(aBlBounds extent + (0.0 @ aPoint y) max: self minimumExtent) ]
		ifFalse: [
				aBlBounds extent:
					(aBlBounds extent - (aPoint x @ 0.0) max: self minimumExtent) ]
]

{ #category : #'dnd handlers' }
ToPaneDividerEventHandler >> verticalDragEvent: anEvent resizedElement: aResizedElement height: aHeight [

	(aResizedElement isVMatchParent not or: [ anEvent modifiers isShift ]) ifTrue: [
		aResizedElement height: aHeight.
		^ self ].
	aResizedElement constraints linear weight: aHeight * weightPerPixel
]
