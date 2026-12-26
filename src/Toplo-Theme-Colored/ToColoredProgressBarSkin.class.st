"
I am the skin of the progress bars in the colored themes. I fill the part already done with the token `color-progress`.

## Examples

```
ToColoredProgressBarSkin instanceDefault
```

## Design Rationale

- My superclass takes `color-primary`, which is also the color of the marks and of the primary buttons. With a token of its own, a theme can choose a lighter color for the progress only.

## Usage

`ToProgressBar>>newColoredSkin` creates me, at the request of `ToColoredTheme>>newSkinFor:`.
"
Class {
	#name : #ToColoredProgressBarSkin,
	#superclass : #ToProgressBarSkin,
	#category : #'Toplo-Theme-Colored'
}

{ #category : #instances }
ToColoredProgressBarSkin class >> instanceDefault [

	<sampleInstance>
	^ self new
]

{ #category : #'event handling' }
ToColoredProgressBarSkin >> installSkinEvent: anEvent [

	super installSkinEvent: anEvent.
	anEvent elementDo: [ :e | e progressBar background: (e valueOfTokenNamed: #'color-progress') ]
]
