"
I am what the skins of the horizontal and vertical sliders have in common in the colored themes. I fill the button of a slider with the token `color-progress`, as the progress bars, and draw its outline.

## Examples

```
ToColoredHorizontalSliderSkin instanceDefault
```

## Design Rationale

- I am a trait because the skins of the two sliders only share `ToRawSkin`.
- The outline keeps the button visible on the track in the themes whose progress color is pale.

## Usage

A skin of a slider uses me. I give its border back to the button when I am uninstalled, because the skins of the other themes do not write it.
"
Trait {
	#name : #TToColoredSliderSkin,
	#instVars : [
		'previousBorder'
	],
	#category : #'Toplo-Theme-Colored'
}

{ #category : #'event handling' }
TToColoredSliderSkin >> installSkinEvent: anEvent [

	super installSkinEvent: anEvent.
	anEvent elementDo: [ :e |
		previousBorder := e sliderKnob border.
		e sliderKnob background: (e valueOfTokenNamed: #'color-progress').
		e sliderKnob border: (BlBorder paint: (e valueOfTokenNamed: #'border-paint') width: 1) ]
]

{ #category : #'api - hooks' }
TToColoredSliderSkin >> onUninstalledIn: anElement [

	super onUninstalledIn: anElement.
	previousBorder ifNotNil: [ :border | anElement sliderKnob border: border ]
]
