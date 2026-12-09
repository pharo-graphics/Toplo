Class {
	#name : #ToSpaceSkinStateApplicationPhaseTest,
	#superclass : #ToTestCaseWithSpace,
	#category : #'Toplo-Tests-Core-SpaceFrame'
}

{ #category : #tests }
ToSpaceSkinStateApplicationPhaseTest >> testSettleAfterDetachedElementEnqueuesStateAndReattaches [

	| e disabledCount |
	e := ToElement new.
	space deferAndSettle: [ space root addChild: e ].

	disabledCount := 0.
	e addEventHandlerOn: ToDisabledSkinEvent do: [
		disabledCount := disabledCount + 1 ].
	space defer: [
		space root detachChild: e.
		e disable.
		space root attachChild: e at: 1 ].
	self assert: (space settleForMilliseconds: 2000).
	self assert: disabledCount equals: 1.
	self deny: e hasEnqueuedStates.
	self deny: space phasesManager needSkinStateApplicationPass
]

{ #category : #tests }
ToSpaceSkinStateApplicationPhaseTest >> testSettleAfterDetachedElementRequestsNewSkinAndReattaches [

	| e newSkin |
	e := ToElement new.
	space deferAndSettle: [ space root addChild: e ].

	newSkin := ToRawSkin new.
	space defer: [
		space root detachChild: e.
		e defaultSkin: newSkin.
		space root attachChild: e at: 1 ].
	self assert: (space settleForMilliseconds: 2000).
	self assert: e skinManager installedSkin identicalTo: newSkin.
	self deny: e hasNewSkinRequested.
	self deny: space phasesManager needSkinInstallPass
]

{ #category : #tests }
ToSpaceSkinStateApplicationPhaseTest >> testSettleWhenSkinEventEnqueuesStateOnEarlierSibling [

	| e1 e2 disabledCount |
	e1 := ToElement new.
	e2 := ToElement new.
	space deferAndSettle: [ space root addChild: e1; addChild: e2 ].

	disabledCount := 0.
	e1 addEventHandlerOn: ToDisabledSkinEvent do: [
		disabledCount := disabledCount + 1 ].
	e2 addEventHandlerOn: ToHoveredSkinEvent do: [ e1 disable ].
	space defer: [
		e2 skinManager enqueueTransientState: ToHoveredSkinEvent new for: e2 ].
	self assert: (space settleForMilliseconds: 2000).
	self assert: disabledCount equals: 1.
	self deny: e1 hasEnqueuedStates.
	self deny: space phasesManager needSkinStateApplicationPass
]

{ #category : #tests }
ToSpaceSkinStateApplicationPhaseTest >> testSettleWhenSkinEventEnqueuesStateOnSameElement [

	| e leftCount |
	e := ToElement new.
	space deferAndSettle: [ space root addChild: e ].

	leftCount := 0.
	e addEventHandlerOn: ToLeftSkinEvent do: [
		leftCount := leftCount + 1 ].
	e addEventHandlerOn: ToHoveredSkinEvent do: [
		e skinManager enqueueTransientState: ToLeftSkinEvent new for: e ].
	space defer: [
		e skinManager enqueueTransientState: ToHoveredSkinEvent new for: e ].
	self assert: (space settleForMilliseconds: 2000).
	self assert: leftCount equals: 1.
	self deny: e hasEnqueuedStates.
	self deny: space phasesManager needSkinStateApplicationPass
]

{ #category : #tests }
ToSpaceSkinStateApplicationPhaseTest >> testStartSkinPhases [

	" before the element is added in space, its space frame phases remain unchanged "
	space checkToploPhases.
	self assert: (space frame phases anySatisfy: [ :p |
			 p isKindOf: ToSpaceSkinInstallerPhase ]).
	self assert: (space frame phases anySatisfy: [ :p |
			 p isKindOf: ToSpaceSkinStateApplicationPhase ])
]

{ #category : #tests }
ToSpaceSkinStateApplicationPhaseTest >> testStartStopSkinStatePhases [

	| nb stopped |
	space checkToploPhases.
	nb := space frame phases size.
	stopped := false.
	space addEventHandlerOn: ToSpacePhasesStopped doOnce: [
		stopped := true.
		" The skin specific phase is removed "
		self assert: space frame phases size equals: nb - 3.
		self assert: (space frame phases noneSatisfy: [ :p |
				 p isKindOf: ToSpaceSkinStateApplicationPhase ]).
		self assert: (space frame phases noneSatisfy: [ :p |
				 p isKindOf: ToSpaceSkinInstallerPhase ]) ].

	space stopToploPhases.
	self assert: stopped
]
