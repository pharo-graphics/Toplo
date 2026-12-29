"
I am a badge made of other badges in a row, to put several ones at the same place of an element. See `ToBaseBadge` for the rest.

## Examples

```
ToBaseBadge exampleBadges
```

## Usage

Add badges to me with `addChild:`, then attach me. The badges inside me must not be attached to an element.
"
Class {
	#name : #ToCompositeBadge,
	#superclass : #ToBaseBadge,
	#traits : 'TToOrientable',
	#classTraits : 'TToOrientable classTrait',
	#category : #'Toplo-Widget-Float'
}

{ #category : #instances }
ToCompositeBadge class >> instanceDefault [
	"A number followed by a text."

	<sampleInstance>
	^ self new
		  addChild: ToNumericalBadge instanceDefault;
		  addChild: ToLabelledBadge instanceDefault;
		  yourself
]

{ #category : #initialization }
ToCompositeBadge >> initialize [ 

	super initialize.
	self layout: BlLinearLayout horizontal.
	self fitContent
]
