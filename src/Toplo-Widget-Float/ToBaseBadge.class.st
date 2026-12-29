"
I am the abstract badge: a small mark over the top right corner of an element, such as a number of messages on a button. See `ToAnchoredElement` for the placement and the offset.

## Examples

```
ToBaseBadge exampleBadges
```

## Design Rationale

- I am a child of the root of the space, and not of my reference element. So I can go over its edges without being clipped, and any `BlElement` can have a badge.
- Since I am not its child, a `ToBadgedElementEventHandler` installed in the reference element adds me to the space and removes me from it with the element, and asks for my layout when the element moves or changes its extent.
- The theme gives the labels in me their font size and color, with the tokens `badge-font-size` and `badge-text-foreground`, and my padding with `badge-horizontal-gap`.

## Usage

1. A client creates an instance of one of my subclasses and sends `attachToElement:`, before or after the element is in a space.
2. `isAttached` answers true as soon as I have a reference element, even when I am not displayed because this element is in no space.
3. `detachFromElement` dispatches a `ToBadgeDetachedEvent` in the reference element, whose handler removes me. Send it only to a badge that is attached.
"
Class {
	#name : #ToBaseBadge,
	#superclass : #ToAnchoredElement,
	#category : #'Toplo-Widget-Float'
}

{ #category : #examples }
ToBaseBadge class >> exampleBadges [
	"A numerical, a labelled and a composite badge, each on an element."

	<example>
	| space |
	space := BlSpace new.
	space extent: 480 @ 150.
	space root layout: (BlLinearLayout horizontal cellSpacing: 60).
	space root padding: (BlInsets all: 40).
	{
		ToNumericalBadge.
		ToLabelledBadge.
		ToCompositeBadge } do: [ :each |
			| reference |
			reference := ToElement new.
			reference
				extent: 60 @ 60;
				border: (BlBorder paint: Color gray width: 1).
			each instanceDefault attachToElement: reference.
			space root addChild: reference ].
	space show.
	^ space
]

{ #category : #initialization }
ToBaseBadge class >> initializeToRawTheme: aTheme [

	<toploThemeInstallerFor: #ToRawTheme>
	aTheme addTokenNamed: #'badge-horizontal-gap' withValue: 4.
	aTheme addTokenNamed: #'badge-font-size' withValue: 12.
	aTheme addTokenNamed: #'badge-text-foreground' withValue: Color white.

	aTheme
		select: (self asTypeSelector exact: false)
		style: [ " install the font and the text foreground for a label in a badge "
				aTheme when: ToInstallSkinEvent do: [ :e |
						e
							addTokenNamed: #'font-size'
							withValue: (e valueOfTokenNamed: #'badge-font-size').
						e
							addTokenNamed: #'color-text'
							withValue: (e valueOfTokenNamed: #'badge-text-foreground') ].
				aTheme
					when: ToInstallSkinEvent
					write: (aTheme property: #padding)
					with: [ :e |
						BlInsets horizontal:
							(e valueOfTokenNamed: #'badge-horizontal-gap') ] ]
]

{ #category : #instances }
ToBaseBadge class >> instanceDefault [
	"When I am abstract, I answer an instance of one of my subclasses."

	<sampleInstance>
	^ self isAbstract
		  ifTrue: [ ToLabelledBadge instanceDefault ]
		  ifFalse: [ self new ]
]

{ #category : #testing }
ToBaseBadge class >> isAbstract [

	^ self == ToBaseBadge
]

{ #category : #'attaching  / detaching' }
ToBaseBadge >> attachToElement: anElement [

	self constraintsDo: [ :c | c ignoreByLayout ].
	anElement addEventHandler: (ToBadgedElementEventHandler new
			 badge: self;
			 yourself)
]

{ #category : #accessing }
ToBaseBadge >> builder: aValuable [

	aValuable value: self
]

{ #category : #initialization }
ToBaseBadge >> defaultOffset [

	^ 10 @ 10
]

{ #category : #initialization }
ToBaseBadge >> defaultPlacement [ 

	^ ToAnchoredAtTopRight new
]

{ #category : #'attaching  / detaching' }
ToBaseBadge >> detachFromElement [

	self referenceElement dispatchEvent: (ToBadgeDetachedEvent new
			 badge: self;
			 yourself).
	self constraintsDo: [ :c | c accountByLayout ]. 

]

{ #category : #'attaching  / detaching' }
ToBaseBadge >> isAttached [

	^ self referenceElement isNotNil
]
