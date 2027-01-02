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

{ #category : #application }
ToSelectionMoveCommand >> afterItemChange: anItemChangeCommand [

	^ ToSelectionItemChangesCommand new
		  addCommand: self;
		  addCommand: anItemChangeCommand;
		  yourself
]

{ #category : #'private - hook' }
ToSelectionMoveCommand >> applyWithOperator: anOperator [
	"The former changes of the items are only applied to the selection now."

	self indexes: (selectionModel selectedIndexes
		 collect: [ :index | self newIndexOf: index ]
		 thenReject: [ :index | index isNil ]).
	super applyWithOperator: anOperator
]

{ #category : #initialization }
ToSelectionMoveCommand >> initialize [

	super initialize.
	indexes := #(  ).
	operation := ToAddSelectionOperation new
		             deselectAllBefore: true;
		             yourself
]

{ #category : #testing }
ToSelectionMoveCommand >> isItemChange [

	^ true
]

{ #category : #accessing }
ToSelectionMoveCommand >> newIndexOf: anIndex [
	"Answer where the item that was at anIndex is now, or nil if it is gone."

	^ newIndexes at: anIndex ifAbsent: [ nil ]
]

{ #category : #accessing }
ToSelectionMoveCommand >> newIndexes: anArray [

	newIndexes := anArray
]

{ #category : #application }
ToSelectionMoveCommand >> onAppliedOn: aCommandApplier [

	aCommandApplier onSelectionMoveCommandApplied: self
]
