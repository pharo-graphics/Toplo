Class {
	#name : #ToSelectionAddRemoveCommand,
	#superclass : #ToSelectionCommand,
	#instVars : [
		'operation'
	],
	#category : #'Toplo-Widget-List-Command'
}

{ #category : #application }
ToSelectionAddRemoveCommand >> afterItemChange: anItemChangeCommand [

	^ self withIndexes: (self indexes
		   collect: [ :index | anItemChangeCommand newIndexOf: index ]
		   thenReject: [ :index | index isNil ])
]

{ #category : #accessing }
ToSelectionAddRemoveCommand >> indexes [

	^ self subclassResponsibility 
]

{ #category : #accessing }
ToSelectionAddRemoveCommand >> operation [

	^ operation
]

{ #category : #accessing }
ToSelectionAddRemoveCommand >> operation: aSelectionOperation [

	operation := aSelectionOperation
]

{ #category : #private }
ToSelectionAddRemoveCommand >> withIndexes: someIndexes [
	"Answer a command that does the same as me on someIndexes."

	^ ToIndexesSelectionCommand new
		  indexes: someIndexes;
		  operation: operation;
		  selectionModel: selectionModel;
		  yourself
]

{ #category : #application }
ToSelectionAddRemoveCommand >> withoutIndexesBeyond: anItemCount [
	"Only additions are concerned, removals beyond anItemCount are harmless"

	(operation isAdd and: [ self indexes anySatisfy: [ :index | index > anItemCount ] ]) ifFalse: [ ^ self ].
	^ self withIndexes: (self indexes select: [ :index | index <= anItemCount ])
]
