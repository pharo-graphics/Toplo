"
I am a light theme: a pure white page, black text, dark thin outlines and a clear blue selection.

## Examples

```
ToLightWhiteTheme exampleHeadings
ToLightWhiteTheme exampleList
```

## Design Rationale

- I am crisper than the light theme of Pharo, whose page and borders are light grays: my page is white, and my outlines are dark gray.
- My widgets are as white as my page, so only their outline separates them. This is why `outlineColor` and `borderColor` are darker than in the other light themes.
"
Class {
	#name : #ToLightWhiteTheme,
	#superclass : #ToColoredTheme,
	#category : #'Toplo-Theme-Colored'
}

{ #category : #colors }
ToLightWhiteTheme class >> borderColor [

	^ self shade: 0.35
]

{ #category : #colors }
ToLightWhiteTheme class >> circularMenuColor [
	"A light blue, because the widgets are as white as the page. It is paler than the accent color, which is the one of the sector under the mouse."

	^ self accentColor alphaMixed: 0.4 with: Color white
]

{ #category : #accessing }
ToLightWhiteTheme class >> label [

	^ 'Light White'
]

{ #category : #colors }
ToLightWhiteTheme class >> outlineColor [
	"Darker than in the other light themes, because the widgets are as white as the page: only their outline separates them."

	^ self shade: 0.7
]

{ #category : #palette }
ToLightWhiteTheme class >> palette [

	^ #( primary 'ffffff' accent '80bfff' softAccent 'e1e8f0' hover 'c9d6e6' tooltip 'ffffd0' ink '0a3d7a' )
]

{ #category : #colors }
ToLightWhiteTheme class >> progressColor [
	"The blue of the selected items, lighter than the ink color."

	^ self accentColor
]
