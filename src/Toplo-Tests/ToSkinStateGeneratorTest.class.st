Class {
	#name : #ToSkinStateGeneratorTest,
	#superclass : #ToTestCaseWithSpace,
	#category : #'Toplo-Tests-Core-States'
}

{ #category : #'instance creation' }
ToSkinStateGeneratorTest >> newElementInSpace [

	| e |
	e := ToElement new.
	self deny: e skinManager newSkinRequested.
	e defaultSkin: ToRawSkin new.
	space deferAndSettle: [ space root addChild: e ].
	self deny: e skinManager newSkinRequested.
	^ e
]

{ #category : #tests }
ToSkinStateGeneratorTest >> testGenerateCheckStateFromEvent [

	| e evt nextStates nextStatesSize |
	e := self newElementInSpace.

	nextStates := e skinManager skinStateQueue nextStates.

	nextStatesSize := nextStates size.

	evt := ToCheckableCheckEvent checked: false.

	self assert: nextStates size equals: nextStatesSize.

	e dispatchEvent: evt.
	self assert: nextStates size equals: nextStatesSize + 1.

	nextStatesSize := nextStates size.

	evt := ToCheckableCheckEvent checked: false.
	e dispatchEvent: evt.

	" no changed since the intrinsicState is already enqueued "
	self assert: nextStates size equals: nextStatesSize.

	evt := ToCheckableCheckEvent checked: true.
	e dispatchEvent: evt.
	self assert: nextStates size equals: nextStatesSize
]

{ #category : #tests }
ToSkinStateGeneratorTest >> testGenerateClickedStateFromEvent [

	| e evt nextStates nextStatesSize |
	e := self newElementInSpace.

	evt := BlMouseButton primary clickEventClass new button:
		       BlMouseButton primary.

	nextStates := e skinManager skinStateQueue nextStates.
	nextStatesSize := nextStates size.

	e dispatchEvent: evt.
	self assert: nextStates size equals: nextStatesSize + 1.


	evt := BlMouseButton primary clickEventClass new button:
		       BlMouseButton primary.

	e dispatchEvent: evt.
	self assert: nextStates size equals: nextStatesSize + 2
]

{ #category : #tests }
ToSkinStateGeneratorTest >> testGenerateHoveredStateFromEvent [

	| e evt nextStates nextStatesSize |
	e := self newElementInSpace.

	evt := BlMouseEnterEvent new.

	nextStates := e skinManager skinStateQueue nextStates.
	nextStatesSize := nextStates size.

	e dispatchEvent: evt.
	self assert: nextStates size equals: nextStatesSize + 1.

	evt := BlMouseEnterEvent new.

	e dispatchEvent: evt.
	self assert: nextStates size equals: nextStatesSize + 2.

	evt := BlMouseLeaveEvent new.

	e dispatchEvent: evt.

	self assert: nextStates size equals: nextStatesSize + 3
]

{ #category : #tests }
ToSkinStateGeneratorTest >> testMouseDownOnAnElementThatAnotherHandlerRemoved [
	"The handlers of an element run in any order, so the one that removes the element can be the first"

	| element |
	element := self newElementInSpace.
	space deferAndSettle: [ element removeFromParent ].
	element installedSkinStateGenerator mouseDownEvent: (BlMouseDownEvent primary
		 target: element;
		 yourself)
]

{ #category : #tests }
ToSkinStateGeneratorTest >> testOnInstalledIn [

	| e h |
	e := ToElement new.
	h := e eventDispatcher handlers
		     detect: [ :handler | handler isKindOf: ToSkinStateGenerator ]
		     ifNone: [  ].
	self assert: h isNotNil.
	self assert: h target identicalTo: e.

	space deferAndSettle: [ space root addChild: e ]
]

{ #category : #tests }
ToSkinStateGeneratorTest >> testOnUninstalledIn [

	self testOnInstalledIn
]

{ #category : #tests }
ToSkinStateGeneratorTest >> testTarget [

	| e gen |
	e := ToElement new.
	gen := e eventDispatcher handlers detect: [ :h |
		       h isKindOf: ToSkinStateGenerator ] ifNone: [].
	self assert: gen isNotNil.

	space deferAndSettle: [ space root addChild: e ].
	gen := e eventDispatcher handlers detect: [ :h |
		       h isKindOf: ToSkinStateGenerator ].
	self assert: gen isNotNil.
	self assert: gen target identicalTo: e
]

{ #category : #tests }
ToSkinStateGeneratorTest >> testWantsEvent [

	| e gen  |
	e := ToElement new.
	space deferAndSettle: [ space root addChild: e ].
	self assert: e isEnabled.
	gen := e eventDispatcher handlers detect: [ :h |
		       h isKindOf: ToSkinStateGenerator ].
	gen eventsToHandle do: [ :cC |
		self assert: (gen wantsEvent: (cC new currentTarget: e)) ].

	space deferAndSettle: [ e disable ].
	self deny: e isEnabled.
	gen eventsToHandle do: [ :cC | self assert: (gen wantsEvent: (cC new currentTarget: e)) ].
]
