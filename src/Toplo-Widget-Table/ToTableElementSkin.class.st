Class {
	#name : #ToTableElementSkin,
	#superclass : #ToRawSkin,
	#category : #'Toplo-Widget-Table-Core'
}

{ #category : #'event handling' }
ToTableElementSkin >> installSkinEvent: anEvent [
	"A table has the edges of a list. I do not set its background because themes do it in my subclass."

	super installSkinEvent: anEvent.
	anEvent elementDo: [ :element |
		element
			padding: (BlInsets horizontal: (element valueOfTokenNamed: #'list-padding-H') vertical: (element valueOfTokenNamed: #'list-padding-V'));
			border: (element valueOfTokenNamed: #'color-border');
			geometry: (BlRoundedRectangleGeometry cornerRadius: (element valueOfTokenNamed: #'border-radius')) ]
]
