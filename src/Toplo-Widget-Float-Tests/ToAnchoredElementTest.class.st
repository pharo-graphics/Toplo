"
I am the abstract test of the elements placed over another one. I open a reference element of 200 @ 100 at 100 @ 50, over which my subclasses put a float or a badge.
"
Class {
	#name : #ToAnchoredElementTest,
	#superclass : #ToTestCaseWithSpace,
	#instVars : [
		'reference',
		'previousTheme'
	],
	#category : #'Toplo-Widget-Float-Tests'
}

{ #category : #testing }
ToAnchoredElementTest class >> isAbstract [

	^ self == ToAnchoredElementTest
]

{ #category : #helpers }
ToAnchoredElementTest >> attach: anAnchoredElement [

	space deferAndSettle: [ anAnchoredElement attachToElement: reference ]
]

{ #category : #helpers }
ToAnchoredElementTest >> positionOf: anElement [

	| bounds |
	bounds := anElement boundsInSpace.
	^ bounds left @ bounds top
]

{ #category : #running }
ToAnchoredElementTest >> setUp [
	"The raw theme gives the badges a known extent, whatever the current theme is."

	super setUp.
	previousTheme := Toplo lastInstalledTheme.
	reference := ToElement new
		             extent: 200 @ 100;
		             position: 100 @ 50;
		             yourself.
	space deferAndSettle: [
		space toTheme: ToRawTheme new.
		space extent: 500 @ 400.
		space root addChild: reference ]
]

{ #category : #running }
ToAnchoredElementTest >> tearDown [

	Toplo lastInstalledTheme: previousTheme.
	super tearDown
]
