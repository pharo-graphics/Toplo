"
My class hierarchy models all the basic actions that can be made on a selection. 

"
Class {
	#name : #ToElementBasicCommand,
	#superclass : #Object,
	#category : #'Toplo-Widget-List-Command'
}

{ #category : #'private - adding' }
ToElementBasicCommand >> addedIn: aCommandApplier [
]

{ #category : #application }
ToElementBasicCommand >> afterItemChange: anItemChangeCommand [
	"The items change while I wait to be applied. Answer the command to apply instead of me, so that I concern the same items."

	^ self
]

{ #category : #application }
ToElementBasicCommand >> applicationResquestIn: aCommandApplier [

	aCommandApplier applyBasicCommand: self
]

{ #category : #'private - hook' }
ToElementBasicCommand >> applyWithOperator: anOperator [

	" ask the operator passed as argument to actually apply the command. "
]

{ #category : #testing }
ToElementBasicCommand >> isComposite [ 

	^ false
]

{ #category : #testing }
ToElementBasicCommand >> isItemChange [
	"Answer true if I keep the same items selected after a change of the items, false if I change which items are selected."

	^ false
]

{ #category : #application }
ToElementBasicCommand >> onAppliedOn: aCommandApplier [

	aCommandApplier onBasicCommandApplied: self
]

{ #category : #application }
ToElementBasicCommand >> withoutIndexesBeyond: anItemCount [
	"Answer the command to apply instead of me when only anItemCount items exist."

	^ self
]
