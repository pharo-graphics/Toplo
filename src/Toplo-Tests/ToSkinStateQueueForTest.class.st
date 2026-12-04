Class {
	#name : #ToSkinStateQueueForTest,
	#superclass : #ToSkinStateQueue,
	#category : #'Toplo-Tests-Core-Slots'
}

{ #category : #hook }
ToSkinStateQueueForTest >> applyEnqueuedStatesFor: anElement [

	| atLeastOne |
	atLeastOne := nextStates isNotEmpty.
	super applyEnqueuedStatesFor: anElement.
	atLeastOne ifTrue: [
		anElement skinStateQueueApplied ]
]
