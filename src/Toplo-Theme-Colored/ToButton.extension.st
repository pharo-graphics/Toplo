Extension { #name : #ToButton }

{ #category : #'*Toplo-Theme-Colored' }
ToButton >> newColoredSkin [
	"My subclasses have their own raw skins, and keep them."

	^ (self class == ToButton and: [ self isCheckable not ])
		  ifTrue: [ ToColoredButtonSkin new ]
		  ifFalse: [ self newRawSkin ]
]
