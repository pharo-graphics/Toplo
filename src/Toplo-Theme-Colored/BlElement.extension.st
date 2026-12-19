Extension { #name : #BlElement }

{ #category : #'*Toplo-Theme-Colored' }
BlElement >> newColoredSkin [
	"The raw skins take their colors from the tokens. Override me for the elements that need their own skin."

	^ self newRawSkin
]
