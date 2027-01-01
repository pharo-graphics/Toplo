Class {
	#name : #ToRadioMenuItemSkin,
	#superclass : #ToCheckMenuItemSkin,
	#category : #'Toplo-Widget-Menu-Items'
}

{ #category : #accessing }
ToRadioMenuItemSkin >> iconGeometryIn: aCheckbox [

	^ BlCircleGeometry new
]

{ #category : #'event handling' }
ToRadioMenuItemSkin >> imageFor: aCheckable [

	^ aCheckable isChecked
		  ifTrue: [ aCheckable valueOfTokenNamed: #'radio-checked-image' ]
		  ifFalse: [
		  aCheckable valueOfTokenNamed: #'radio-unchecked-image' ]
]
