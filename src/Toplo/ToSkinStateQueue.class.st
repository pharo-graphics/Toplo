Class {
	#name : #ToSkinStateQueue,
	#superclass : #Object,
	#instVars : [
		'nextStates',
		'intrinsicState',
		'installState'
	],
	#category : #'Toplo-Core-States'
}

{ #category : #'state application' }
ToSkinStateQueue >> applyEnqueuedStatesFor: anElement [

	| statesToApply |
	nextStates ifEmpty: [ ^ self ].
	"Snapshot and clear beforehand so states enqueued during dispatch are
	preserved for the next pass instead of wiped afterward."
	statesToApply := nextStates copy.
	self resetStates.
	statesToApply do: [ :nextInQueue |
		nextInQueue applyOn: anElement fromQueue: self ]
]

{ #category : #'instinsic state accessing' }
ToSkinStateQueue >> checkedSkinEvent: aCheckedSkinEvent in: anElement [

	intrinsicState checkedSkinEvent: aCheckedSkinEvent.
	self enqueueIntrinsicStateFor: anElement
]

{ #category : #'instinsic state accessing' }
ToSkinStateQueue >> enabledSkinEvent: aSkinEvent in: anElement [

	intrinsicState enabledSkinEvent: aSkinEvent.
	self enqueueIntrinsicStateFor: anElement
]

{ #category : #adding }
ToSkinStateQueue >> enqueueInstallStateFor: anElement [

	installState ifNotNil: [ ^ ToInstallStateAlreadyQueuedError signal ].
	installState := ToInstallState instance.
	intrinsicState enabledSkinEvent: anElement newEnabledSkinEvent.
	nextStates add: installState.
	self enqueueIntrinsicStateFor: anElement
]

{ #category : #adding }
ToSkinStateQueue >> enqueueIntrinsicStateFor: anElement [
	" if an install state is not applied then don't enqueue it now,
	it will be enqueued properly on the next install state enqueuing "

	intrinsicState enqueued ifTrue: [ ^ self ].
	installState ifNil: [ ^ self ].
	"Flag it first: the pulse can apply it, and remove the flag, as soon as it is enqueued"
	intrinsicState enqueued: true.
	self enqueueState: intrinsicState for: anElement
]

{ #category : #adding }
ToSkinStateQueue >> enqueueState: aState for: anElement [

	nextStates add: aState.
	anElement spaceDo: [ :sp | sp requestSkinStateApplicationPass ]
]

{ #category : #adding }
ToSkinStateQueue >> enqueueTransientState: aState for: anElement [
	" if an install state is not applied then just ignore a transient state "

	installState ifNil: [ ^ self ].
	self enqueueState: aState for: anElement
]

{ #category : #adding }
ToSkinStateQueue >> enqueueUninstallStateFor: anElement [
	" uninstall state required  "

	installState ifNil: [ ^ ToInstallStateNotQueuedError signal ].
	"self applyEnqueuedStatesFor: anElement."
	installState := nil.
	self resetStates.
	self resetIntrinsicState.
	" store the uninstall state "
	self enqueueState: ToUninstallState instance for: anElement.
	" do not wait the next pulse to ensure the uninstallation is done here.
	In case of theme switch, this must be done here to ensure that selection 
	in list are correctly updated according the new theme"
	self applyEnqueuedStatesFor: anElement
]

{ #category : #'instinsic state accessing' }
ToSkinStateQueue >> focusedSkinEvent: aSkinEvent in: anElement [

	intrinsicState focusedSkinEvent: aSkinEvent.
	self enqueueIntrinsicStateFor: anElement
]

{ #category : #initialization }
ToSkinStateQueue >> initialize [

	super initialize.
	nextStates := OrderedCollection new.
	intrinsicState := ToIntrinsicState new
]

{ #category : #accessing }
ToSkinStateQueue >> nextStates [

	^ nextStates
]

{ #category : #'instinsic state accessing' }
ToSkinStateQueue >> resetIntrinsicState [ 

	intrinsicState reset
]

{ #category : #accessing }
ToSkinStateQueue >> resetStates [

	nextStates reset
]

{ #category : #'instinsic state accessing' }
ToSkinStateQueue >> selectedSkinEvent: aSelectionEvent in: anElement [

	intrinsicState selectedSkinEvent: aSelectionEvent.
	self enqueueIntrinsicStateFor: anElement
]
