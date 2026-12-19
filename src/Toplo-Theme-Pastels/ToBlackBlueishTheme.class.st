"
I am a dark theme with the colors of `ToNaranTheme`: an almost black window, with the blue selection of Naran, and its orange in the headings and marks.

## Examples

```
ToBlackBlueishTheme exampleList
```

## Design Rationale

- I am not a `ToPastelTheme`, because the colors computed for a dark theme come from `ToDarkColoredTheme`.
- The other dark themes tint their widgets with the accent color. I use the orange one, because blue turns the brown of my page into gray.
"
Class {
	#name : #ToBlackBlueishTheme,
	#superclass : #ToDarkColoredTheme,
	#category : #'Toplo-Theme-Pastels'
}

{ #category : #accessing }
ToBlackBlueishTheme class >> label [

	^ 'Black Blueish'
]

{ #category : #palette }
ToBlackBlueishTheme class >> palette [

	^ #( primary '1a150e' accent 'a0c1fd' softAccent '34466b' hover '6e9ffd' tooltip '2b3448' ink 'fddca0' )
]

{ #category : #colors }
ToBlackBlueishTheme class >> secondaryColor [
	"The fill of the widgets: the primary color, lighter and slightly tinted by the orange of the ink."

	^ self primaryColor alphaMixed: 0.92 with: self inkColor
]
