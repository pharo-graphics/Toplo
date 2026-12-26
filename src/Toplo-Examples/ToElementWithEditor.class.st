Class {
	#name : #ToElementWithEditor,
	#superclass : #ToElement,
	#traits : 'TToElementWithContentEditor',
	#classTraits : 'TToElementWithContentEditor classTrait',
	#instVars : [
		'contents'
	],
	#category : #'Toplo-Examples-Parts'
}

{ #category : #'t - element with content editor' }
ToElementWithEditor >> beforeEditorClosed: anEditor fromManager: aManager [

	contents := anEditor text
]

{ #category : #'t - element with content editor' }
ToElementWithEditor >> beforeEditorOpened: anEditor fromManager: aManager [

	anEditor
		addEventHandlerOn: ToAlbumEditingFrontEvent
		do: [ :event | aManager closeWindow ].

	anEditor text: (contents ifNil: [self background paint color asString]).
	anEditor requestFocus.
	anEditor selecter
		all;
		apply.

	anEditor whenSaveRequestedDo: [ :event |
		event unacceptedEdits
			ifTrue: [
				| newColor |
				newColor := OpalCompiler new
					            source: event currentTarget text asString;
					            failBlock: [ :err | ^ nil ];
					            evaluate.
				newColor ifNotNil: [ event accepted: true ] ] ].
	anEditor whenSaveAcceptedDo: [ :event |
		| newColor |
		newColor := OpalCompiler new
			            source: event currentTarget text asString;
			            evaluate.
		self background: newColor ]
]

{ #category : #'t - element with content editor' }
ToElementWithEditor >> newEditorForManager: aManager [

	^ ToAlbum new
		  extent: 100 @ 100;
		  withSaveCapability;
		  yourself
]

{ #category : #'t - element with content editor' }
ToElementWithEditor >> onInstalledEditorManager: aManager [


]

{ #category : #'t - element with content editor' }
ToElementWithEditor >> onUninstalledEditorManager: aManager [

	
]
