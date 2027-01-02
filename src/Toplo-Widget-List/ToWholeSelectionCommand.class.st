Class {
	#name : #ToWholeSelectionCommand,
	#superclass : #ToSelectionAddRemoveCommand,
	#instVars : [
		'itemCountWhenAdded'
	],
	#category : #'Toplo-Widget-List-Command'
}

{ #category : #'instance creation' }
ToWholeSelectionCommand class >> add [

	^ self new
		  operation: ToAddSelectionOperation new;
		  yourself
]

{ #category : #'instance creation' }
ToWholeSelectionCommand class >> remove [

	^ self new
		  operation: ToRemoveSelectionOperation new;
		  yourself
]

{ #category : #'private - adding' }
ToWholeSelectionCommand >> addedIn: aCommandApplier [

	super addedIn: aCommandApplier.
	itemCountWhenAdded := selectionModel itemCount
]

{ #category : #application }
ToWholeSelectionCommand >> afterItemChange: anItemChangeCommand [
	"The items added after me are not concerned by my selection. There is nothing to do for a deselection, because they are not selected."

	operation isAdd ifFalse: [ ^ self ].
	^ (self withIndexes: (1 to: itemCountWhenAdded)) afterItemChange: anItemChangeCommand
]

{ #category : #'private - hook' }
ToWholeSelectionCommand >> applyWithOperator: anOperator [

	self operation applyWholeSelection: self on: anOperator.
	super applyWithOperator: anOperator
]

{ #category : #accessing }
ToWholeSelectionCommand >> indexes [ 

	^ 1 to: selectionModel itemCount
]

{ #category : #application }
ToWholeSelectionCommand >> withoutIndexesBeyond: anItemCount [
	"I always apply to the current whole list"

	^ self
]
