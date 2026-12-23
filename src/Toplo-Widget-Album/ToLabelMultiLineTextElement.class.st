"
I show a word or a space of a multi-line ToLabel.

## Variables

### Instance variables

- **rows** (`Array` of `BlTextParagraphLine`): the parts of my text at my last measure. A change of my text releases my paragraph before it requests a layout, and my line can be laid out in between.
"
Class {
	#name : #ToLabelMultiLineTextElement,
	#superclass : #BlTextElement,
	#instVars : [
		'rows'
	],
	#category : #'Toplo-Widget-Album-Label'
}

{ #category : #layout }
ToLabelMultiLineTextElement >> basicMeasureParagraph: aBlTextParagraph [

	super basicMeasureParagraph: aBlTextParagraph.
	rows := aBlTextParagraph rows
]

{ #category : #initialization }
ToLabelMultiLineTextElement >> initialize [

	super initialize.
	rows := #(  )
]

{ #category : #initialization }
ToLabelMultiLineTextElement >> initializeMeasurement [

	" Need Label measurement to ensure right vertical alignement with labels/menus "
	self flag: 'To be checked'.
	self editorMeasurement
]

{ #category : #testing }
ToLabelMultiLineTextElement >> isSpace [
	"A space or a tab is never with other characters: see ToTextScissor."

	^ text isNotEmpty and: [ text first isSeparator ]
]

{ #category : #'private - paragraph' }
ToLabelMultiLineTextElement >> newTextParagraph [

	^ ToLabelTextParagraph new
]

{ #category : #accessing }
ToLabelMultiLineTextElement >> rows [

	^ rows
]
