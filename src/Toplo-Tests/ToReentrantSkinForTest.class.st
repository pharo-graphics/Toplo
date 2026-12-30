"
I am a skin that asks its element to install its new skin while I am being installed.
I reproduce a pulse of the space that interrupts the installation of a skin.
"
Class {
	#name : #ToReentrantSkinForTest,
	#superclass : #ToRawSkin,
	#category : #'Toplo-Tests-Core-Theme'
}

{ #category : #'api - hooks' }
ToReentrantSkinForTest >> onInstalledIn: anElement [

	super onInstalledIn: anElement.
	anElement skinManager installNewSkinIn: anElement
]
