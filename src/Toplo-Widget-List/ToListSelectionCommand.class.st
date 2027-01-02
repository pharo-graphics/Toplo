Class {
	#name : #ToListSelectionCommand,
	#superclass : #ToListDataSourceCommand,
	#instVars : [
		'applier',
		'selectionCommand'
	],
	#category : #'Toplo-Widget-List-InnerList'
}

{ #category : #application }
ToListSelectionCommand >> afterItemChange: anItemChangeCommand [

	selectionCommand := selectionCommand afterItemChange: anItemChangeCommand
]

{ #category : #accessing }
ToListSelectionCommand >> applier: aCommandApplier [

	applier := aCommandApplier
]

{ #category : #application }
ToListSelectionCommand >> applyIn: aListElement [
	"The items can also be replaced by fewer ones, and nothing says then where the former ones are."

	applier applyCommand: (selectionCommand withoutIndexesBeyond: applier itemCount)
]

{ #category : #accessing }
ToListSelectionCommand >> command: aSelectionCommand [

	selectionCommand := aSelectionCommand 
]

{ #category : #testing }
ToListSelectionCommand >> isItemChange [

	^ selectionCommand isItemChange
]

{ #category : #testing }
ToListSelectionCommand >> isSelectionCommandOf: aCommandApplier [

	^ applier == aCommandApplier
]

{ #category : #commands }
ToListSelectionCommand >> offsetPositionsIn: aListElement [

	self applyIn: aListElement
]

{ #category : #application }
ToListSelectionCommand >> waitIn: waitingCommands [
	"The selections that wait were asked before this change of the items. So they follow the items to their new indexes, and the changes are applied first, all at once.
	Like this, a selection never announces the index of an item that is gone."

	| commandsOfApplier |
	self isItemChange ifFalse: [ ^ super waitIn: waitingCommands ].
	commandsOfApplier := waitingCommands select: [ :command | command isSelectionCommandOf: applier ].
	commandsOfApplier do: [ :command | command afterItemChange: selectionCommand ].
	(commandsOfApplier isNotEmpty and: [ commandsOfApplier first isItemChange ]) ifFalse: [ waitingCommands addFirst: self ]
]
