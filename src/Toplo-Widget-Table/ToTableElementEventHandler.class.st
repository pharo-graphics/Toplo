"
I sort the items of a table when a click on the header of a column asks for it.

While a column is sorted, my `unsortedItems` keeps the items in their order before the sort, to give this order back when no column is sorted anymore.
"
Class {
	#name : #ToTableElementEventHandler,
	#superclass : #BlCustomEventHandler,
	#instVars : [
		'unsortedItems'
	],
	#category : #'Toplo-Widget-Table-Core'
}

{ #category : #'event handling' }
ToTableElementEventHandler >> addedToSpaceEvent: anEvent [

	| table |
	table := anEvent currentTarget.
	table header whenLayoutedDoOnce: [ table recordCellsWidth ]
]

{ #category : #'api - accessing' }
ToTableElementEventHandler >> eventsToHandle [

	^ { ToAddedToSpaceEvent. ToTableColumnSortRequestEvent }
]

{ #category : #initialization }
ToTableElementEventHandler >> initialize [

	super initialize.
	unsortedItems := #(  )
]

{ #category : #'event handling' }
ToTableElementEventHandler >> restoreUnsortedOrderIn: aDataSource [
	"The items added since the last sort go to the end."

	| remainingItems |
	remainingItems := IdentityBag withAll: aDataSource itemsToSort.
	aDataSource reorder: (unsortedItems , aDataSource itemsToSort select: [ :item |
		 (remainingItems includes: item) and: [
			 remainingItems remove: item.
			 true ] ])
]

{ #category : #'event handling' }
ToTableElementEventHandler >> tableColumnSortRequestEvent: anEvent [
	"The column of the event is the main order. The other sorted columns only order the items that are equal for it."

	| table sortedColumns |
	table := anEvent currentTarget.
	sortedColumns := table columns select: [ :column | column isSorted ].
	(sortedColumns includes: anEvent column) ifTrue: [ sortedColumns := (sortedColumns copyWithout: anEvent column) copyWith: anEvent column ].
	table updateSelectionAfter: [
		self restoreUnsortedOrderIn: table list dataSource.
		unsortedItems := sortedColumns
			                 ifEmpty: [ #(  ) ]
			                 ifNotEmpty: [ table list dataSource itemsToSort ].
		sortedColumns do: [ :column | table dataAccessor sort: column sortFunction ] ]
]
