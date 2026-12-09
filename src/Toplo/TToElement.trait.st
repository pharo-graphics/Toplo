Trait {
	#name : #TToElement,
	#category : #'Toplo-Core'
}

{ #category : #'t - toElement' }
TToElement >> attachSpace [
	"Resume skin passes requested while temporarily detached (e.g. BlInfiniteElement),
	where Bloc sends #attachSpace without dispatching BlElementAddedToSceneGraphEvent."

	| wasDetached |
	wasDetached := self isDetachedFromSceneGraph.
	super attachSpace.
	wasDetached ifTrue: [
		self skinManagerDo: [ :sm | sm requestPendingPassesIn: self space ] ]
]

{ #category : #'t - toElement' }
TToElement >> initializeForToplo [

	self ensureCanManageToploSkin
]

{ #category : #'t - toElement' }
TToElement >> installedSkinStateGenerator [

	^ self eventDispatcher handlers
		  detect: [ :h | h isKindOf: ToSkinStateGenerator ]
		  ifNone: [ ]
]

{ #category : #'t - toElement' }
TToElement >> menuPaneDo: aBlock [
	" introduced for compatibility with the popup window manager API"

	self flag: 'Check how to remove that'
]

{ #category : #'instance creation' }
TToElement >> newScrollableParent [

	^ ToScrollableElement new
]
