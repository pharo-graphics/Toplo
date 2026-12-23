"
I show a text in a single line or, if I am multi-line, in several lines. When I can be too narrow for my text, see #ellipsized: for ending a single line with three dots and #wrap: for fitting the lines to my width.
"
Class {
	#name : #ToLabel,
	#superclass : #ToShrinkableContainer,
	#traits : 'TToElementWithContentEditor + TToListItem',
	#classTraits : 'TToElementWithContentEditor classTrait + TToListItem classTrait',
	#instVars : [
		'innerElement',
		'editorWindowManager',
		'currentText'
	],
	#category : #'Toplo-Widget-Album-Label'
}

{ #category : #'instance creation' }
ToLabel class >> text: aText [

	^ self new text: aText
]

{ #category : #styling }
ToLabel >> applyAttributesBuilder [

	self
		deprecated: 'Use #applyStyle instead'
		transformWith: '`@recvr applyAttributesBuilder' -> '`@recvr applyStyle'.
	self applyStyle
]

{ #category : #styling }
ToLabel >> applyStyle [

	self text ifNil: [ ^ self ].
	self attributesBuilder applyOn: self text
]

{ #category : #converting }
ToLabel >> asToLabelText [ 

	^ self text copy
]

{ #category : #accessing }
ToLabel >> attributes: anArray [

	self attributesBuilder attributes: anArray
]

{ #category : #accessing }
ToLabel >> attributesBuilder [
	<return: #BlTextAttributesBuilder>
	
	^ self textAttributesBuilder
]

{ #category : #configurating }
ToLabel >> beEditable [

	self isEditable: true
]

{ #category : #configurating }
ToLabel >> beMonoLine [

	self multiLine: false
]

{ #category : #configurating }
ToLabel >> beMultiLine [

	self multiLine: true
]

{ #category : #configurating }
ToLabel >> beReadOnly [

	self isEditable: false
]

{ #category : #'t - element with content editor' }
ToLabel >> beforeEditorClosed: anEditorElement fromManager: aManager [
	" sent from the window manager "

	innerElement visibility: BlVisibility visible
]

{ #category : #'t - element with content editor' }
ToLabel >> beforeEditorOpened: anEditorElement fromManager: aManager [
	" sent from the window manager "

	innerElement visibility: BlVisibility hidden
]

{ #category : #'api - text weight' }
ToLabel >> bold [

	self attributesBuilder attribute: BlFontWeightAttribute bold
]

{ #category : #initialization }
ToLabel >> defaultEventHandler [ 

	^ ToLabelEventHandler new
]

{ #category : #'api - text font' }
ToLabel >> defaultFontName: aString [

	self attributesBuilder attribute: (BlFontFamilyDefaultAttribute named: aString)
]

{ #category : #'api - text font' }
ToLabel >> defaultFontSize: aNumber [

	self attributesBuilder attribute: (BlFontSizeDefaultAttribute size: aNumber)
]

{ #category : #initialization }
ToLabel >> defaultPadding [

	^ BlInsets empty
		  
]

{ #category : #initialization }
ToLabel >> defaultText [

	^ '' asRopedText
]

{ #category : #accessing }
ToLabel >> editorWindowManager [

	^ editorWindowManager 
]

{ #category : #accessing }
ToLabel >> ellipsized: aBoolean [
	"When I am too narrow for my text, show its beginning followed by '...' (true) or cut it at my border (false).
	Ellipsizing makes me mono-line. Not ellipsizing never changes my line mode.
	When ellipsizing, a fitContent width is limited to the room of my parent: see #hFitContent.
	My text does not change."

	self isEllipsized = aBoolean ifTrue: [ ^ self ].
	self beMonoLine.
	innerElement ellipsized: aBoolean.
	self isHFitContent ifTrue: [ self hFitContent ]
]

{ #category : #'api - text font' }
ToLabel >> fontName: aString [

	self attributesBuilder attribute: (BlFontFamilyAttribute named: aString)
]

{ #category : #'api - text font' }
ToLabel >> fontSize: aNumber [

	self attributesBuilder attribute: (BlFontSizeAttribute size: aNumber)
]

{ #category : #'api - text style' }
ToLabel >> foreground: aBlPaint [

	"self text asString = '3: Arizona' ifTrue: [ 'foreground. ' trace. aBlPaint traceCr ]."
	self attributesBuilder attribute: (BlTextForegroundAttribute paint: aBlPaint)
]

{ #category : #'t - layout resizable' }
ToLabel >> hFitContent [
	"When my text adapts to my width, I am at most as wide as the room of my parent: without this limit, I would always be as wide as my text.
	Otherwise, I set the resizer myself because super does nothing on a width that already has a limit."

	innerElement isHFitContentLimited ifTrue: [ ^ self hFitContentLimited ].
	self resizerDo: [ :layoutConstraints | layoutConstraints horizontal fitContent ]
]

{ #category : #'private-editing' }
ToLabel >> hasEditor [
	" my window manager has a window "

	^ editorWindowManager isNotNil and: [
		  editorWindowManager currentWindow isNotNil ]
]

{ #category : #accessing }
ToLabel >> hasText [

	^ self text isNotNil and: [ self text isNotEmpty ]
]

{ #category : #initialization }
ToLabel >> initialize [

	super initialize.
	self fitContent.
	self focusability: BlFocusability none.

	self initializeInnerElement.
	self text: self defaultText.

	self isEditable: false.
	self addEventHandler: self defaultEventHandler 
]

{ #category : #initialization }
ToLabel >> initializeInnerElement [

	self innerElement: ToLabelMonoLineInnerElement new
]

{ #category : #accessing }
ToLabel >> innerElement [

	^ innerElement
]

{ #category : #accessing }
ToLabel >> innerElement: anInnerElement [

	innerElement = anInnerElement ifTrue: [ ^ self ].
	innerElement ifNotNil: [ innerElement removeFromParent ].
	innerElement := anInnerElement.
	" the first position ensure that the inner element will be used to shrink myself because
	only the first element is taken into account.
	see ToShrinkableContainer>>onChildAdded: "
	self addChild: innerElement at: 1
]

{ #category : #testing }
ToLabel >> isEditable [

	^ editorWindowManager isNotNil 
]

{ #category : #accessing }
ToLabel >> isEditable: aBoolean [

	aBoolean
		ifTrue: [
			editorWindowManager ifNotNil: [ ^ self ].
			self addEventHandler: ToLabelEditorManager new ]
		ifFalse: [
			editorWindowManager ifNil: [ ^ self ].
			self removeEventHandler: editorWindowManager ]
]

{ #category : #testing }
ToLabel >> isEllipsized [

	^ innerElement isEllipsized
]

{ #category : #testing }
ToLabel >> isFrozen [

	^ false
]

{ #category : #testing }
ToLabel >> isMonoLine [

	^ innerElement isMonoLine
]

{ #category : #testing }
ToLabel >> isMultiLine [

	^ innerElement isMonoLine not
]

{ #category : #accessing }
ToLabel >> isWrap [

	^ innerElement isWrap
]

{ #category : #'api - text emphasis' }
ToLabel >> italic [

	self attributesBuilder attribute: BlFontEmphasisAttribute italic
]

{ #category : #accessing }
ToLabel >> monoLine: aBoolean [

	self multiLine: aBoolean not
]

{ #category : #accessing }
ToLabel >> multiLine: aBoolean [
	"Changing my line mode ends the ellipsis or the wrapping, with the limit that they give to my width."

	| inner |
	self isMultiLine = aBoolean ifTrue: [ ^ self ].
	self
		ellipsized: false;
		wrap: false.
	inner := aBoolean ifTrue: [ ToLabelMultiLineInnerElement new ] ifFalse: [ ToLabelMonoLineInnerElement new ].
	"The text comes first, because a pulse can lay out the element as soon as it is added"
	inner text: self text.
	self innerElement: inner
]

{ #category : #'t - element with content editor' }
ToLabel >> newEditorForManager: aManager [

	^ aManager newEditorForLabel: self
]

{ #category : #skin }
ToLabel >> newRawSkin [ 

	^ ToLabelSkin new
]

{ #category : #accessing }
ToLabel >> newTextAttributesBuilder [
	
	^ ToLabelAttributesBuilder onLabel: self
]

{ #category : #'api - text emphasis' }
ToLabel >> normal [

	self attributesBuilder attribute: BlFontEmphasisAttribute normal
]

{ #category : #'api - text emphasis' }
ToLabel >> oblique [

	self attributesBuilder attribute: BlFontEmphasisAttribute oblique
]

{ #category : #'t - element with content editor' }
ToLabel >> onInstalledEditorManager: anEditorManager [

	editorWindowManager := anEditorManager
]

{ #category : #layout }
ToLabel >> onMeasure: anExtentMeasurementSpec [
	"When I wrap, I adapt to the width of the parent that I match. If it has none yet, its other children choose it, because my text would make it as wide as a single line.
	The layout of my superclass does not give the limits of my width to my inner element, which needs them to wrap or to end with three dots."

	| widthSpec |
	widthSpec := anExtentMeasurementSpec widthSpec.
	(self isWrap and: [ self isHMatchParent and: [ widthSpec isUnspecified ] ]) ifTrue: [ ^ self measuredExtent: 0 @ 0 ].
	super onMeasure: (widthSpec min: self minWidth max: self maxWidth) @ anExtentMeasurementSpec heightSpec
]

{ #category : #'private-change' }
ToLabel >> onStringsInserted: aBlTextStringsInserted [

	self isFrozen ifTrue: [ ^ self ].
	aBlTextStringsInserted strings ifEmpty: [ ^ self ].
	currentText := self text copy.
	self textChanged
]

{ #category : #'private-change' }
ToLabel >> onTextAttributeAdded: aBlTextAttributeAdded [
	
	self isFrozen ifTrue: [ ^ self ].
	currentText rope = self text rope ifTrue: [ ^ self ].
	currentText := self text copy.
	self textChanged

]

{ #category : #'private-change' }
ToLabel >> onTextAttributesRemoved: aBlTextAttributesRemoved [

	self isFrozen ifTrue: [ ^ self ].
	currentText rope = self text rope ifTrue: [ ^ self ].
	currentText := self text copy.
	self textChanged

]

{ #category : #'private-change' }
ToLabel >> onTextsDeleted: aBlTextsDeleted [

	self isFrozen ifTrue: [ ^ self ].
	currentText := self text copy.
	self textChanged
]

{ #category : #'t - element with content editor' }
ToLabel >> onUninstalledEditorManager: anEditorManager [

	editorWindowManager := nil
]

{ #category : #'private-editing' }
ToLabel >> popupEditorEvent: anEvent [
	" prepare the window with the editor and open it"

	self hasEditor ifTrue: [ ^ self ].
	self isAttachedToSceneGraph ifFalse: [ ^ self ].
	(editorWindowManager createNewWindowOnEvent: anEvent) ifNotNil: [ :win |
		win popupEvent: anEvent ]
]

{ #category : #printing }
ToLabel >> printOn: aStream [

	aStream << self class name << '(' << self text asString << ')'
]

{ #category : #'private-change' }
ToLabel >> privateText: aText [

	self innerElement text: aText.
	currentText:= self text copy.
	self text
		when: BlTextStringsInserted
		send: #onStringsInserted:
		to: self.
	self text when: BlTextsDeleted send: #onTextsDeleted: to: self.
	self text
		when: BlTextAttributeAdded
		send: #onTextAttributeAdded:
		to: self.
	self text
		when: BlTextAttributesRemoved
		send: #onTextAttributesRemoved:
		to: self
]

{ #category : #'api - text weight' }
ToLabel >> regular [

	self attributesBuilder attribute: BlFontWeightAttribute normal
]

{ #category : #rotation }
ToLabel >> rotateBy: aDegreesAngle [

	self innerElement
		constraintsDo: [ :c | c accountTransformation ];
		transformDo: [ :t | 
			t normalizedOrigin: 0.5 @ 0.5.
			t rotateBy: aDegreesAngle ]
]

{ #category : #'api - text style' }
ToLabel >> spacing: aNumber [

	self attributesBuilder attribute: (BlTextSpacingAttribute spacing: aNumber)
]

{ #category : #styling }
ToLabel >> style [


	self
		deprecated: 'Use #applyStyle instead'
		transformWith: '`@recvr style' -> '`@recvr applyStyle'.

	self applyStyle
]

{ #category : #accessing }
ToLabel >> text [
	<return: #BlText>

	^ self innerElement text
]

{ #category : #accessing }
ToLabel >> text: aBlTextOrString [

	| newText |
	self isFrozen ifTrue: [ ^ self ].
	self text = aBlTextOrString ifTrue: [ ^ self ].
	" subscribe to internal text state change (insertion/deletion/attribute change) "
	newText := (aBlTextOrString ifNil: [ self defaultText ]) asRopedText.
	self privateText: newText.
	self requestNewSkin
]

{ #category : #'private-change' }
ToLabel >> textChanged [

	self innerElement textChanged
]

{ #category : #'api - text weight' }
ToLabel >> thin [

	self attributesBuilder attribute: BlFontWeightAttribute thin
]

{ #category : #'api - text weight' }
ToLabel >> weight: aNumber [

	self attributesBuilder attribute: (BlFontWeightAttribute weight: aNumber)
]

{ #category : #'private-editing' }
ToLabel >> whenEditorClosedDo: aValuable [

	editorWindowManager whenEditorClosedDo: aValuable
]

{ #category : #'private-editing' }
ToLabel >> whenEditorOpenedDo: aValuable [

	editorWindowManager whenEditorOpenedDo: aValuable
]

{ #category : #accessing }
ToLabel >> wrap: aBoolean [
	"Fit the lines to my width (true) or only break at line delimiters (false).
	Wrapping makes me multi-line. Not wrapping never changes my line mode.
	When wrapping, a fitContent width is limited to the room of my parent: see #hFitContent.
	When I match the width of my parent, it must have one: a parent that fits its content only takes the width of its other children."

	self isWrap = aBoolean ifTrue: [ ^ self ].
	self beMultiLine.
	innerElement wrap: aBoolean.
	self isHFitContent ifTrue: [ self hFitContent ]
]
