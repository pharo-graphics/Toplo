Class {
	#name : #ToTableHeaderCellContainer,
	#superclass : #ToTableCellContainer,
	#instVars : [
		'state',
		'sorterContainer'
	],
	#category : #'Toplo-Widget-Table-Header'
}

{ #category : #initialization }
ToTableHeaderCellContainer >> initializeWithColumn: aColumn [

	super initializeWithColumn: aColumn.
	state := ToTableColumnState new.
	state initializeWithColumn: aColumn.
	column width
		ifNotNil: [ :w | self width: w ]
		ifNil: [ self hMatchParent ].
	column buildHeaderCellInContainer: self inTableElement: parentTable.
	column sorterBlock ifNotNil: [
		sorterContainer := self newSorterContainer.
		self ensureEndContainer.
		self endContainer addChild: sorterContainer.
		self updateSorterContainer.
		self clickAction: [ self sort ] ]
]

{ #category : #skin }
ToTableHeaderCellContainer >> installRawStyle [

	super installRawStyle.
	self
		addTokenNamed: #'font-weight-attribute'
		withValue: BlFontWeightAttribute bold
]

{ #category : #updating }
ToTableHeaderCellContainer >> makeRoomForTheArrow [
	"A title that is whole must stay whole next to the arrow, so I widen my column by what is missing. The columns without a width of their own share the room left, except those that the user resized."

	| arrowWidth missingWidth |
	state width ifNil: [ ^ self ].
	self cell measureSafely: BlExtentMeasurementSpec unspecified.
	arrowWidth := self valueOfTokenNamed: #'iconic-arrow-breadth'.
	missingWidth := self cell measuredWidth + arrowWidth - self cell width.
	(missingWidth between: 1 and: arrowWidth) ifFalse: [ ^ self ].
	self updateWidthWith: self width + missingWidth.
	parentTable header cellContainers do: [ :container | (container column width isNil and: [ container state startDragWidth isNil ]) ifTrue: [ container hMatchParent ] ].
	parentTable header whenLayoutedDoOnce: [
		parentTable
			recordCellsWidth;
			requestDividersUpdate ]
]

{ #category : #'t - triplet container - instance creation' }
ToTableHeaderCellContainer >> newMiddleContainer [ 

	^ column headerCellFactory value
]

{ #category : #initialization }
ToTableHeaderCellContainer >> newSorterContainer [

	^ ToElement new
		  id: #sorterContainer;
		  layout: BlLinearLayout horizontal;
		  fitContent;
		  constraintsDo: [ :layoutConstraints | layoutConstraints linear vertical alignCenter ];
		  yourself
]

{ #category : #sorting }
ToTableHeaderCellContainer >> sort [
	"Give the next order to my column and ask the table to sort its items."

	column isSorted ifFalse: [ self makeRoomForTheArrow ].
	column nextSort.
	self updateSorterContainer.
	parentTable dispatchEvent: (ToTableColumnSortRequestEvent column: column)
]

{ #category : #accessing }
ToTableHeaderCellContainer >> state [

	^ state
]

{ #category : #updating }
ToTableHeaderCellContainer >> updateSorterContainer [

	sorterContainer removeChildren.
	column sorterContainerBuilder cull: sorterContainer cull: column cull: parentTable
]

{ #category : #updating }
ToTableHeaderCellContainer >> updateWidthWith: aNumber [

	super updateWidthWith: aNumber.
	state width: aNumber
]
