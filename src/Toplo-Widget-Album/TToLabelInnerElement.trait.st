"
I define the interface shared by mono-line and multi-line inner elements of ToLabel.
"
Trait {
	#name : #TToLabelInnerElement,
	#category : #'Toplo-Widget-Album-Label'
}

{ #category : #testing }
TToLabelInnerElement >> isEllipsized [
	"Only mono-line labels can be ellipsized."

	^ false
]

{ #category : #testing }
TToLabelInnerElement >> isWrap [
	"Only multi-line labels can wrap."

	^ false
]

{ #category : #'t - label inner element' }
TToLabelInnerElement >> text [

	^ self explicitRequirement 
]

{ #category : #'t - label inner element' }
TToLabelInnerElement >> text: aText [

	^ self explicitRequirement 
]
