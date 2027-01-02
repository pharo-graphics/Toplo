"
I test the inner windows, that are windows drawn inside a space: their layout and what a user does with the mouse, such as bringing a window to the front, moving it, resizing it, maximizing it and closing it.
"
Class {
	#name : #ToInnerWindowTest,
	#superclass : #ToTestCaseWithSpace,
	#category : #'Toplo-Widget-InnerWindow-Tests-Core'
}

{ #category : #helpers }
ToInnerWindowTest >> boundsOf: aWindow afterDragOf: aHandleClass [

	| handle |
	space deferAndSettle: [
		aWindow
			position: 100 @ 100;
			extent: 300 @ 200 ].
	handle := (self handlesOf: aWindow) detect: [ :child | child class = aHandleClass ].
	handle eventSimulator dragBy: 20 @ 10.
	^ aWindow position corner: aWindow position + aWindow extent
]

{ #category : #helpers }
ToInnerWindowTest >> handlesOf: aWindow [

	^ aWindow children asArray select: [ :child | child class inheritsFrom: ToPredefinedResizeHandle ]
]

{ #category : #helpers }
ToInnerWindowTest >> openWindowAt: aPoint [

	| window |
	window := ToInnerWindow new.
	window position: aPoint.
	space deferAndSettle: [ space root addChild: window ].
	^ window
]

{ #category : #tests }
ToInnerWindowTest >> testClickInPaneBringsWindowToFront [

	| back middle front button clicked |
	back := self openWindowAt: 0 @ 0.
	middle := self openWindowAt: 40 @ 40.
	front := self openWindowAt: 80 @ 80.
	clicked := false.
	button := ToButton new.
	button
		labelText: 'Button';
		clickAction: [ clicked := true ].
	space deferAndSettle: [ back pane addChild: button ].

	button eventSimulator click.

	self assert: clicked.
	self assert: space root children sortedByElevation asArray equals: {
		middle.
		front.
		back }
]

{ #category : #tests }
ToInnerWindowTest >> testCornersDoNotCoverButtons [

	| window cornerBounds |
	window := self openWindowAt: 0 @ 0.
	cornerBounds := (self handlesOf: window)
		                select: [ :handle | handle class inheritsFrom: ToCornerResizeHandle ]
		                thenCollect: [ :handle | handle bounds inSpace bounds asRectangle ].

	self assert: cornerBounds size equals: 4.
	{
		window closeButton.
		window expandButton } do: [ :button | cornerBounds do: [ :bounds | self deny: (bounds intersects: button bounds inSpace bounds asRectangle) ] ]
]

{ #category : #tests }
ToInnerWindowTest >> testDragByTopBarMovesWindowToFront [

	| back front |
	back := self openWindowAt: 0 @ 0.
	front := self openWindowAt: 80 @ 80.

	back titleLabel eventSimulator dragBy: 30 @ 20.

	self assert: back position equals: 30 @ 20.
	self assert: space root children sortedByElevation asArray equals: {
		front.
		back }
]

{ #category : #tests }
ToInnerWindowTest >> testDragOfCornersResizesInBothDirections [

	| window |
	window := self openWindowAt: 0 @ 0.

	self assert: (self boundsOf: window afterDragOf: ToTopLeftResizeHandle) equals: (120 @ 110 corner: 400 @ 300).
	self assert: (self boundsOf: window afterDragOf: ToTopRightResizeHandle) equals: (100 @ 110 corner: 420 @ 300).
	self assert: (self boundsOf: window afterDragOf: ToBottomLeftResizeHandle) equals: (120 @ 100 corner: 400 @ 310).
	self assert: (self boundsOf: window afterDragOf: ToBottomRightResizeHandle) equals: (100 @ 100 corner: 420 @ 310)
]

{ #category : #tests }
ToInnerWindowTest >> testLongTitleDoesNotMoveExpandButton [

	| window expandButtonBounds titleElement |
	window := self openWindowAt: 0 @ 0.
	expandButtonBounds := window expandButton bounds inSpace bounds.

	space deferAndSettle: [ window title: (String new: 200 withAll: $a) ].

	titleElement := window titleLabel innerElement.
	self assert: window expandButton bounds inSpace bounds equals: expandButtonBounds.
	self assert: titleElement bounds inSpace bounds right <= expandButtonBounds left
]

{ #category : #tests }
ToInnerWindowTest >> testPaneFillsWindowAddedToOpenSpace [

	| window handles |
	"The elements added first to a space are configured again by its first configuration pass, so only the second window shows what an open space does."
	self openWindowAt: 0 @ 0.
	window := self openWindowAt: 20 @ 20.
	handles := self handlesOf: window.

	self assert: handles size equals: 8.
	handles do: [ :handle | self assert: handle constraints ignoredByLayout ].
	self assert: window pane width equals: window width.
	self assert: window topBarElement height + window pane height equals: window height
]

{ #category : #tests }
ToInnerWindowTest >> testTitleIsCenteredAndNotCut [
	"The title is wider than a third of the window."

	| window titleElement titleBounds |
	window := self openWindowAt: 0 @ 0.
	space deferAndSettle: [ window title: 'Senders of initialize in the image' ].

	titleElement := window titleLabel innerElement.
	titleBounds := titleElement bounds inSpace bounds.
	self assert: titleBounds width > (window width / 3).
	self assert: titleElement width <= window titleLabel width.
	self assert: (titleBounds center x closeTo: window width / 2 precision: 1)
]
