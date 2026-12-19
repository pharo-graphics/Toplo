Class {
	#name : #ToTreeNodeContainer,
	#superclass : #ToNodeContainer,
	#instVars : [
		'arrowButton',
		'indentFiller'
	],
	#category : #'Toplo-Widget-Tree-Core'
}

{ #category : #accessing }
ToTreeNodeContainer class >> indentGap [

	^ 18
]

{ #category : #accessing }
ToTreeNodeContainer class >> interspace [

	^ 6
]

{ #category : #accessing }
ToTreeNodeContainer >> arrowButton [

	^ arrowButton
]

{ #category : #accessing }
ToTreeNodeContainer >> arrowButton: anObject [

	arrowButton ifNotNil: [
		(BlImmutableObjectChangeError object: self) signal ].
	arrowButton := anObject.
	arrowButton id: #arrowButton.
	self startContainer addChild: arrowButton
]

{ #category : #'instance creation' }
ToTreeNodeContainer >> buildStartContainer [

	self ensureStartContainer.
	self indentFiller: (self newFillerOfWidth: self nodeDepth * self indentGap).
	self startInterspace: self interspace.
	self createArrowButton
]

{ #category : #'instance creation' }
ToTreeNodeContainer >> createArrowButton [

	| aWrapper btn |
	aWrapper := self holder dataWrapper.
	btn := ToIconicArrowButton none.
	aWrapper hasLeafDataItem ifFalse: [
			btn := aWrapper isExpanded
				       ifFalse: [ ToIconicArrowButton right ]
				       ifTrue: [ ToIconicArrowButton down ].
			btn clickAction: [
				self dispatchEvent: ToArrowButtonClickedEvent new ] ].
	btn constraintsDo: [ :c |
			c linear horizontal alignLeft.
			c linear vertical alignCenter ].
	self arrowButton: btn
]

{ #category : #testing }
ToTreeNodeContainer >> hasLeafDataItem [

	^ self holder dataWrapper hasLeafDataItem
]

{ #category : #'instance creation' }
ToTreeNodeContainer >> indentFiller [

	^ indentFiller
]

{ #category : #'instance creation' }
ToTreeNodeContainer >> indentFiller: anElement [

	indentFiller ifNotNil: [
		(BlImmutableObjectChangeError object: self) signal ].
	indentFiller := anElement.
	indentFiller id: #indentFiller.
	self startContainer addChild: indentFiller
]

{ #category : #accessing }
ToTreeNodeContainer >> indentGap [ 

	^ self class indentGap
]

{ #category : #accessing }
ToTreeNodeContainer >> indentWidth [

	^ self indentFiller ifNotNil: [ :if | if width ] ifNil: [ 0 ]
]

{ #category : #initialization }
ToTreeNodeContainer >> initialize [

	super initialize.
	self addEventHandlerOn: ToArrowButtonClickedEvent do: [ :event |
			event consume.
			self selectLine.
			self toggle ]
]

{ #category : #accessing }
ToTreeNodeContainer >> interspace [ 

	^ self class interspace
]

{ #category : #skin }
ToTreeNodeContainer >> newRawSkin [ 
	
	^ ToTreeNodeContainerSkin new
]

{ #category : #accessing }
ToTreeNodeContainer >> nodeDepth [
	" in case I am the node container of the fake node container, my data wrapper is nil"

	^ self holder dataWrapper
		  ifNil: [ 0 ]
		  ifNotNil: [ :dw | dw nodeDepth ]
]

{ #category : #private }
ToTreeNodeContainer >> selectLine [
	"The arrow consumes the click, so the list does not select my line as it does for a click elsewhere on it."

	| listElement mode |
	listElement := self holder listElement.
	mode := listElement primarySelectionMode.
	(mode selectOnClick or: [ mode selectOnPressed ]) ifFalse: [ ^ self ].
	listElement isFocusable ifTrue: [ listElement requestFocus ].
	listElement selecter selectOnlyIndex: self holder position
]

{ #category : #testing }
ToTreeNodeContainer >> toggle [

	^ self holder dataWrapper toggle
]
