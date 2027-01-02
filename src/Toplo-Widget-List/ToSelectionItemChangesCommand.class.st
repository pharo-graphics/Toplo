"
I keep the same items selected after several changes of the items made in the same frame, such as removals and sorts.
My commands follow the changes one by one, and only the result is announced, because the indexes in between can be greater than the number of items that are left.
"
Class {
	#name : #ToSelectionItemChangesCommand,
	#superclass : #ToListElementCompositeCommand,
	#category : #'Toplo-Widget-List-Command'
}

{ #category : #application }
ToSelectionItemChangesCommand >> afterItemChange: anItemChangeCommand [

	self addCommand: anItemChangeCommand
]

{ #category : #accessing }
ToSelectionItemChangesCommand >> indexes [
	"My commands hold the indexes of the steps, which may not exist any more."

	^ self selectionModel selectedIndexes
]

{ #category : #testing }
ToSelectionItemChangesCommand >> isItemChange [

	^ true
]

{ #category : #application }
ToSelectionItemChangesCommand >> onAppliedOn: aCommandApplier [

	aCommandApplier onSelectionMoveCommandApplied: self
]

{ #category : #accessing }
ToSelectionItemChangesCommand >> selectionModel [

	^ commands first selectionModel
]
