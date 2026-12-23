Class {
	#name : #ToLabelAttributesBuilder,
	#superclass : #BlTextAttributesBuilder,
	#instVars : [
		'label'
	],
	#category : #'Toplo-Widget-Album-Label'
}

{ #category : #'instance creation' }
ToLabelAttributesBuilder class >> onLabel: aLabel [

	^ self new label: aLabel
]

{ #category : #accessing }
ToLabelAttributesBuilder >> attribute: aTextAttribute [

	label isFrozen ifTrue: [ ^ self ].
	(self hasAttribute: aTextAttribute)
		ifTrue: [ ^ self ].
	super attribute: aTextAttribute.
	label text attribute: aTextAttribute
]

{ #category : #'api - text style' }
ToLabelAttributesBuilder >> foreground: aBlPaint [
	"The skins color my label with this message, so its text has to keep its own colors"

	self defaultForeground: aBlPaint
]

{ #category : #accessing }
ToLabelAttributesBuilder >> label: aLabel [

	label := aLabel
]
