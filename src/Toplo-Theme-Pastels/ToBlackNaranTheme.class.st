"
I am the dark version of `ToNaranTheme`: an almost black window, with the orange of Naran in the selection, headings and marks. `ToBlackBlueishTheme` has the same window with the blue selection of Naran.

## Examples

```
ToBlackNaranTheme exampleList
```

## Design Rationale

- My accent is the primary color of Naran, and not its blue accent: on a black window, the orange must be in the selection to be noticed.
- I am not a `ToPastelTheme`, because the colors computed for a dark theme come from `ToDarkColoredTheme`.
"
Class {
	#name : #ToBlackNaranTheme,
	#superclass : #ToDarkColoredTheme,
	#category : #'Toplo-Theme-Pastels'
}

{ #category : #accessing }
ToBlackNaranTheme class >> label [

	^ 'Black Naran'
]

{ #category : #palette }
ToBlackNaranTheme class >> palette [
	"softAccent is the most vivid orange on which the text and the ink, the text of a button under the mouse, stay readable."

	^ #( primary '1a150e' accent 'fddca0' softAccent 'a14b00' hover 'd9a860' tooltip '3a2c18' ink 'fddca0' )
]

{ #category : #colors }
ToBlackNaranTheme class >> textColor [
	"Whiter than in the other dark themes, to be readable on the orange of the headers and buttons."

	^ Color white alphaMixed: 0.96 with: self primaryColor
]
