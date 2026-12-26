"
I am a badge showing a short text, given with `labelText:`. My tooltip shows the same text. See `ToBaseBadge` for the rest.

## Examples

```
ToBaseBadge exampleBadges
```
"
Class {
	#name : #ToLabelledBadge,
	#superclass : #ToBadge,
	#instVars : [
		'label'
	],
	#category : #'Toplo-Widget-Float'
}

{ #category : #instances }
ToLabelledBadge class >> instanceDefault [

	<sampleInstance>
	^ self new
		  labelText: 'new';
		  yourself
]

{ #category : #initialization }
ToLabelledBadge >> initialize [

	super initialize.
	label := ToLabel text: ''.
	label constraintsDo: [ :c |
			c frame horizontal alignCenter.
			c frame vertical alignCenter ].
	self builder: [ :inner | inner addChild: label ].
	self tooltipBuilder: [ :window :request |
		window root addChild: (ToLabel text: label text copy) ]
]

{ #category : #accessing }
ToLabelledBadge >> label [

	^ label
]

{ #category : #accessing }
ToLabelledBadge >> labelText: aTextOrString [

	self label text: aTextOrString
]
