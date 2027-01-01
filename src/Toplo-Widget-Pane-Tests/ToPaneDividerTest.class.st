"
I check that dragging a `ToPaneDivider` moves it and resizes its elements, that a denied drag does neither, that nothing else changes their shares of the pane, and that it is placed in the middle of the gap between them.
"
Class {
	#name : #ToPaneDividerTest,
	#superclass : #ToTestCaseWithSpace,
	#category : #'Toplo-Widget-Pane-Tests'
}

{ #category : #helpers }
ToPaneDividerTest >> drag: aDivider from: aStartPoint to: anEndPoint [

	aDivider dispatchEvent: (BlDragStartEvent new
		 position: aStartPoint;
		 yourself).
	self drag: aDivider to: anEndPoint
]

{ #category : #helpers }
ToPaneDividerTest >> drag: aDivider to: aPoint [

	aDivider dispatchEvent: (BlDragEvent new
		 position: aPoint;
		 modifiers: BlKeyModifiers new;
		 yourself).
	self settle
]

{ #category : #helpers }
ToPaneDividerTest >> elementsOf: aPane [
	"Answer the children of a pane without its dividers."

	^ aPane children copyWithoutAll: aPane dividers
]

{ #category : #helpers }
ToPaneDividerTest >> newPaneWithDivider [
	"Answer an open horizontal pane with two elements of fixed width and the divider between them."

	| pane |
	pane := ToPane horizontal withNullSkin.
	pane extent: 400 @ 300.
	pane addChildren: (#( 100 200 ) collect: [ :width |
		 ToElement new
			 vMatchParent;
			 width: width;
			 yourself ]).
	pane addDividers.
	space root addChild: pane.
	self settle.
	^ pane
]

{ #category : #helpers }
ToPaneDividerTest >> newPaneWithWeights: weights [
	"Answer an open horizontal pane of 400 pixels whose elements share the width, with a divider between them."

	| pane |
	pane := ToPane horizontal withNullSkin.
	pane extent: 400 @ 300.
	pane addChildren: (weights collect: [ :weight |
		 ToElement new
			 matchParent;
			 constraintsDo: [ :constraints | constraints linear weight: weight ];
			 yourself ]).
	space root addChild: pane.
	self settle.
	space deferAndSettle: [ pane addDividers ].
	^ pane
]

{ #category : #helpers }
ToPaneDividerTest >> newVerticalPaneWithLowerMargin: anInsets [
	"Answer an open vertical pane with two elements, the lower one with the given margin, and the divider between them."

	| pane upper lower |
	pane := ToPane vertical withNullSkin.
	pane extent: 200 @ 400.
	upper := ToElement new
		         height: 100;
		         hMatchParent;
		         yourself.
	lower := ToElement new
		         height: 100;
		         hMatchParent;
		         margin: anInsets;
		         yourself.
	pane addChildren: {
		upper.
		lower }.
	pane addDividers.
	space root addChild: pane.
	self settle.
	^ pane
]

{ #category : #helpers }
ToPaneDividerTest >> settle [

	5 timesRepeat: [ space settle ]
]

{ #category : #tests }
ToPaneDividerTest >> testAddADividerKeepsTheWeightsDuringAPulse [
	"The process of the test runs below the one of the host, so the space is laid out as soon as the divider is added."

	| pane process priority |
	pane := ToPane horizontal withNullSkin.
	pane extent: 400 @ 300.
	pane addChildren: (#( 1 3 ) collect: [ :weight |
		 ToElement new
			 matchParent;
			 constraintsDo: [ :constraints | constraints linear weight: weight ];
			 yourself ]).
	space root addChild: pane.
	self settle.
	process := Processor activeProcess.
	priority := process priority.
	process priority: space host pulseLoop processPriority - 1.
	[ pane addDividers ] ensure: [ process priority: priority ].
	self settle.
	self assert: pane firstChild width * 3 equals: pane children second width
]

{ #category : #tests }
ToPaneDividerTest >> testDeniedDragDoesNotResizeElements [

	| pane |
	pane := self newPaneWithDivider.
	pane dividers first addEventHandlerOn: ToDividerDragRequestEvent do: [ :event | event deny ].
	self drag: pane dividers first from: 100 @ 50 to: 130 @ 50.
	self assert: (self widthsOf: pane) equals: #( 100 200 )
]

{ #category : #tests }
ToPaneDividerTest >> testDeniedDragInAVerticalPaneDoesNotResizeElements [

	| pane |
	pane := self newVerticalPaneWithLowerMargin: BlInsets empty.
	pane dividers first addEventHandlerOn: ToDividerDragRequestEvent do: [ :event | event deny ].
	self drag: pane dividers first from: 50 @ 100 to: 50 @ 130.
	self assert: ((self elementsOf: pane) collect: [ :element | element height ] as: Array) equals: #( 100 100 )
]

{ #category : #tests }
ToPaneDividerTest >> testDividerComesBackWhenAHiddenElementIsReplaced [

	| pane divider element |
	pane := self newPaneWithDivider.
	divider := pane dividers first.
	element := (self elementsOf: pane) first.
	space deferAndSettle: [ element visibility: BlVisibility gone ].
	self assert: divider visibility equals: BlVisibility gone.

	space deferAndSettle: [ pane replaceChild: element with: ToElement new ].
	self assert: divider isVisible
]

{ #category : #tests }
ToPaneDividerTest >> testDividerFollowsTheReplacementOfAChild [

	| pane replacement divider |
	pane := self newPaneWithDivider.
	replacement := ToElement new
		               vMatchParent;
		               width: 200;
		               yourself.
	pane replaceChild: pane children second with: replacement.
	self settle.
	pane firstChild width: 150.
	self settle.
	divider := pane dividers first.
	self assert: replacement position x equals: 150.
	self assert: divider position x + (divider thickness / 2) equals: 150
]

{ #category : #tests }
ToPaneDividerTest >> testDividerIsGoneWithAnElement [

	| pane dividers |
	pane := self newPaneWithWeights: #( 1 1 2 ).
	dividers := pane dividers.
	(self elementsOf: pane) with: #( #( true false ) #( true true ) #( false true ) ) do: [ :element :gone |
		space deferAndSettle: [ element visibility: BlVisibility gone ].
		self assert: (dividers collect: [ :divider | divider visibility = BlVisibility gone ] as: Array) equals: gone.
		space deferAndSettle: [ element visibility: BlVisibility visible ].
		dividers do: [ :divider | self assert: divider isVisible ].
		self assert: dividers first position x + (dividers first thickness / 2) equals: 100 ]
]

{ #category : #tests }
ToPaneDividerTest >> testDividerIsGoneWithAnElementHiddenAtTheOpening [

	| pane divider |
	pane := ToPane horizontal withNullSkin.
	pane addChildren: {
		(ToElement new visibility: BlVisibility gone).
		ToElement new }.
	divider := pane addDividers first.
	space root addChild: pane.
	self settle.
	self assert: divider visibility equals: BlVisibility gone
]

{ #category : #tests }
ToPaneDividerTest >> testDividerKeepsTheVisibilityGivenByTheProgram [

	| pane divider element |
	pane := self newPaneWithDivider.
	divider := pane dividers first.
	element := (self elementsOf: pane) first.
	space deferAndSettle: [ divider visibility: BlVisibility hidden ].
	space deferAndSettle: [ element visibility: BlVisibility gone ].
	space deferAndSettle: [ element visibility: BlVisibility visible ].
	self assert: divider visibility equals: BlVisibility hidden
]

{ #category : #tests }
ToPaneDividerTest >> testDragBesideAnElementOfFixedWidth [
	"The fixed element does not share the pane in proportion to its weight, so it must not count in the weights of the other ones."

	| pane elements |
	elements := (1 to: 3) collect: [ :index | ToElement new matchParent ].
	elements first width: 100.
	pane := ToPane horizontal withNullSkin.
	pane extent: 500 @ 300.
	pane addChildren: elements.
	pane addDividers.
	space root addChild: pane.
	self settle.
	self drag: pane dividers first from: 100 @ 50 to: 150 @ 50.
	self assert: (self widthsOf: pane) equals: #( 150 150 200 )
]

{ #category : #tests }
ToPaneDividerTest >> testDragDeniedBeyondAWidthGoesOnWhenThePointerComesBack [

	| pane divider startX |
	pane := self newPaneWithDivider.
	divider := pane dividers first.
	startX := divider position x.
	divider addEventHandlerOn: ToDividerDragRequestEvent do: [ :event | event delta x > 50 ifTrue: [ event deny ] ].
	self drag: divider from: 100 @ 50 to: 140 @ 50.
	self assert: (self widthsOf: pane) equals: #( 140 160 ).

	self drag: divider to: 180 @ 50.
	self assert: (self widthsOf: pane) equals: #( 140 160 ).
	self assert: divider position x equals: startX + 40.

	self drag: divider to: 120 @ 50.
	self assert: (self widthsOf: pane) equals: #( 120 180 ).
	self assert: divider position x equals: startX + 20
]

{ #category : #tests }
ToPaneDividerTest >> testDragDispatchesOneDividerDragEvent [

	| divider count |
	divider := self newPaneWithDivider dividers first.
	count := 0.
	divider addEventHandlerOn: ToDividerDragEvent do: [ :event | count := count + 1 ].
	self drag: divider from: 100 @ 50 to: 130 @ 50.
	self assert: count equals: 1
]

{ #category : #tests }
ToPaneDividerTest >> testDragInAVerticalPaneKeepsTheSizesOfTheOtherElements [

	| pane elements |
	elements := (1 to: 4) collect: [ :index | ToElement new matchParent ].
	pane := ToPane vertical withNullSkin.
	pane extent: 300 @ 400.
	pane addChildren: elements.
	pane addDividers.
	space root addChild: pane.
	self settle.
	self drag: pane dividers first from: 50 @ 100 to: 50 @ 130.
	self assert: (elements collect: [ :element | element height rounded ] as: Array) equals: #( 130 70 100 100 )
]

{ #category : #tests }
ToPaneDividerTest >> testDragKeepsTheShareOfAHiddenElement [

	| pane hidden |
	pane := self newPaneWithWeights: #( 1 1 2 ).
	hidden := (self elementsOf: pane) first.
	space deferAndSettle: [ hidden visibility: BlVisibility gone ].
	self drag: pane dividers second from: 133 @ 50 to: 200 @ 50.
	space deferAndSettle: [ hidden visibility: BlVisibility visible ].
	self assert: hidden width rounded equals: 100
]

{ #category : #tests }
ToPaneDividerTest >> testDragKeepsTheSizesOfTheOtherElements [

	| pane |
	pane := self newPaneWithWeights: #( 1 1 2 ).
	self drag: pane dividers first from: 100 @ 50 to: 130 @ 50.
	self assert: (self widthsOf: pane) equals: #( 130 70 200 ).

	self drag: pane dividers second from: 200 @ 50 to: 240 @ 50.
	self assert: (self widthsOf: pane) equals: #( 130 110 160 )
]

{ #category : #tests }
ToPaneDividerTest >> testDragMovesDivider [

	| divider startX |
	divider := self newPaneWithDivider dividers first.
	startX := divider position x.
	self drag: divider from: 100 @ 50 to: 130 @ 50.
	self assert: divider position x equals: startX + 30
]

{ #category : #tests }
ToPaneDividerTest >> testDragPastAnElementKeepsTheSizesOfTheOtherElements [

	| pane |
	pane := self newPaneWithWeights: #( 1 1 2 ).
	self drag: pane dividers first from: 100 @ 50 to: 300 @ 50.
	self assert: (self widthsOf: pane) equals: #( 199 1 200 )
]

{ #category : #tests }
ToPaneDividerTest >> testDragResizesElements [

	| pane |
	pane := self newPaneWithDivider.
	self drag: pane dividers first from: 100 @ 50 to: 130 @ 50.
	self assert: pane firstChild width equals: 130.
	self assert: pane children second width equals: 170
]

{ #category : #tests }
ToPaneDividerTest >> testDragResizesTheReplacementOfAChild [

	| pane replacement |
	pane := self newPaneWithDivider.
	replacement := ToElement new
		               vMatchParent;
		               width: 100;
		               yourself.
	pane replaceChild: pane firstChild with: replacement.
	self settle.
	self drag: pane dividers first from: 100 @ 50 to: 130 @ 50.
	self assert: replacement width equals: 130.
	self assert: pane children second width equals: 170
]

{ #category : #tests }
ToPaneDividerTest >> testElementNarrowerThanItsMarginComesBackWithItsSize [

	| pane |
	pane := self newPaneWithWeights: #( 1 1 ).
	(self elementsOf: pane) do: [ :element | element margin: (BlInsets all: 20) ].
	pane width: 50.
	self settle.
	pane width: 400.
	self settle.
	self assert: (self widthsOf: pane) equals: #( 160 160 )
]

{ #category : #tests }
ToPaneDividerTest >> testHiddenElementComesBackWithItsSize [

	| pane |
	pane := self newPaneWithWeights: #( 1 1 2 ).
	(self elementsOf: pane) do: [ :element |
		space deferAndSettle: [ element visibility: BlVisibility gone ].
		space deferAndSettle: [ element visibility: BlVisibility visible ].
		self assert: (self widthsOf: pane) equals: #( 100 100 200 ) ]
]

{ #category : #tests }
ToPaneDividerTest >> testHorizontalDividerIsCenteredBetweenMargins [
	"The lower element has a top margin and no bottom margin: the gap is between the margins."

	| divider |
	divider := (self newVerticalPaneWithLowerMargin: (BlInsets top: 20 bottom: 0)) dividers first.
	self assert: divider position y + (divider thickness / 2) equals: 100
]

{ #category : #tests }
ToPaneDividerTest >> testHorizontalDividerIsCenteredWithSymmetricMargin [

	| divider |
	divider := (self newVerticalPaneWithLowerMargin: (BlInsets all: 20)) dividers first.
	self assert: divider position y + (divider thickness / 2) equals: 100
]

{ #category : #tests }
ToPaneDividerTest >> testReplaceAChildKeepsTheWeightsDuringAPulse [
	"The process of the test runs below the one of the host, so the space is laid out between the removal of the child and the addition of its replacement"

	| pane first second replacement process priority |
	pane := self newPaneWithWeights: #( 1 3 ).
	first := pane firstChild.
	second := pane children second.
	replacement := ToElement new constraints: first constraints.
	process := Processor activeProcess.
	priority := process priority.
	process priority: space host pulseLoop processPriority - 1.
	[ pane replaceChild: first with: replacement ] ensure: [ process priority: priority ].
	self settle.
	self assert: replacement width equals: 100.
	self assert: second width equals: 300
]

{ #category : #tests }
ToPaneDividerTest >> testReplacementOfAChildKeepsItsShareOfAWiderPane [

	| pane first second replacement |
	pane := self newPaneWithWeights: #( 1 3 ).
	first := pane firstChild.
	second := pane children second.
	replacement := ToElement new constraints: first constraints.
	space deferAndSettle: [ pane replaceChild: first with: replacement ].
	self assert: replacement width equals: 100.

	pane width: 800.
	self settle.
	self assert: replacement width equals: 200.
	self assert: second width equals: 600
]

{ #category : #tests }
ToPaneDividerTest >> testResizedPaneWithOneDividerKeepsTheShares [

	| pane elements |
	pane := ToPane horizontal withNullSkin.
	pane extent: 400 @ 300.
	elements := (1 to: 4) collect: [ :index | ToElement new matchParent ].
	pane addChildren: elements.
	pane addDividerBetween: elements first and: elements second.
	space root addChild: pane.
	self settle.
	self assert: (self widthsOf: pane) equals: #( 100 100 100 100 ).

	pane width: 800.
	self settle.
	self assert: (self widthsOf: pane) equals: #( 200 200 200 200 )
]

{ #category : #tests }
ToPaneDividerTest >> testShowAnElementHiddenAtTheOpening [

	| pane hidden shown |
	hidden := ToElement new
		          matchParent;
		          visibility: BlVisibility gone;
		          yourself.
	shown := ToElement new matchParent.
	pane := ToPane horizontal withNullSkin.
	pane extent: 400 @ 300.
	pane addChildren: {
		hidden.
		shown }.
	pane addDividers.
	space root addChild: pane.
	self settle.
	self assert: shown width equals: 400.

	hidden visibility: BlVisibility visible.
	self settle.
	self assert: hidden width equals: 200.
	self assert: shown width equals: 200
]

{ #category : #helpers }
ToPaneDividerTest >> widthsOf: aPane [

	^ (self elementsOf: aPane) collect: [ :element | element width rounded ] as: Array
]
