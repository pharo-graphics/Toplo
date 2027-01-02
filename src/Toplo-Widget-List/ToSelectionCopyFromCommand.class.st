Class {
	#name : #ToSelectionCopyFromCommand,
	#superclass : #ToSelectionCommand,
	#instVars : [
		'sourceSelectionModel'
	],
	#category : #'Toplo-Widget-List-Command'
}

{ #category : #application }
ToSelectionCopyFromCommand >> afterItemChange: anItemChangeCommand [
	"The selection to copy belongs to somebody else, so I change a copy of it."

	sourceSelectionModel := sourceSelectionModel copy.
	sourceSelectionModel followItemChange: anItemChangeCommand
]

{ #category : #'private - hook' }
ToSelectionCopyFromCommand >> applyWithOperator: anOperator [

	anOperator selectionModelCopyFromCommand: self.
	super applyWithOperator: anOperator 
]

{ #category : #accessing }
ToSelectionCopyFromCommand >> indexes [ 

	^ 1 to: sourceSelectionModel itemCount
]

{ #category : #application }
ToSelectionCopyFromCommand >> onAppliedOn: aCommandApplier [

	aCommandApplier onSelectionCopyCommandApplied: self
]

{ #category : #accessing }
ToSelectionCopyFromCommand >> sourceSelectionModel [

	^ sourceSelectionModel
]

{ #category : #accessing }
ToSelectionCopyFromCommand >> sourceSelectionModel: aSelectionModel [

	sourceSelectionModel := aSelectionModel
]
