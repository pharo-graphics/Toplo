Class {
	#name : #ToListElementCompositeCommand,
	#superclass : #ToElementCompositeCommand,
	#instVars : [
		'selectionModel'
	],
	#category : #'Toplo-Widget-List-Command'
}

{ #category : #'private - adding' }
ToListElementCompositeCommand >> addedIn: aCommandApplier [

	selectionModel := aCommandApplier selectionModel.
	commands do: [ :c | c addedIn: self ]
]

{ #category : #application }
ToListElementCompositeCommand >> afterItemChange: anItemChangeCommand [

	commands := commands collect: [ :command | command afterItemChange: anItemChangeCommand ]
]

{ #category : #accessing }
ToListElementCompositeCommand >> indexes [

	^ Array streamContents: [ :stream |
		  commands do: [ :c | stream nextPutAll: c indexes ] ]
]

{ #category : #accessing }
ToListElementCompositeCommand >> selectionModel [

	^ selectionModel
]

{ #category : #accessing }
ToListElementCompositeCommand >> selectionModel: aSelectionModel [

	selectionModel := aSelectionModel
]

{ #category : #application }
ToListElementCompositeCommand >> withoutIndexesBeyond: anItemCount [

	commands := commands collect: [ :command | command withoutIndexesBeyond: anItemCount ]
]
