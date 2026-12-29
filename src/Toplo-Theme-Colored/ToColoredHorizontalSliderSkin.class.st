"
I am the skin of the horizontal sliders in the colored themes. `TToColoredSliderSkin` explains the colors.

## Examples

```
ToColoredHorizontalSliderSkin instanceDefault
```

## Usage

`ToBasicHorizontalSlider>>newColoredSkin` creates me, at the request of `ToColoredTheme>>newSkinFor:`.
"
Class {
	#name : #ToColoredHorizontalSliderSkin,
	#superclass : #ToBasicHorizontalSliderSkin,
	#traits : 'TToColoredSliderSkin',
	#classTraits : 'TToColoredSliderSkin classTrait',
	#category : #'Toplo-Theme-Colored'
}

{ #category : #instances }
ToColoredHorizontalSliderSkin class >> instanceDefault [

	<sampleInstance>
	^ self new
]
