"
I keep the same items selected when their order changes, for example after a sort.

My `newIndexes` holds the new index of each item, in the former order of the items.
I read the selection when I am applied, because the changes of the items made before me in the same frame are also waiting.
"
Class {
	#name : #ToSelectionMoveCommand,
	#superclass : #ToIndexesSelectionCommand,
	#instVars : [
		'newIndexes'
	],
	#category : #'Toplo-Widget-List-Command'
}

{ #category : #'private - hook' }
ToSelectionMoveCommand >> applicationResquestIn: aSelecter [
	"The former changes of the items are only applied to the selection now."

	self indexes: (aSelecter selectedIndexes
		 select: [ :index | index <= newIndexes size ]
		 thenCollect: [ :index | newIndexes at: index ]).
	super applicationResquestIn: aSelecter
]

{ #category : #initialization }
ToSelectionMoveCommand >> initialize [

	super initialize.
	indexes := #(  ).
	operation := ToAddSelectionOperation new
		             deselectAllBefore: true;
		             yourself
]

{ #category : #accessing }
ToSelectionMoveCommand >> newIndexes: anArray [

	newIndexes := anArray
]

{ #category : #application }
ToSelectionMoveCommand >> onAppliedOn: aCommandApplier [

	aCommandApplier onSelectionMoveCommandApplied: self
]
