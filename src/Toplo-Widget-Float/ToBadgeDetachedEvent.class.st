"
I am the event telling the reference element of a badge that the badge is detached.

## Examples

```
ToBadgeDetachedEvent instanceDefault
```

## Design Rationale

- The badge does not know its `ToBadgedElementEventHandler`. With an event, it reaches the handler through the element, and other handlers can listen to it.

## Usage

`ToBaseBadge>>detachFromElement` creates me and dispatches me in the reference element. `ToBadgedElementEventHandler>>badgeDetachedEvent:` receives me.
"
Class {
	#name : #ToBadgeDetachedEvent,
	#superclass : #BlEvent,
	#instVars : [
		'badge'
	],
	#category : #'Toplo-Widget-Float'
}

{ #category : #instances }
ToBadgeDetachedEvent class >> instanceDefault [

	<sampleInstance>
	^ self new
		  badge: ToNumericalBadge instanceDefault;
		  yourself
]

{ #category : #accessing }
ToBadgeDetachedEvent >> badge [

	^ badge
]

{ #category : #accessing }
ToBadgeDetachedEvent >> badge: aBadge [

	badge := aBadge
]

{ #category : #sending }
ToBadgeDetachedEvent >> sendTo: anObject [

	anObject badgeDetachedEvent: self 
]
