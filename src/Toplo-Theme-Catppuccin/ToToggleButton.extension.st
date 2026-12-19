Extension { #name : #ToToggleButton }

{ #category : #'*Toplo-Theme-Catppuccin' }
ToToggleButton >> newCatppuccinSkin [
	"My subclasses have their own raw skins, and keep them."

	^ self class == ToToggleButton
		  ifTrue: [ ToCatppuccinToggleButtonSkin new ]
		  ifFalse: [ self newRawSkin ]
]
