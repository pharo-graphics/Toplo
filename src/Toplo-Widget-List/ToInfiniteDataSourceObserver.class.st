Class {
	#name : #ToInfiniteDataSourceObserver,
	#superclass : #BlInfiniteElementDataSourceObserver,
	#category : #'Toplo-Widget-List-InnerList-Infinite'
}

{ #category : #'event handling' }
ToInfiniteDataSourceObserver >> infiniteDataSourceChanged: anEvent [ 

	| listElement |
	super infiniteDataSourceChanged: anEvent.
	listElement := infiniteElement listElement.
	"listElement requestUpdateAllSelections"

]

{ #category : #'event handling' }
ToInfiniteDataSourceObserver >> infiniteDataSourceItemRangeChanged: anEvent [

	super infiniteDataSourceItemRangeChanged: anEvent
]

{ #category : #'event handling' }
ToInfiniteDataSourceObserver >> infiniteDataSourceItemRangeInserted: anEvent [

	super infiniteDataSourceItemRangeInserted: anEvent.
	self shiftSelection: anEvent itemCount from: anEvent position
]

{ #category : #'event handling' }
ToInfiniteDataSourceObserver >> infiniteDataSourceItemRangeRemoved: anEvent [

	super infiniteDataSourceItemRangeRemoved: anEvent.

	" update the secondary selection because it can be on the removed nodes "
	infiniteElement listElement secondarySelecter deselectIndex: anEvent position to: anEvent position + anEvent itemCount - 1.
	self shiftSelection: anEvent itemCount negated from: anEvent position
]

{ #category : #'event handling' }
ToInfiniteDataSourceObserver >> infiniteDataSourceItemsFilteredEvent: anEvent [

	self assertNotInLayoutOrScroll.
	
	infiniteElement dataSourceManager
		onItemsFiltered: anEvent position
		itemCount: anEvent itemCount.

	self triggerUpdateProcessor
]

{ #category : #'event handling' }
ToInfiniteDataSourceObserver >> listDataSourceItemsSievedEvent: anEvent [
	self assertNotInLayoutOrScroll.
	
	infiniteElement dataSourceManager
		onItemsSieved: anEvent position
		itemCount: anEvent itemCount
		with: anEvent sieve.

	self triggerUpdateProcessor
]

{ #category : #private }
ToInfiniteDataSourceObserver >> shiftSelection: anInteger from: aPosition [
	"The shift is queued as soon as the items change, and not during the next layout. So it applies before a selection made after the change."

	infiniteElement listElement selecter shiftSelection: anInteger from: aPosition
]
