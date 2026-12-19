"
I am the Light Sandy theme: a cream window, sand widgets and a lavender selection. My widgets are darker than my window, because a paler tint of the cream looks white.

## Examples

```
ToLightSandyTheme exampleList
```
"
Class {
	#name : #ToLightSandyTheme,
	#superclass : #ToPastelTheme,
	#category : #'Toplo-Theme-Pastels'
}

{ #category : #palette }
ToLightSandyTheme class >> circularMenuColor [
	"Deeper than the other widgets, because the menu floats over them."

	^ Color h: (self colorNamed: #primary) hue s: 0.28 v: 0.96
]

{ #category : #accessing }
ToLightSandyTheme class >> label [

	^ 'Light Sandy'
]

{ #category : #palette }
ToLightSandyTheme class >> palette [

	^ #( primary 'fffce2' accent 'c8ceff' softAccent 'dcdfff' hover '95a1ff' tooltip 'ffffb5' ink '4450b8' )
]

{ #category : #palette }
ToLightSandyTheme class >> secondaryColor [
	"A deeper sand: the primary color is so pale that a paler tint of it looks white."

	^ Color h: (self colorNamed: #primary) hue s: 0.2 v: 0.97
]
