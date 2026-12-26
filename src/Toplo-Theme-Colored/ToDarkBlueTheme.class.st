"
I am a dark theme inspired by the dark theme of Pharo: a neutral dark gray page, dark blue headers and buttons, a blue selection with a white text, and light blue headings.

## Examples

```
ToDarkBlueTheme exampleHeadings
ToDarkBlueTheme exampleList
```

## Design Rationale

- I copy the colors of the dark theme of Pharo instead of asking it for them, because it depends on Morphic.
- The headers and buttons of Pharo are gray. Mine are dark blue, to stand out from the gray page and widgets.
- The selection blue of Pharo is dark, while the accent colors of the other dark themes are light. So the text on it and the handle of the switches are white.
"
Class {
	#name : #ToDarkBlueTheme,
	#superclass : #ToDarkColoredTheme,
	#category : #'Toplo-Theme-Colored'
}

{ #category : #accessing }
ToDarkBlueTheme class >> label [

	^ 'Dark Blue'
]

{ #category : #palette }
ToDarkBlueTheme class >> palette [
	"primary and accent are the background and selection colors of the dark theme of Pharo. softAccent is a dark blue on which the text and the ink are readable, darker than the accent color to tell a header from a selected item."

	^ #( primary '212121' accent '0763ad' softAccent '1c3a5e' hover '61a3e1' tooltip '3f3f3f' ink '7ab5ea' )
]

{ #category : #colors }
ToDarkBlueTheme class >> secondaryColor [
	"A neutral gray, not tinted by the accent color."

	^ self primaryColor alphaMixed: 0.95 with: Color white
]

{ #category : #colors }
ToDarkBlueTheme class >> switchHandleColor [
	"White, to be seen on the dark blue of a checked switch."

	^ Color white
]

{ #category : #colors }
ToDarkBlueTheme class >> switchUncheckedColor [
	"Darker than in the other dark themes, because the handle is white."

	^ self shade: 0.3
]

{ #category : #colors }
ToDarkBlueTheme class >> textOnAccentColor [
	"White, because the accent color is darker than in the other dark themes."

	^ Color white
]
