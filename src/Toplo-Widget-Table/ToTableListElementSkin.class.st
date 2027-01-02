Class {
	#name : #ToTableListElementSkin,
	#superclass : #ToBasicListElementSkin,
	#category : #'Toplo-Widget-Table-List'
}

{ #category : #'event handling' }
ToTableListElementSkin >> focusedSkinEvent: anEvent [

	super focusedSkinEvent: anEvent.
	anEvent elementDo: [ :element |
		element border: BlBorder empty.
		element parentTable border: (element valueOfTokenNamed: #'color-primary') ]
]

{ #category : #'event handling' }
ToTableListElementSkin >> installSkinEvent: anEvent [

	super installSkinEvent: anEvent.
	anEvent elementDo: [ :e |
		| pad |
		" the padding should be empty if no scrollbar "
		pad := BlInsets empty.
		e haveVisibleScrollbar ifTrue: [
			| gap |
			gap := (e valueOfTokenNamed: #'scrollbar-breadth') + (2 * (e valueOfTokenNamed: #'scrollbar-padding-breadth')).
			pad := e isVertical
				       ifTrue: [ pad withRight: gap ]
				       ifFalse: [ pad withBottom: gap ] ].
		e padding: pad.
		"The table has the border, so that its headers are inside of it."
		e border: BlBorder empty ]
]

{ #category : #'event handling' }
ToTableListElementSkin >> unfocusedSkinEvent: anEvent [

	super unfocusedSkinEvent: anEvent.
	anEvent elementDo: [ :element |
		element border: BlBorder empty.
		element parentTable border: (element valueOfTokenNamed: #'color-border') ]
]
