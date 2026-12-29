"
I am the event handler that links a badge to its reference element, because the badge is not a child of this element.

## Examples

```
ToBadgedElementEventHandler instanceDefault
```

## Usage

1. `ToBaseBadge>>attachToElement:` creates me with the badge and installs me in the reference element. I then give this element to the badge, and add the badge to the root of the space if there is one.
2. I add the badge to the space when the element is added to one, and remove it when the element is removed.
3. I request the layout of the badge when the element moves or changes its extent.
4. On a `ToBadgeDetachedEvent` for my badge, I remove the badge and uninstall myself. I ignore the event when it is for another badge, because an element can have several ones, each with its own handler.
"
Class {
	#name : #ToBadgedElementEventHandler,
	#superclass : #BlCustomEventHandler,
	#instVars : [
		'badge'
	],
	#category : #'Toplo-Widget-Float'
}

{ #category : #instances }
ToBadgedElementEventHandler class >> instanceDefault [

	<sampleInstance>
	^ self new
		  badge: ToNumericalBadge instanceDefault;
		  yourself
]

{ #category : #accessing }
ToBadgedElementEventHandler >> badge: aBadge [

	badge := aBadge
]

{ #category : #'event handling' }
ToBadgedElementEventHandler >> badgeDetachedEvent: anEvent [

	anEvent badge = badge ifFalse: [ ^ self ].
	badge isAttachedToSceneGraph ifTrue: [ badge removeFromParent ].
	anEvent currentTarget removeEventHandler: self.
	badge referenceElement: nil.
	badge := nil
]

{ #category : #'event handling' }
ToBadgedElementEventHandler >> elementAddedToSceneGraphEvent: anEvent [

	badge isAttachedToSceneGraph ifFalse: [
		anEvent currentTarget space root addChild: badge ]
]

{ #category : #'event handling' }
ToBadgedElementEventHandler >> elementExtentChangedEvent: anEvent [

	badge requestLayout
]

{ #category : #'event handling' }
ToBadgedElementEventHandler >> elementPositionChangedEvent: anEvent [

	badge requestLayout
]

{ #category : #'event handling' }
ToBadgedElementEventHandler >> elementRemovedFromSceneGraphEvent: anEvent [

	badge isAttachedToSceneGraph ifFalse: [ ^ self ].
	badge removeFromParent
]

{ #category : #'api - accessing' }
ToBadgedElementEventHandler >> eventsToHandle [

	^ {
		  BlElementPositionChangedEvent.
		  BlElementExtentChangedEvent.
		  BlElementAddedToSceneGraphEvent.
		  BlElementRemovedFromSceneGraphEvent.
		  ToBadgeDetachedEvent }
]

{ #category : #'api - hooks' }
ToBadgedElementEventHandler >> onInstalledIn: anElement [

	super onInstalledIn: anElement.
	badge referenceElement: anElement.
	anElement isAttachedToSceneGraph ifTrue: [
		anElement space root addChild: badge ]
]
