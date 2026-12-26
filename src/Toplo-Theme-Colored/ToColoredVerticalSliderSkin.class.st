"
I am the skin of the vertical sliders in the colored themes. `TToColoredSliderSkin` explains the colors.

## Examples

```
ToColoredVerticalSliderSkin instanceDefault
```

## Usage

`ToBasicVerticalSlider>>newColoredSkin` creates me, at the request of `ToColoredTheme>>newSkinFor:`.
"
Class {
	#name : #ToColoredVerticalSliderSkin,
	#superclass : #ToBasicVerticalSliderSkin,
	#traits : 'TToColoredSliderSkin',
	#classTraits : 'TToColoredSliderSkin classTrait',
	#category : #'Toplo-Theme-Colored'
}

{ #category : #instances }
ToColoredVerticalSliderSkin class >> instanceDefault [

	<sampleInstance>
	^ self new
]
