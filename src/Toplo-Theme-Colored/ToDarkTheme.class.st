"
I am a dark theme inspired by the dark theme of Pharo: a neutral dark gray page, a blue selection with a white text, and light blue headings.

## Examples

```
ToDarkTheme exampleHeadings
ToDarkTheme exampleList
```

## Design Rationale

- I copy the colors of the dark theme of Pharo instead of asking it for them, because it depends on Morphic.
- The selection blue of Pharo is dark, while the accent colors of the other dark themes are light. So the text on it and the handle of the switches are white.
"
Class {
	#name : #ToDarkTheme,
	#superclass : #ToDarkColoredTheme,
	#category : #'Toplo-Theme-Colored'
}

{ #category : #accessing }
ToDarkTheme class >> label [

	^ 'Dark'
]

{ #category : #palette }
ToDarkTheme class >> palette [
	"primary and accent are the background and selection colors of the dark theme of Pharo. softAccent is its color for the selections without the focus, darkened so that the ink is readable on it."

	^ #( primary '212121' accent '0763ad' softAccent '3a3a44' hover '61a3e1' tooltip '3f3f3f' ink '7ab5ea' )
]

{ #category : #colors }
ToDarkTheme class >> secondaryColor [
	"A neutral gray, not tinted by the accent color."

	^ self primaryColor alphaMixed: 0.95 with: Color white
]

{ #category : #colors }
ToDarkTheme class >> switchHandleColor [
	"White, to be seen on the dark blue of a checked switch."

	^ Color white
]

{ #category : #colors }
ToDarkTheme class >> switchUncheckedColor [
	"Darker than in the other dark themes, because the handle is white."

	^ self shade: 0.3
]

{ #category : #colors }
ToDarkTheme class >> textOnAccentColor [
	"White, because the accent color is darker than in the other dark themes."

	^ Color white
]
