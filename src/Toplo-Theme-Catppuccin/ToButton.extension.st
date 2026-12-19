Extension { #name : #ToButton }

{ #category : #'*Toplo-Theme-Catppuccin' }
ToButton >> newCatppuccinSkin [
	"My subclasses have their own raw skins, and keep them."

	^ (self class == ToButton and: [ self isCheckable not ])
		  ifTrue: [ ToCatppuccinButtonSkin new ]
		  ifFalse: [ self newRawSkin ]
]
