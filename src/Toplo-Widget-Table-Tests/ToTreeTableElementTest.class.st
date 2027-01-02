Class {
	#name : #ToTreeTableElementTest,
	#superclass : #ToParameterizedHostTest,
	#instVars : [
		'tree'
	],
	#category : #'Toplo-Widget-Table-Tests'
}

{ #category : #private }
ToTreeTableElementTest >> requestSortOf: aColumn [

	aColumn nextSort.
	space deferAndSettle: [ tree dispatchEvent: (ToTableColumnSortRequestEvent column: aColumn) ]
]

{ #category : #running }
ToTreeTableElementTest >> setUp [

	super setUp.
	tree := ToTreeTableElement new.
	tree columns: {
			(ToTableColumn new
				 title: 'Name';
				 key: 'yourself';
				 dataIndex: #yourself;
				 yourself). }.
	tree nodeManager childrenGetter: [ :dataItem |
			Array streamContents: [ :stream |
				dataItem do: [ :c | stream nextPut: c asSymbol ] ] ].
	space deferAndSettle: [
		tree dataAccessor addAll: { #AAA. #BBB. #CCC }.
		space root addChild: tree ]
]

{ #category : #'expanding-collapsing tests' }
ToTreeTableElementTest >> testCollapse [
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
ToTreeTableElementTest >> testCollapseWithSelectionBeforeCollapsedWrapper [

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
ToTreeTableElementTest >> testExpand [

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
ToTreeTableElementTest >> testExpandWithEmptySelection [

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
ToTreeTableElementTest >> testExpandWithSelectionBeforeExpandedWrapper [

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

{ #category : #tests }
ToTreeTableElementTest >> testRecordCellsWidthKeepsTheIndentOfTheRows [
	"The first cell of a row starts after the indent of the row, and ends with the first column."

	| headerCell childCells |
	space deferAndSettle: [
		tree columns: {
			(ToTableColumn new
				 title: 'Name';
				 key: 'name';
				 dataIndex: #yourself;
				 yourself).
			(ToTableColumn new
				 title: 'Size';
				 key: 'size';
				 dataIndex: #size;
				 yourself) }.
		tree dataSource second expand ].
	space deferAndSettle: [ tree recordCellsWidth ].
	headerCell := tree header cellContainerAt: 1.
	childCells := (tree list nodes detect: [ :node | node holder dataItem = #B ]) cellContainers.
	self assert: (childCells first bounds inParent: tree) right equals: (headerCell bounds inParent: tree) right
]

{ #category : #tests }
ToTreeTableElementTest >> testSortKeepsTheSelectionOfEqualItems [
	"The items #A and #B have an equal child."

	| column selectedPath |
	space deferAndSettle: [
		tree nodeManager childrenGetter: [ :dataItem | dataItem = #child ifTrue: [ #(  ) ] ifFalse: [ #( child ) ] ].
		tree dataAccessor
			removeAll;
			addAll: #( B A ) ].
	space deferAndSettle: [ tree list expandRoots ].
	selectedPath := [ (tree dataSource pathOfIndex: tree selecter selectedIndex) asArray ].
	space deferAndSettle: [ tree selecter selectOnlyIndex: 2 ].
	self assert: selectedPath value equals: #( 1 1 ).
	column := tree columns first
		          sorterBlock: #yourself ascending;
		          sortOrder: #ascending;
		          yourself.
	space deferAndSettle: [ tree dispatchEvent: (ToTableColumnSortRequestEvent column: column) ].
	self assert: tree dataSource first dataItem equals: #A.
	self assert: selectedPath value equals: #( 2 1 ).

	space deferAndSettle: [ tree list sort: #yourself ascending ].
	self assert: selectedPath value equals: #( 2 1 )
]

{ #category : #tests }
ToTreeTableElementTest >> testThirdSortRequestGivesTheFirstOrderBack [

	| column |
	column := tree columns first
		          sorterBlock: #yourself ascending;
		          yourself.
	space deferAndSettle: [
		tree dataAccessor
			removeAll;
			addAll: #( BBB CCC AAA ).
		tree dataSource first expand ].
	self requestSortOf: column.
	self assert: tree dataAccessor asArray equals: #( AAA BBB B B B CCC ).
	self requestSortOf: column.
	self requestSortOf: column.
	self assert: tree dataAccessor asArray equals: #( BBB B B B CCC AAA )
]
