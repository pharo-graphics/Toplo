"
I am the paragraph of a word of a multi-line ToLabel.
When my text is wider than my maximum width, I break it over several rows and I draw them one below the other.
I do it myself because the width of a label is only known during its layout, when it is too late to add an element for each part of a word.

## Variables

### Instance variables

- **rows** (`Array` of `BlTextParagraphLine`): the parts of my text, from the first row to the last one.
"
Class {
	#name : #ToLabelTextParagraph,
	#superclass : #BlTextParagraph,
	#instVars : [
		'rows'
	],
	#category : #'Toplo-Widget-Album-Label'
}

{ #category : #drawing }
ToLabelTextParagraph >> aeDrawOn: aCanvas [

	aCanvas restoreContextAfter: [
		rows do: [ :row |
			row aeDrawOn: aCanvas.
			aCanvas pathTranslate: 0 @ (self heightOf: row) ] ]
]

{ #category : #'paragraph - measuring' }
ToLabelTextParagraph >> basicMeasureOn: aHostTextMeasurer [
	"When my text is too wide, my first row takes the letters that fit and the next ones take the rest of my text."

	| lastIndex |
	super basicMeasureOn: aHostTextMeasurer.
	rows := { line }.
	(line advance > maxWidth and: [ text size > 1 ]) ifFalse: [ ^ self ].

	lastIndex := self lastIndexThatFits.
	lastIndex = text size ifTrue: [ ^ self ].
	rows := (self rowsFrom: 1 to: lastIndex measuredOn: aHostTextMeasurer) , (self rowsFrom: lastIndex + 1 to: text size measuredOn: aHostTextMeasurer)
]

{ #category : #'paragraph - geometry' }
ToLabelTextParagraph >> descent [
	"Return the descent of my last row, from the baseline of the first one.
	The height of my element comes from it, and Bloc does not draw the elements that are out of sight."

	^ (rows sum: [ :row | self heightOf: row ]) - self ascent abs
]

{ #category : #'paragraph - geometry' }
ToLabelTextParagraph >> heightOf: aRow [

	^ aRow ascent abs + aRow descent
]

{ #category : #initialization }
ToLabelTextParagraph >> initialize [
	"Bloc cannot measure some of the texts that mix strings with and without wide characters: I draw an empty row then"

	super initialize.
	rows := { line }
]

{ #category : #'paragraph - measuring' }
ToLabelTextParagraph >> lastIndexThatFits [
	"A row has at least one letter, even when this letter is wider than the row."

	| index |
	"the letter that is the closest to a position can end after it"
	index := self indexAtPosition: maxWidth @ 0.
	(self positionAt: index) x > maxWidth ifTrue: [ index := index - 1 ].
	index := index max: 1.
	"an accent that combines with the last letter takes no room, so it stays with it"
	[ index < text size and: [ (self positionAt: index + 1) x = (self positionAt: index) x ] ] whileTrue: [ index := index + 1 ].
	^ index
]

{ #category : #accessing }
ToLabelTextParagraph >> rows [
	"Return my lines of text, as instances of BlTextParagraphLine."

	^ rows
]

{ #category : #'paragraph - measuring' }
ToLabelTextParagraph >> rowsFrom: aStart to: anEnd measuredOn: aHostTextMeasurer [

	^ (self class new
		   text: (text from: aStart to: anEnd);
		   baselineMeasurer: baselineMeasurer;
		   maxWidth: maxWidth;
		   maxHeight: maxHeight;
		   measureOn: aHostTextMeasurer;
		   yourself) rows
]
