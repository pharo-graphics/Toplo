"
I lay out the words and the spaces of a line of text of a multi-line ToLabel. See ToLabelLineLayoutMeasurer for the places where the line is cut when the label wraps.
"
Class {
	#name : #ToLabelLineLayout,
	#superclass : #BlFlowLayout,
	#category : #'Toplo-Widget-Album-Label'
}

{ #category : #initialization }
ToLabelLineLayout >> newMeasurer [

	^ ToLabelLineLayoutMeasurer for: self
]
