"
I show a label text as several lines. I break lines at explicit line delimiters only, unless I am wrapping (see #wrap:), in which case I also break lines to fit the width of my parent.
"
Class {
	#name : #ToLabelMultiLineInnerElement,
	#superclass : #BlElement,
	#traits : 'TToLabelInnerElement',
	#classTraits : 'TToLabelInnerElement classTrait',
	#instVars : [
		'lines',
		'text'
	],
	#category : #'Toplo-Widget-Album-Label'
}

{ #category : #'private - text splitting' }
ToLabelMultiLineInnerElement >> collectNewLines [

	^ Array streamContents: [ :stream |
		  | itor lineElement |
		  text
			  ifEmpty: [
				  lineElement := self newLineElement.
				  lineElement addChild: self emptyTextElement.
				  stream nextPut: lineElement ]
			  ifNotEmpty: [
				  itor := text iterator.
				  [ itor hasNext ] whileTrue: [
					  | textElements |
					  textElements := OrderedCollection new.
					  itor nextLineIndicesDo: [ :aLineStart :aLineEnd :aLineDelimiterEnd |
						  | lineText cutted |
						  lineText := text from: aLineStart to: aLineEnd.
						  cutted := ToTextScissor new cut: lineText.
						  cutted
							  ifEmpty: [ textElements add: self emptyTextElement ]
							  ifNotEmpty: [
								  textElements addAll:
									  (cutted collect: [ :w | self newTextElementWith: w ]) ] ].
					  lineElement := self newLineElement.
					  lineElement addChildren: textElements.
					  stream nextPut: lineElement ] ] ]
]

{ #category : #'private - text splitting' }
ToLabelMultiLineInnerElement >> emptyLineText [

	^ BlText empty attributes: text iterator attributes
]

{ #category : #'private - text splitting' }
ToLabelMultiLineInnerElement >> emptyTextElement [

	^ self newTextElementWith: self emptyLineText
]

{ #category : #initialization }
ToLabelMultiLineInnerElement >> initialize [
	"I do not clip my lines, because their last letter can be drawn over their end, in italic for example."

	super initialize.

	lines := #(  ).
	self
		fitContent;
		layout: BlLinearLayout vertical;
		clipChildren: false;
		preventMouseEvents
]

{ #category : #testing }
ToLabelMultiLineInnerElement >> isMonoLine [ 

	^ false
]

{ #category : #testing }
ToLabelMultiLineInnerElement >> isWrap [
	"I wrap when my parent limits my width. Otherwise, my lines are as long as their text."

	^ self isHFitContentLimited
]

{ #category : #'instance creation' }
ToLabelMultiLineInnerElement >> newEditor [

	| editor |
	editor := ToAlbum new.
	editor hMatchParent.
	editor vFitContent.
	editor albumEditorElement fitContent.
	editor infinite fitContent.
	^ editor
]

{ #category : #'private - text splitting' }
ToLabelMultiLineInnerElement >> newLineElement [
	"A line is as wide as its text, up to my own limit when I wrap."

	^ AlbTextEditorSegmentElement new
		  layout: ToLabelLineLayout new;
		  hFitContentLimited;
		  vFitContent;
		  yourself
]

{ #category : #'private - text splitting' }
ToLabelMultiLineInnerElement >> newTextElement [

	^ ToLabelMultiLineTextElement new 
]

{ #category : #'private - text splitting' }
ToLabelMultiLineInnerElement >> newTextElementWith: aText [

	^ ToLabelMultiLineTextElement new text: aText; yourself
]

{ #category : #'private - text splitting' }
ToLabelMultiLineInnerElement >> splitText [

	self removeChildren: lines.
	lines := self collectNewLines.
	self addChildren: lines
]

{ #category : #'t - label inner element' }
ToLabelMultiLineInnerElement >> text [

	^ text 
]

{ #category : #'t - label inner element' }
ToLabelMultiLineInnerElement >> text: aBlText [

	text = aBlText ifTrue: [ ^ self ].
	text := aBlText.
	self splitText
]

{ #category : #'event handling' }
ToLabelMultiLineInnerElement >> textChanged [

	lines do: [ :l | l childrenDo: [ :child | child textChanged ] ]
]

{ #category : #accessing }
ToLabelMultiLineInnerElement >> wrap: aBoolean [
	"I am as wide as my text, up to the width of my parent when I wrap.
	I do not send #hFitContent to remove this limit: it does nothing, because an element with a limit fits its content too."

	self constraintsDo: [ :elementConstraints | aBoolean ifTrue: [ elementConstraints horizontal fitContentLimited ] ifFalse: [ elementConstraints horizontal fitContent ] ]
]
