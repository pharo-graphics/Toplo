"
A ToTableElementTest is a test class for testing the behavior of ToTableElement
"
Class {
	#name : #ToTableElementTest,
	#superclass : #ToParameterizedHostTest,
	#instVars : [
		'table'
	],
	#category : #'Toplo-Widget-Table-Tests'
}

{ #category : #private }
ToTableElementTest >> requestSortOf: aColumn [

	aColumn nextSort.
	space deferAndSettle: [ table dispatchEvent: (ToTableColumnSortRequestEvent column: aColumn) ]
]

{ #category : #running }
ToTableElementTest >> setUp [

	super setUp.
	table := ToTableElement new.
	table columns: {
			(ToTableColumn new
				 title: 'Name';
				 key: 'name';
				 dataIndex: 'name';
				 yourself).
			(ToTableColumn new
				 title: 'Number of methods';
				 key: 'methods';
				 dataIndex: 'numberOfMethods';
				 yourself) }.
	table dataAccessor addAll:
		(Smalltalk globals allClasses copyFrom: 1 to: 3).

	space deferAndSettle: [ space root addChild: table ]
]

{ #category : #private }
ToTableElementTest >> showSortableItems: aCollection inColumnOfWidth: aNumber [

	| column |
	column := ToTableColumn new
		          title: 'Name';
		          dataIndex: #yourself;
		          sorterBlock: #yourself ascending;
		          width: aNumber;
		          yourself.
	space deferAndSettle: [
		table dataAccessor
			removeAll;
			addAll: aCollection.
		table columns: {
			column.
			(ToTableColumn new
				 title: 'Class';
				 dataIndex: #class;
				 yourself) } ].
	^ table header cellContainerAt: 1
]

{ #category : #running }
ToTableElementTest >> testAddColumn [

	| rows |
	space deferAndSettle: [
		table columns: {
			(ToTableColumn new
				 title: 'Name 2';
				 key: 'name';
				 dataIndex: 'name';
				 yourself).
			(ToTableColumn new
				 title: 'Number of methods 2';
				 key: 'methods';
				 dataIndex: 'numberOfMethods';
				 yourself).
			(ToTableColumn new
				 title: 'Number of variables 2';
				 key: 'variables';
				 dataIndex: 'numberOfVariables';
				 yourself) } ].
	self
		assert: table header nodeContainer middleContainer children size
		equals: 3.

	rows := table selectChildrenWithId: #row.
	self assert: rows isNotEmpty.
	rows do: [ :row | self assert: row children size equals: 3 ]
]

{ #category : #running }
ToTableElementTest >> testAddElementInData [

	self assert: (table selectChildrenWithId: #row) size equals: 3.

	space deferAndSettle: [
		table dataAccessor addAll: { Number. Float. Integer } ].
	self assert: (table selectChildrenWithId: #row) size equals: 6
]

{ #category : #tests }
ToTableElementTest >> testClickOnAButtonOfATitleDoesNotSort [

	| container button isButtonClicked |
	isButtonClicked := false.
	container := self showSortableItems: #( b c a ) inColumnOfWidth: 200.
	button := ToButton new
		          labelText: 'Filter';
		          clickAction: [ isButtonClicked := true ];
		          yourself.
	space deferAndSettle: [ container cell addChild: button ].
	button eventSimulator click.
	self assert: isButtonClicked.
	self assert: table dataAccessor asArray equals: #( b c a )
]

{ #category : #tests }
ToTableElementTest >> testClickOnATitleSortsItsColumn [
	"The clicks alternate between the title and its arrow, because two quick clicks at one place are a double click."

	| container arrows |
	container := self showSortableItems: #( b c a ) inColumnOfWidth: 200.
	arrows := [ container endContainer firstChild children asArray ].
	self assertEmpty: arrows value.
	container cell firstChild eventSimulator click.
	self assert: table dataAccessor asArray equals: #( a b c ).
	self assert: arrows value first isUp.
	arrows value first eventSimulator click.
	self assert: table dataAccessor asArray equals: #( c b a ).
	self assert: arrows value first isDown.
	container cell firstChild eventSimulator click.
	self assert: table dataAccessor asArray equals: #( b c a ).
	self assertEmpty: arrows value
]

{ #category : #tests }
ToTableElementTest >> testClickOnATitleWithoutSorterDoesNotSort [

	self showSortableItems: #( b c a ) inColumnOfWidth: 200.
	(table header cellContainerAt: 2) cell firstChild eventSimulator click.
	self assert: table dataAccessor asArray equals: #( b c a )
]

{ #category : #tests }
ToTableElementTest >> testDynamicAdditionPreservesColumnWidths [

	| tabPane table1 table2 tab2 |
	table1 := ToTableElement new.
	table1 columns: {
		(ToTableColumn new
			 title: 'Col 1';
			 yourself).
		(ToTableColumn new
			 title: 'Col 2';
			 yourself) }.
	table1 matchParent.

	table2 := ToTableElement new.
	table2 columns: {
		(ToTableColumn new
			 title: 'Col 1';
			 yourself).
		(ToTableColumn new
			 title: 'Col 2';
			 yourself) }.
	table2 matchParent.

	tabPane := ToTabPaneElement new.
	tabPane vertical: true.
	tabPane matchParent.
	tabPane itemBuilder: [ :button :data :holder |
		button label: (ToLabel text: data).
		button paneBuilder: [ :pane |
			data = 'Tab 1' ifTrue: [ pane addChild: table1 ].
			data = 'Tab 2' ifTrue: [ pane addChild: table2 ] ] ].
	tabPane addTabItemData: 'Tab 1'.
	tabPane addTabItemData: 'Tab 2'.

	space deferAndSettle: [ space root addChild: tabPane ].
	tab2 := tabPane dataSource second.
	tab2 eventSimulator click.
	space settle.

	self assert: table2 header cellContainers first width > 0.
	self assert: table2 header cellContainers second width > 0
]

{ #category : #tests }
ToTableElementTest >> testEnableTypeAheadForwardsToList [

	self deny: table list isTypeAheadEnabled.
	table enableTypeAhead.
	self assert: table list isTypeAheadEnabled.
	table disableTypeAhead.
	self deny: table list isTypeAheadEnabled
]

{ #category : #tests }
ToTableElementTest >> testHasTheEdgesOfAList [
	"The headers are inside of the border, so the table has it and not its list of rows."

	| listElement |
	listElement := ToListElement new.
	space deferAndSettle: [ space root addChild: listElement ].
	self assert: table border equals: listElement border.
	self assert: table geometry cornerRadii equals: listElement geometry cornerRadii.
	self assert: table list border equals: BlBorder empty
]

{ #category : #tests }
ToTableElementTest >> testHeaderCheckboxOfADisabledTableKeepsTheSelection [

	space deferAndSettle: [
		table list selecter multiple: true.
		table useCheckbox: true.
		table list selecter selectOnlyIndex: 2 ].
	space deferAndSettle: [ table disable ].

	table header nodeContainer startContainer firstChild eventSimulator click.
	self assert: table list selectionModel selectedIndexes equals: { 2 }
]

{ #category : #running }
ToTableElementTest >> testNumberOfColumn [

	| rows |
	self assert: table header nodeContainer middleContainer children size equals: 2.
	rows := table selectChildrenWithId: #row.
	self assert: rows isNotEmpty.
	rows do: [ :row | self assert: row children size equals: 2 ]
]

{ #category : #tests }
ToTableElementTest >> testResizingASortableColumnDoesNotSort [

	| container |
	container := self showSortableItems: #( b c a ) inColumnOfWidth: 200.
	(table childWithId: #columnDivider) eventSimulator dragBy: 50 @ 0.
	self assert: container width equals: 250.
	self assert: table dataAccessor asArray equals: #( b c a )
]

{ #category : #tests }
ToTableElementTest >> testShowsItsFocusOnItsBorder [

	space deferAndSettle: [ table list requestFocus ].
	self assert: table border paint color equals: (table valueOfTokenNamed: #'color-primary').
	self assert: table list border equals: BlBorder empty.
	space deferAndSettle: [ table list loseFocus ].
	self assert: table border paint color equals: (table valueOfTokenNamed: #'color-border')
]

{ #category : #tests }
ToTableElementTest >> testSortDoesNotPushTheLastColumnOutOfTheTable [
	"The column without a width of its own gives the room that the arrow takes."

	| container rightEdge |
	space deferAndSettle: [
		table columns: {
			(ToTableColumn new
				 title: 'Class';
				 dataIndex: #class;
				 yourself).
			(ToTableColumn new
				 title: 'Name';
				 dataIndex: #yourself;
				 sorterBlock: #yourself ascending;
				 width: 50;
				 yourself) } ].
	"A table that opens with its columns does the same"
	space deferAndSettle: [ table recordCellsWidth ].
	container := table header cellContainerAt: 2.
	rightEdge := container boundsInSpace right.
	container cell firstChild eventSimulator click.
	self assert: container width > 50.
	self assert: container boundsInSpace right equals: rightEdge
]

{ #category : #tests }
ToTableElementTest >> testSortRequestFollowsTheOrderOfTheColumn [

	| column shownNames |
	column := table columns first
		          sorterBlock: #name ascending;
		          yourself.
	shownNames := [ table list dataSource asArray collect: [ :class | class name ] ].
	column nextSort.
	space deferAndSettle: [ table dispatchEvent: (ToTableColumnSortRequestEvent column: column) ].
	self assert: shownNames value equals: shownNames value sorted.
	column nextSort.
	space deferAndSettle: [ table dispatchEvent: (ToTableColumnSortRequestEvent column: column) ].
	self assert: shownNames value equals: shownNames value sorted reversed
]

{ #category : #tests }
ToTableElementTest >> testSortRequestOfASecondColumnSortsByThisColumnFirst [

	| keyColumn valueColumn |
	space deferAndSettle: [
		table dataAccessor
			removeAll;
			addAll: {
				(2 -> 1).
				(1 -> 2).
				(1 -> 1) } ].
	keyColumn := table columns first
		             sorterBlock: #key ascending;
		             yourself.
	valueColumn := table columns second
		               sorterBlock: #value ascending;
		               yourself.
	self requestSortOf: valueColumn.
	self requestSortOf: keyColumn.
	self assert: table dataAccessor asArray equals: {
		(1 -> 1).
		(1 -> 2).
		(2 -> 1) }.
	self requestSortOf: valueColumn.
	self requestSortOf: valueColumn.
	self assert: table dataAccessor asArray equals: {
		(1 -> 2).
		(1 -> 1).
		(2 -> 1) }
]

{ #category : #tests }
ToTableElementTest >> testStopUsingCheckboxesNeverUsed [

	table useCheckbox: false.
	self deny: table list useCheckbox
]

{ #category : #tests }
ToTableElementTest >> testThirdSortRequestGivesTheFirstOrderBack [

	| column |
	space deferAndSettle: [
		table dataAccessor
			removeAll;
			addAll: #( b c a b ) ].
	column := table columns first
		          sorterBlock: #yourself ascending;
		          yourself.
	self requestSortOf: column.
	self assert: table dataAccessor asArray equals: #( a b b c ).
	self requestSortOf: column.
	self assert: table dataAccessor asArray equals: #( c b b a ).
	space deferAndSettle: [
		table dataAccessor
			remove: #c;
			add: #d ].
	self requestSortOf: column.
	self assert: table dataAccessor asArray equals: #( b a b d )
]

{ #category : #tests }
ToTableElementTest >> testTitleStaysWholeNextToTheArrowOfTheSort [

	| container titleWidth |
	container := self showSortableItems: #( b c a ) inColumnOfWidth: 200.
	titleWidth := container cell firstChild width.
	container := self showSortableItems: #( b c a ) inColumnOfWidth: titleWidth + container padding width.
	self assert: container cell width equals: titleWidth.
	container cell firstChild eventSimulator click.
	self assert: container cell width equals: titleWidth.
	self assert: table list nodes first cellContainers first width equals: container width
]
