"
I place the words and the spaces of a line of text of a multi-line ToLabel.
When the width of the label is limited, a word that does not fit goes to a new line, the spaces hang after the end of a line instead of starting the next one, and a word wider than the label is broken over several lines.
"
Class {
	#name : #ToLabelLineLayoutMeasurer,
	#superclass : #BlFlowLayoutMeasurer,
	#category : #'Toplo-Widget-Album-Label'
}

{ #category : #calculating }
ToLabelLineLayoutMeasurer >> addLine [
	"Add a line below the last one and answer it."

	| line |
	line := BlFlowLayoutLine for: self.
	lines ifNotEmpty: [ line startBreadth: lines last startBreadth + lines last breadth ].
	^ lines add: line
]

{ #category : #measure }
ToLabelLineLayoutMeasurer >> fillChildrenFor: anElement with: anExtentSpec [
	"My superclass measures the words without a limit, so that they keep their measure when the width changes. Only a word wider than the line has to know the limit, to break."

	super fillChildrenFor: anElement with: anExtentSpec.
	"There is no limit, or no room to show a letter."
	anExtentSpec widthSpec size isZero ifTrue: [ ^ self ].
	children do: [ :child |
		child width > anExtentSpec widthSpec size ifTrue: [
			child element measure: anExtentSpec.
			child
				width: child element measuredWidth;
				height: child element measuredHeight ] ]
]

{ #category : #calculating }
ToLabelLineLayoutMeasurer >> fillLines [
	"Unlike my superclass, I let the spaces hang after the end of a line, and I give a line to each row of a broken word."

	| line |
	lines removeAll.
	line := self addLine.
	children do: [ :child |
		(self hasRoomFor: child in: line) ifFalse: [ line := self addLine ].
		child startLength: line length.
		line children add: child.
		child element rows
			do: [ :row |
				line
					length: line length + row advance;
					breadth: (line breadth max: row ascent abs + row descent) ]
			separatedBy: [ line := self addLine ] ]
]

{ #category : #testing }
ToLabelLineLayoutMeasurer >> hasRoomFor: aChild in: aLine [
	"A word wider than the line is alone on it, and the spaces hang after its end."

	^ self isCheckCanFit not or: [ (aLine canFit: aChild) or: [ aLine length = 0 or: [ aChild element isSpace ] ] ]
]
