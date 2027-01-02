Class {
	#name : #ToListDataSourceCommand,
	#superclass : #Object,
	#instVars : [
		'positionStart',
		'itemCount'
	],
	#category : #'Toplo-Widget-List-InnerList'
}

{ #category : #application }
ToListDataSourceCommand >> applyIn: aFiniteListElement [

	self subclassResponsibility 
]

{ #category : #commands }
ToListDataSourceCommand >> dispatchToLayout: aLayout [
]

{ #category : #testing }
ToListDataSourceCommand >> isSelectionCommandOf: aCommandApplier [

	^ false
]

{ #category : #accessing }
ToListDataSourceCommand >> itemCount [

	^ itemCount
]

{ #category : #accessing }
ToListDataSourceCommand >> itemCount: anObject [

	itemCount := anObject
]

{ #category : #accessing }
ToListDataSourceCommand >> positionStart [

	^ positionStart
]

{ #category : #accessing }
ToListDataSourceCommand >> positionStart: anObject [

	positionStart := anObject
]

{ #category : #application }
ToListDataSourceCommand >> waitIn: waitingCommands [
	"Put me among the commands to apply at the end of the frame."

	waitingCommands add: self
]
