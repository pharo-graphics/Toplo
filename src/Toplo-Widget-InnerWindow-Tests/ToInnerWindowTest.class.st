"
I test the inner windows, that are windows drawn inside a space: their layout and what a user does with the mouse, such as bringing a window to the front, moving it, resizing it, maximizing it and closing it.
"
Class {
	#name : #ToInnerWindowTest,
	#superclass : #ToTestCaseWithSpace,
	#category : #'Toplo-Widget-InnerWindow-Tests-Core'
}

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
