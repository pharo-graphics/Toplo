"
I am the skin of the progress circles in the colored themes. I draw the part already done with the token `color-progress`, for the reason given in `ToColoredProgressBarSkin`.

## Examples

```
ToColoredProgressCircleSkin instanceDefault
```

## Design Rationale

- The circle builds its borders each time its extent changes. So I set the token it reads, instead of writing the border.

## Usage

`ToProgressCircle>>newColoredSkin` creates me, at the request of `ToColoredTheme>>newSkinFor:`.
"
Class {
	#name : #ToColoredProgressCircleSkin,
	#superclass : #ToProgressCircleSkin,
	#category : #'Toplo-Theme-Colored'
}

{ #category : #instances }
ToColoredProgressCircleSkin class >> instanceDefault [

	<sampleInstance>
	^ self new
]

{ #category : #'event handling' }
ToColoredProgressCircleSkin >> installSkinEvent: anEvent [

	super installSkinEvent: anEvent.
	anEvent elementDo: [ :e |
		e addTokenNamed: #progressCircleProgressBarBackground withValue: (e valueOfTokenNamed: #'color-progress').
		e resizeProgressBar ]
]
