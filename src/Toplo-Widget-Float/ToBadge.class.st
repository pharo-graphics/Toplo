"
I am a red badge with round ends. `ToNumericalBadge` shows a number in me, and `ToLabelledBadge` a text. See `ToBaseBadge` for the way I am attached to an element.

## Examples

```
ToBaseBadge exampleBadges
```

## Implementation Notes

- My corner radius is half of my height, so I update my geometry in `onMeasure:` when my height changes. With my minimal width of 16, a badge with one digit is a disc.
"
Class {
	#name : #ToBadge,
	#superclass : #ToBaseBadge,
	#category : #'Toplo-Widget-Float'
}

{ #category : #initialization }
ToBadge >> defaultBackground [

	^ Color red
]

{ #category : #initialization }
ToBadge >> defaultMinWidth [

	^ 16
]

{ #category : #initialization }
ToBadge >> initialize [

	super initialize.
	self minWidth: self defaultMinWidth.
	self background: self defaultBackground 
]

{ #category : #layout }
ToBadge >> onMeasure: anExtentMeasurementSpec [

	| prevHeight |
	prevHeight := self measuredHeight.
	super onMeasure: anExtentMeasurementSpec.
	prevHeight ~= self measuredHeight ifFalse: [ ^ self ].
	self geometry: (BlRoundedRectangleGeometry cornerRadius:
			 self measuredHeight - self margin height / 2)
]
