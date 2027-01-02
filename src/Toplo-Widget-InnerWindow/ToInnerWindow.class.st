Class {
	#name : #ToInnerWindow,
	#superclass : #ToBasicWindowElement,
	#instVars : [
		'paneElement',
		'topBarElement'
	],
	#category : #'Toplo-Widget-InnerWindow'
}

{ #category : #accessing }
ToInnerWindow >> closeButton [ 

	^ topBarElement childWithId: #'close-button' ifNone: [  ]
]

{ #category : #initialization }
ToInnerWindow >> defaultExtent [

	^ 400 @ 300
]

{ #category : #initialization }
ToInnerWindow >> defaultPaneElement [

	^ ToInnerWindowPane new
		  id: #'innerWindow-pane';
		  matchParent;
		  layout: self defaultPaneLayout;
		  yourself
]

{ #category : #initialization }
ToInnerWindow >> defaultPaneLayout [

	^ BlBasicLayout uniqueInstance 
]

{ #category : #initialization }
ToInnerWindow >> defaultTitle [

	^ ''
]

{ #category : #initialization }
ToInnerWindow >> defaultTopBarElement [

	| topBar fill1 fill2 fill3 fill4 closeButton expandButton titleLabel |
	topBar := ToDragHandle new attachTo: self.
	topBar layout: BlLinearLayout horizontal.
	topBar
		id: #'innerWindow-bar';
		hMatchParent;
		vFitContent.
	topBar addEventHandler: (BlEventHandler
			 on: BlDoubleClickEvent
			 do: [ self maximize ]).
	closeButton := ToIconicRemoveButton new
		               id: #'close-button';
		               yourself.
	closeButton clickAction: [ self close ].
	expandButton := ToIconicExpandToFullScreenButton new
		                id: #'expand-button';
		                yourself.
	expandButton clickAction: [ self maximize ].

	fill1 := BlElement new constraintsDo: [ :c |
			         c vertical exact: 1.
			         c horizontal exact: 12 ].
	fill2 := BlElement new constraintsDo: [ :c |
			         c vertical exact: 1.
			         c horizontal matchParent ].
	fill3 := BlElement new constraintsDo: [ :c |
			         c vertical exact: 1.
			         c horizontal matchParent ].
	fill4 := BlElement new constraintsDo: [ :c |
			         c vertical exact: 1.
			         c horizontal exact: 12 ].
	titleLabel := ToLabel new
		              id: #'title-label';
		              text: self defaultTitle;
		              yourself.
	titleLabel hMatchParent.

	topBar addChildren: {
			fill1.
			closeButton.
			fill2.
			titleLabel.
			fill3.
			expandButton.
			fill4 }.
	topBar childrenDo: [ :child |
		child constraintsDo: [ :c | c linear vertical alignCenter ] ].
	^ topBar
]

{ #category : #accessing }
ToInnerWindow >> expandButton [ 

	^ topBarElement childWithId: #'expand-button' ifNone: [  ]
]

{ #category : #initialization }
ToInnerWindow >> initialize [

	super initialize.
	self layout: BlLinearLayout vertical.
	self extent: self defaultExtent.
	self initializeTopBarElement.
	self initializePaneElement.
	self initializeHandles.
	"A filter, because my content can consume the event."
	self addEventFilterOn: BlMouseDownEvent do: [ self toFront ]
]

{ #category : #initialization }
ToInnerWindow >> initializeHandles [
	"The corners are the last, to be above the ends of the borders."

	{
		ToRightResizeHandle.
		ToLeftResizeHandle.
		ToBottomResizeHandle.
		ToTopResizeHandle.
		ToBottomRightResizeHandle.
		ToBottomLeftResizeHandle.
		ToTopRightResizeHandle.
		ToTopLeftResizeHandle } do: [ :handleClass | handleClass new attachToParent: self ]
]

{ #category : #initialization }
ToInnerWindow >> initializePaneElement [

	paneElement := self defaultPaneElement.
	self root addChild: paneElement after: topBarElement
]

{ #category : #initialization }
ToInnerWindow >> initializeTopBarElement [

	topBarElement := self defaultTopBarElement.
	self root addChild: topBarElement at: 1
]

{ #category : #skin }
ToInnerWindow >> installRawStyle [

	super installRawStyle.

	self topBarElement
		background: (self valueOfTokenNamed: #'background-color');
		padding: (BlInsets top: 2 bottom: 1);
		outskirts: BlOutskirts inside;
		border: (self valueOfTokenNamed: #'color-border')
]

{ #category : #'api - displaying' }
ToInnerWindow >> maximize [

	self
		position: 0 @ 0;
		extent: self parent extent
]

{ #category : #accessing }
ToInnerWindow >> pane [

	^ paneElement
]

{ #category : #accessing }
ToInnerWindow >> title [

	^ self titleLabel text asString
]

{ #category : #accessing }
ToInnerWindow >> title: aString [

	self titleLabel ifNotNil: [ :tl | tl text: aString ]
]

{ #category : #accessing }
ToInnerWindow >> titleLabel [

	^ topBarElement childWithId: #'title-label' ifNone: [  ]
]

{ #category : #'api - displaying' }
ToInnerWindow >> toFront [
	"All the windows have the same elevation, so the last child of my parent is above the others.
	I swap my place with each sibling above me to keep their order. Removing me and adding me again would make me leave the space, and lose the focus and the drag in progress."

	super toFront.
	self parentDo: [ :container | (container childIndexOf: self) to: container childrenCount - 1 do: [ :index | container swapChildAt: index with: index + 1 ] ]
]

{ #category : #accessing }
ToInnerWindow >> topBarElement [

	^ topBarElement 
]
