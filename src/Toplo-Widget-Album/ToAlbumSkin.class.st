Class {
	#name : #ToAlbumSkin,
	#superclass : #ToRawSkin,
	#category : #'Toplo-Widget-Album-TextPane'
}

{ #category : #accessing }
ToAlbumSkin >> blurBorderIn: anAlbum [

	^ BlBorder paint: (anAlbum valueOfTokenNamed: #'color-border') width: (anAlbum valueOfTokenNamed: #'border-width')
]

{ #category : #'event handling' }
ToAlbumSkin >> disabledSkinEvent: anEvent [

	super disabledSkinEvent: anEvent.
	anEvent elementDo: [ :e |
			e border: (self blurBorderIn: e).
			e childWithId: #enablementFeedbackLayer ifNone: [
					| layer |
					layer := ToOverlayElement new.
					layer id: #enablementFeedbackLayer.
					layer preventMouseEvents.
					layer background:
						(e valueOfTokenNamed: #'text-editor-background-disabled').
					layer attachToParent: e ] ]
]

{ #category : #'event handling' }
ToAlbumSkin >> enabledSkinEvent: anEvent [

	super enabledSkinEvent: anEvent.
	anEvent elementDo: [ :e |
			e border: (self blurBorderIn: e).
			e childWithId: #enablementFeedbackLayer
				ifFound: [ :layer |
				layer removeFromParent ] ]
]

{ #category : #accessing }
ToAlbumSkin >> focusBorderIn: anAlbum [

	^ BlBorder
		  paint: (anAlbum valueOfTokenNamed: #'focus-border-paint')
		  width: (anAlbum valueOfTokenNamed: #'focus-border-width')
]

{ #category : #'event handling' }
ToAlbumSkin >> focusedSkinEvent: anEvent [

	super focusedSkinEvent: anEvent.
	anEvent elementDo: [ :e | e border: (self focusBorderIn: e) ]
]

{ #category : #accessing }
ToAlbumSkin >> horizontalPaddingIn: anAlbum [
	"A code editor keeps a small one, because its line numbers already separate the text from the border."

	^ anAlbum valueOfTokenNamed: ((anAlbum hasStamp: #'code-editor')
		   ifTrue: [ #'padding-content-HS' ]
		   ifFalse: [ #'padding-XS' ])
]

{ #category : #'event handling' }
ToAlbumSkin >> hoveredSkinEvent: anEvent [

	super hoveredSkinEvent: anEvent.
	anEvent elementDo: [ :e |
		(e isEditable and: [ e isEnabled ])
			ifTrue: [ e mouseCursor: Cursor overEditableText ]
			ifFalse: [ e mouseCursor: Cursor normal ] ]
]

{ #category : #'event handling' }
ToAlbumSkin >> installSkinEvent: anEvent [

	super installSkinEvent: anEvent.
	anEvent elementDo: [ :e |
			| pad |
			(e hasStamp: #'code-editor')
				ifTrue: [ e styleTable: (e valueOfTokenNamed: #'sh-style-table') ]
				ifFalse: [
						e text
							defaultFontName: (e valueOfTokenNamed: #'font-name');
							defaultFontSize: (e valueOfTokenNamed: #'font-size');
							lineSpacing: (e valueOfTokenNamed: #'line-height');
							defaultForeground: (e valueOfTokenNamed: #'color-text') ].

			e geometry: (BlRoundedRectangleGeometry cornerRadius:
					 (e valueOfTokenNamed: #'border-radius')).
			e margin: BlInsets empty.
			e outskirts: BlOutskirts inside.
			pad := BlInsets
				       horizontal: (self horizontalPaddingIn: e)
				       vertical: (e valueOfTokenNamed: #'padding-content-VS').
			e haveVisibleScrollbar ifTrue: [
					| gap |
					gap := (e valueOfTokenNamed: #'scrollbar-breadth')
					       +
					       (2 * (e valueOfTokenNamed: #'scrollbar-padding-breadth')).
					pad := pad withRight: gap ].
			e padding: pad ]
]

{ #category : #'event handling' }
ToAlbumSkin >> leftSkinEvent: anEvent [

	super leftSkinEvent: anEvent.
	anEvent elementDo: [ :e | e mouseCursor: Cursor normal ]
]

{ #category : #'event handling' }
ToAlbumSkin >> unfocusedSkinEvent: anEvent [

	super unfocusedSkinEvent: anEvent.
	anEvent elementDo: [ :e | e border: (self blurBorderIn: e) ]
]

{ #category : #'event handling' }
ToAlbumSkin >> uninstallSkinEvent: anEvent [

	super uninstallSkinEvent: anEvent.
	anEvent elementDo: [ :e |
			e childWithId: #enablementFeedbackLayer
				ifFound: [ :layer |
				layer removeFromParent ] ]
]
