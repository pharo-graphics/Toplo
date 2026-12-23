"
I show a label text as a single line, with blanks instead of tabs and line delimiters. I am as long as this text, unless I am ellipsized (see #ellipsized:), in which case I show only the beginning that fits the width of my label, followed by three dots.
"
Class {
	#name : #ToLabelMonoLineInnerElement,
	#superclass : #BlTextElement,
	#traits : 'TToLabelInnerElement',
	#classTraits : 'TToLabelInnerElement classTrait',
	#category : #'Toplo-Widget-Album-Label'
}

{ #category : #layout }
ToLabelMonoLineInnerElement >> basicMeasureParagraph: aBlTextParagraph [
	"I draw this paragraph, so I give it the text that I show when it is not my text."

	| availableWidth |
	(text anySatisfy: [ :character | character isSeparator and: [ character ~= Character space ] ]) ifTrue: [ aBlTextParagraph text: (self shownTextUpTo: text size) ].
	self isEllipsized ifFalse: [ ^ super basicMeasureParagraph: aBlTextParagraph ].

	"Rounding errors must not shorten a text that has just its own width."
	availableWidth := aBlTextParagraph maxWidth + self class epsilon.
	"With a maximum width, the paragraph could leave out the last parts of a text with several looks."
	aBlTextParagraph maxWidth: Float infinity.
	super basicMeasureParagraph: aBlTextParagraph.
	aBlTextParagraph advance <= availableWidth ifTrue: [ ^ self ].

	"The text would fit up to this index without the dots, so only a few shorter texts are measured."
	(aBlTextParagraph indexAtPosition: availableWidth @ 0) to: 0 by: -1 do: [ :size |
		aBlTextParagraph text: (self shownTextUpTo: size).
		super basicMeasureParagraph: aBlTextParagraph.
		aBlTextParagraph advance <= availableWidth ifTrue: [ ^ self ] ]
]

{ #category : #accessing }
ToLabelMonoLineInnerElement >> ellipsized: aBoolean [
	"Ellipsizing needs a bounded width, so I am at most as wide as my label."

	self constraintsDo: [ :elementConstraints | aBoolean ifTrue: [ elementConstraints horizontal fitContentLimited ] ifFalse: [ elementConstraints horizontal fitContent ] ]
]

{ #category : #initialization }
ToLabelMonoLineInnerElement >> initialize [ 

	super initialize.
	self preventMouseEvents
]

{ #category : #initialization }
ToLabelMonoLineInnerElement >> initializeMeasurement [

	"self labelMeasurement."
	self editorMeasurement
]

{ #category : #testing }
ToLabelMonoLineInnerElement >> isEllipsized [
	"I am ellipsized when the width of my label limits mine. Otherwise, I am as long as my text."

	^ self isHFitContentLimited
]

{ #category : #testing }
ToLabelMonoLineInnerElement >> isMonoLine [ 

	^ true
]

{ #category : #layout }
ToLabelMonoLineInnerElement >> isTabulation [
	"A tab is a blank for me, even at the beginning of my text."

	^ false
]

{ #category : #'instance creation' }
ToLabelMonoLineInnerElement >> newEditor [

	| ed |
	ed := ToTextField new.
	^ ed
]

{ #category : #'private - paragraph' }
ToLabelMonoLineInnerElement >> shownTextUpTo: aSize [
	"Answer the aSize first characters of my text as I show them: with blanks instead of the tabs and the line delimiters, because a font has no glyph for them, and followed by three dots when my text is longer.
	The dots look like the last of these characters, or like the first one of my text when there is none.
	Bloc cannot encode some of the texts made of strings with and without wide characters, so I apply my attributes on a single string, and only once on the neighbour parts that have the same ones."

	| string shownText iterator |
	string := (text copyFrom: 1 to: aSize) asString collect: [ :character | character isSeparator ifTrue: [ Character space ] ifFalse: [ character ] ].
	aSize < text size ifTrue: [ string := string , '...' ].
	shownText := string asRopedText.
	iterator := text iterator.
	[ iterator position < (aSize max: 1) ] whileTrue: [
		iterator nextSpan: [ :attribute | true ] indicesDo: [ :start :end :attributes | shownText attributes: attributes from: start to: (end < aSize ifTrue: [ end ] ifFalse: [ string size ]) ] ].
	^ shownText
]

{ #category : #'t - label inner element' }
ToLabelMonoLineInnerElement >> text [

	^ super text
]

{ #category : #'t - label inner element' }
ToLabelMonoLineInnerElement >> text: aText [

	super text: aText
]
