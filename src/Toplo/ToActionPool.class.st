"
I hold the actions of an element, and tell it with a `ToActionPoolRunnedEvent` when all of them have run. A menu item waits for this event to close its window.

A run begins with the first action that runs, and ends when each action registered at this time has run once. `remainingActionLinks` holds the ones that I still wait for. It is empty between two runs.
"
Class {
	#name : #ToActionPool,
	#superclass : #Object,
	#instVars : [
		'holder',
		'runCount',
		'registeredActionLinks',
		'remainingActionLinks'
	],
	#category : #'Toplo-Core-WidgetLink'
}

{ #category : #accessing }
ToActionPool >> actionLinks [ 

	^ registeredActionLinks collect: [ :ral | ral actionLink ]
]

{ #category : #'private - running' }
ToActionPool >> actionRunRequest: anEvent [

	remainingActionLinks ifEmpty: [ remainingActionLinks := self actionLinks ]
]

{ #category : #'private - running' }
ToActionPool >> actionRunnedEvent: anEvent [

	self stopWaitingFor: anEvent actionLink
]

{ #category : #'private - running' }
ToActionPool >> allActionsAreRunned [

	^ remainingActionLinks isEmpty
]

{ #category : #accessing }
ToActionPool >> holder [

	^ holder 
]

{ #category : #accessing }
ToActionPool >> holder: anElement [

	holder := anElement
]

{ #category : #initialization }
ToActionPool >> initialize [

	super initialize.
	registeredActionLinks := IdentitySet new.
	remainingActionLinks := IdentitySet new.
	runCount := 0
]

{ #category : #'private - running' }
ToActionPool >> notifyActionPoolRunned [

	runCount := runCount + 1.

	holder ifNotNil: [ :h |
		h dispatchEvent: (ToActionPoolRunnedEvent new
			 sourceActionLinkPool: self;
			 yourself) ]
]

{ #category : #'adding / removing' }
ToActionPool >> registerActionLink: anActionLink [

	| registered |
	registered := ToRegisteredActionLink new.
	registered registerActionLink: anActionLink inPool: self.
	registeredActionLinks add: registered
]

{ #category : #accessing }
ToActionPool >> registeredActionLinks [ 

	^ registeredActionLinks 
]

{ #category : #accessing }
ToActionPool >> runCount [

	^ runCount
]

{ #category : #accessing }
ToActionPool >> runCount: anObject [

	runCount := anObject
]

{ #category : #'private - running' }
ToActionPool >> stopWaitingFor: anActionLink [
	"The action is not among the remaining ones when it already ran, for example because it ran itself again."

	remainingActionLinks
		remove: anActionLink ifAbsent: [ ^ self ];
		ifEmpty: [ self notifyActionPoolRunned ]
]

{ #category : #'adding / removing' }
ToActionPool >> unregisterActionLink: anActionLink [

	| registered |
	registered := self registeredActionLinks detect: [ :ral | ral actionLink = anActionLink ].
	registered unregisterActionLinkFromPool: self.
	registeredActionLinks remove: registered.
	self stopWaitingFor: anActionLink
]
