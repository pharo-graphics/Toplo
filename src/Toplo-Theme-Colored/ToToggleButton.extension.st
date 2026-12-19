Extension { #name : #ToToggleButton }

{ #category : #'*Toplo-Theme-Colored' }
ToToggleButton >> newColoredSkin [
	"My subclasses have their own raw skins, and keep them."

	^ self class == ToToggleButton
		  ifTrue: [ ToColoredToggleButtonSkin new ]
		  ifFalse: [ self newRawSkin ]
]
