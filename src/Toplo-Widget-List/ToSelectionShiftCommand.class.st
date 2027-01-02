Class {
	#name : #ToSelectionShiftCommand,
	#superclass : #ToSelectionCommand,
	#instVars : [
		'fromIndex',
		'itemCount'
	],
	#category : #'Toplo-Widget-List-Command'
}

{ #category : #application }
ToSelectionShiftCommand >> afterItemChange: anItemChangeCommand [

	^ ToSelectionItemChangesCommand new
		  addCommand: self;
		  addCommand: anItemChangeCommand;
		  yourself
]

{ #category : #'private - hook' }
ToSelectionShiftCommand >> applyWithOperator: anOperator [

	anOperator selectionModelShiftCommand: self.
	super applyWithOperator: anOperator
]

{ #category : #accessing }
ToSelectionShiftCommand >> fromIndex [

	^ fromIndex
]

{ #category : #accessing }
ToSelectionShiftCommand >> fromIndex: anIndex [

	fromIndex := anIndex
]

{ #category : #accessing }
ToSelectionShiftCommand >> indexes [ 

	^ {  }
]

{ #category : #testing }
ToSelectionShiftCommand >> isItemChange [

	^ true
]

{ #category : #accessing }
ToSelectionShiftCommand >> itemCount [

	^ itemCount
]

{ #category : #accessing }
ToSelectionShiftCommand >> itemCount: anInteger [

	itemCount := anInteger
]

{ #category : #accessing }
ToSelectionShiftCommand >> newIndexOf: anIndex [
	"Answer where the item that was at anIndex is now, or nil if it is gone."

	| newIndex |
	anIndex < fromIndex ifTrue: [ ^ anIndex ].
	newIndex := anIndex + itemCount.
	^ newIndex >= fromIndex ifTrue: [ newIndex ]
]

{ #category : #application }
ToSelectionShiftCommand >> onAppliedOn: aCommandApplier [

	aCommandApplier onSelectionShiftCommandApplied: self
]
