Class {
	#name : #ToElementInitializeEventHandler,
	#superclass : #BlCustomEventHandler,
	#instVars : [
		'addedToSceneGraph'
	],
	#category : #'Toplo-Core'
}

{ #category : #'event handling' }
ToElementInitializeEventHandler >> elementAddedToParentEvent: anEvent [
	"A handler can remove my element while it is added, such as the popup window of a select element that is removed when it receives the focus."

	| target |
	target := anEvent currentTarget.
	target parentDo: [ :parent | parent isDisabled ifTrue: [ target enabled: false ] ]
]

{ #category : #'event handling' }
ToElementInitializeEventHandler >> elementAddedToSceneGraphEvent: anEvent [

	| target |
	addedToSceneGraph ifTrue: [ ^ self ].
	addedToSceneGraph := true.
	target := anEvent currentTarget.
	target prepareConfiguration.
	target applyConfiguration.
	target ensuredSkinManager requestNewSkinIn: target.
	target spaceDo: [ :sp | sp checkToploPhases ].
	target dispatchEvent: ToAddedToSpaceEvent new
]

{ #category : #'event handling' }
ToElementInitializeEventHandler >> elementRemovedFromSceneGraphEvent: anEvent [

	addedToSceneGraph := false.
	anEvent currentTarget dispatchEvent: ToRemovedFromSpaceEvent new
]

{ #category : #'api - accessing' }
ToElementInitializeEventHandler >> eventsToHandle [

	^ {
		  BlElementAddedToSceneGraphEvent.
		  BlElementRemovedFromSceneGraphEvent.
		  BlElementAddedToParentEvent }
]

{ #category : #'api - hooks' }
ToElementInitializeEventHandler >> onInstalledIn: anElement [

	super onInstalledIn: anElement.
	addedToSceneGraph := false
]
