Class {
	#name : #ToRegisteredActionLink,
	#superclass : #Object,
	#instVars : [
		'actionLink',
		'handlers'
	],
	#category : #'Toplo-Core-WidgetLink'
}

{ #category : #accessing }
ToRegisteredActionLink >> actionLink [

	^ actionLink
]

{ #category : #initialization }
ToRegisteredActionLink >> initialize [ 

	super initialize.
	handlers := OrderedCollection new
]

{ #category : #'registering / unregistering' }
ToRegisteredActionLink >> registerActionLink: anActionLink inPool: anActionLinkPool [

	actionLink := anActionLink.
	handlers add: (anActionLink addEventHandlerOn: ToActionRunnedEvent do: [ :evt | evt sendTo: anActionLinkPool ]).
	handlers add: (anActionLink addEventHandlerOn: ToActionRunRequest do: [ :evt | evt sendTo: anActionLinkPool ])
]

{ #category : #'registering / unregistering' }
ToRegisteredActionLink >> unregisterActionLinkFromPool: anActionLinkPool [

	handlers do: [ :h | actionLink removeEventHandler: h ].
	handlers removeAll.
	actionLink := nil
]
