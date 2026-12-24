Class {
	#name : #ToTreeElementTest,
	#superclass : #ToParameterizedHostTest,
	#instVars : [
		'tree'
	],
	#category : #'Toplo-Widget-Tree-Tests-Core'
}

{ #category : #helpers }
ToTreeElementTest >> clickOnArrowAtPosition: anInteger [

	tree allChildrenBreadthFirstDo: [ :each |
		((each isKindOf: ToTreeNodeContainer) and: [ each holder position = anInteger ]) ifTrue: [
			each arrowButton eventSimulator click.
			space settle.
			^ self ] ].
	self fail: 'There is no node at this position'
]

{ #category : #running }
ToTreeElementTest >> setUp [

	super setUp.
	tree := ToTreeElement new.
	tree childrenGetter: [ :dataItem |
			Array streamContents: [ :stream |
				dataItem do: [ :c | stream nextPut: c asSymbol ] ] ].
	space deferAndSettle: [
		tree dataAccessor addAll: { #AAA. #BBB. #CCC }.
		space root addChild: tree ]
]

{ #category : #'expanding-collapsing tests' }
ToTreeElementTest >> testClickOnArrowDoesNotSelectWhenTheClicksDoNotSelect [

	space deferAndSettle: [
		tree extent: 200 @ 200.
		tree primarySelectionMode selectOnClick: false.
		tree primarySelectionMode selectOnPressed: false ].
	self clickOnArrowAtPosition: 2.
	self assert: tree dataSource second isExpanded.
	self assertEmpty: tree selecter selectedIndexes
]

{ #category : #'expanding-collapsing tests' }
ToTreeElementTest >> testClickOnArrowOfAnExpandedNodeSelectsTheLine [
	"Not a second click in the previous test, because the simulator makes it a double click."

	space deferAndSettle: [
		tree extent: 200 @ 200.
		tree dataSource second expand.
		tree selecter selectIndex: 3 ].
	self clickOnArrowAtPosition: 2.
	self deny: tree dataSource second isExpanded.
	self assert: tree selecter selectedIndexes equals: { 2 }
]

{ #category : #'expanding-collapsing tests' }
ToTreeElementTest >> testClickOnArrowSelectsTheLine [

	space deferAndSettle: [
		tree extent: 200 @ 200.
		tree selecter selectIndex: 3 ].
	self clickOnArrowAtPosition: 2.
	self assert: tree dataSource second isExpanded.
	self assert: tree selecter selectedIndexes equals: { 2 }.
	self assert: tree hasFocus
]

{ #category : #'expanding-collapsing tests' }
ToTreeElementTest >> testCollapse [
	"The data source size decreases when collapsing a wrapper"

	| wrapper size |
	"get the second node wrapper"
	wrapper := tree dataSource second.
	"expand it, then no event should be dispateched"
	size := tree dataSource size.
	space deferAndSettle: [
		wrapper expand.
		wrapper collapse ].
	self deny: wrapper isExpanded.
	self assert: tree dataSource size equals: size
]

{ #category : #'expanding-collapsing tests' }
ToTreeElementTest >> testCollapseWithDirectCollapsedWrapperChildrenSelected [

	" one selection changed event should be dispateched when a collapsed wrapper
	has selected children "
	| selChangedEvent wrapper |
	selChangedEvent := nil.
	space deferAndSettle: [ tree selecter deselectAll ].
	tree
		addEventHandlerOn: ToListPrimarySelectionChangedEvent
		do: [ :event | selChangedEvent := event ].
	" get the second node wrapper "
	wrapper := tree dataSource second.
	"expand it, then no event should be dispateched"
	space deferAndSettle: [ wrapper expand ].
	" selection of the first expanded wrapper child "
	self assert: tree selecter selectedIndexes equals: {  }.
	selChangedEvent := nil.
	space deferAndSettle: [ tree selecter selectIndex: 3 ].
	self assert: tree selecter selectedIndexes equals: { 3 }.
	self assert: selChangedEvent isNotNil.
	selChangedEvent := nil.
	space deferAndSettle: [ wrapper collapse ].
	self assert: selChangedEvent isNotNil.
	self assert: selChangedEvent selectedIndexes equals: {  }.
	self assert: tree selecter selectedIndexes equals: {  }
]

{ #category : #'expanding-collapsing tests' }
ToTreeElementTest >> testCollapseWithSelectionAfterCollapsedWrapper [
	" no selection changed event should be dispateched "

	| selChangedEvent wrapper size count |
	selChangedEvent := nil.
	space deferAndSettle: [ tree selecter selectIndex: 3 ].
	count := 0.
	tree
		addEventHandlerOn: ToListPrimarySelectionChangedEvent
		do: [ :event |
				count := count + 1.
				selChangedEvent := event ].
	" get the second node wrapper "
	wrapper := tree dataSource second.
	"expand it, then no event should be dispateched"
	size := tree dataSource size.
	space deferAndSettle: [ wrapper expand ].
	self assert: count equals: 1.
	self assert: selChangedEvent isNotNil.
	self assert: tree selecter selectedIndexes equals: { 6 }.
	selChangedEvent := nil.
	space deferAndSettle: [ wrapper collapse ].
	self assert: wrapper isCollapsed.
	self assert: count equals: 2.
	self assert: selChangedEvent isNotNil.
	self assert: tree selecter selectedIndexes equals: { 3 }
]

{ #category : #'expanding-collapsing tests' }
ToTreeElementTest >> testCollapseWithSelectionBeforeCollapsedWrapper [

	" no selection changed event should be dispateched "

	| selChangedEvent wrapper size |
	selChangedEvent := nil.
	space deferAndSettle: [ tree selecter selectIndex: 1 ].
	tree
		addEventHandlerOn: ToListPrimarySelectionChangedEvent
		do: [ :event | selChangedEvent := event ].
	" get the second node wrapper "
	wrapper := tree dataSource second.
	"expand it, then no event should be dispateched"
	size := tree dataSource size.
	space deferAndSettle: [ wrapper expand ].
	self assert: selChangedEvent isNil.
	self assert: tree selecter selectedIndexes equals: { 1 }.
	selChangedEvent := nil.
	space deferAndSettle: [ wrapper collapse ].
	self assert: wrapper isCollapsed.
	self assert: selChangedEvent isNil.
	self assert: tree selecter selectedIndexes equals: { 1 }
]

{ #category : #'expanding-collapsing tests' }
ToTreeElementTest >> testCollapseWithSubSubCollapsedWrapperChildrenSelected [
	" one selection changed event should be dispateched when a collapsed wrapper
	has selected children "

	| selChangedEvent wrapper subWrapper |
	selChangedEvent := nil.
	space deferAndSettle: [ tree selecter deselectAll ].
	tree
		addEventHandlerOn: ToListPrimarySelectionChangedEvent
		do: [ :event | selChangedEvent := event ].
	" get the second node wrapper "
	wrapper := tree dataSource second.
	"expand it, then no event should be dispateched"
	space deferAndSettle: [ wrapper expand ].
	"get the expanded wrapper first child wrapper"
	subWrapper := tree dataSource third.
	self assert: subWrapper parentWrapper equals: wrapper.

	space deferAndSettle: [ subWrapper expand ].
	" selection of the first child wrapper of the subwrapper "
	self assert: tree dataSource fourth parentWrapper equals: subWrapper.
	selChangedEvent := nil.
	space deferAndSettle: [ tree selecter selectIndex: 4 ].
	self assert: selChangedEvent isNotNil.
	self assert: tree selecter selectedIndexes equals: { 4 }.
	selChangedEvent := nil.
	space deferAndSettle: [ wrapper collapse ].
	self assert: selChangedEvent isNotNil.
	self assert: selChangedEvent selectedIndexes equals: {  }.
	self assert: tree selecter selectedIndexes equals: {  }
]

{ #category : #'expanding-collapsing tests' }
ToTreeElementTest >> testExpand [

	" the data source size increases when expanding a wrapper  "
	| wrapper size |
	" get the second node wrapper "
	wrapper := tree dataSource second.
	"expand it, then no event should be dispateched"
	size := tree dataSource size.
	space deferAndSettle: [ wrapper expand ].
	self assert: wrapper isExpanded.
	self assert: tree dataSource size equals: size + 3
]

{ #category : #'expanding-collapsing tests' }
ToTreeElementTest >> testExpandWithEmptySelection [

	| selChangedEvent wrapper size |
	selChangedEvent := nil.
	tree
		addEventHandlerOn: ToListPrimarySelectionChangedEvent
		do: [ :event | selChangedEvent := event ].
	" get the second node wrapper "
	wrapper := tree dataSource second.
	"expand it, then no event should be dispateched"
	size := tree dataSource size.
	space deferAndSettle: [ wrapper expand ].
	self assert: wrapper isExpanded.
	self assert: tree dataSource size equals: size + 3.
	self assert: selChangedEvent isNil
]

{ #category : #'expanding-collapsing tests' }
ToTreeElementTest >> testExpandWithSelectionAfterExpandedWrapper [

	| selChangedEvent wrapper size count |
	selChangedEvent := nil.
	space deferAndSettle: [ tree selecter selectIndex: 3 ].
	count := 0.
	tree
		addEventHandlerOn: ToListPrimarySelectionChangedEvent
		do: [ :event |
				count := count + 1.
				selChangedEvent := event ].
	" get the second node wrapper "
	wrapper := tree dataSource second.
	"expand it, then no event should be dispateched"
	size := tree dataSource size.
	space deferAndSettle: [ wrapper expand ].
	self assert: wrapper isExpanded.
	self assert: tree dataSource size equals: size + 3.
	self assert: count equals: 1.
	self assert: selChangedEvent isNotNil.
	self assert: tree selecter selectedIndexes equals: { 6 }
]

{ #category : #'expanding-collapsing tests' }
ToTreeElementTest >> testExpandWithSelectionBeforeExpandedWrapper [

	| selChangedEvent wrapper size |
	selChangedEvent := nil.
	space deferAndSettle: [ tree selecter selectIndex: 1 ].
	tree
		addEventHandlerOn: ToListPrimarySelectionChangedEvent
		do: [ :event | selChangedEvent := event ].
	" get the second node wrapper "
	wrapper := tree dataSource second.
	"expand it, then no event should be dispateched"
	size := tree dataSource size.
	space deferAndSettle: [ wrapper expand ].
	self assert: wrapper isExpanded.
	self assert: tree dataSource size equals: size + 3.
	self assert: selChangedEvent isNil.
	self assert: tree selecter selectedIndexes equals: { 1 }
]
