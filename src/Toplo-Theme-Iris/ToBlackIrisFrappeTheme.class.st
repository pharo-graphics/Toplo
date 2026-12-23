"
I am a dark gray-blue theme with a mauve selection, lighter than `ToBlackIrisTheme`. My colors come from Frappé, a flavor of Catppuccin (https://catppuccin.com/palette/).

## Examples

```
ToBlackIrisFrappeTheme exampleHeadings
```
"
Class {
	#name : #ToBlackIrisFrappeTheme,
	#superclass : #ToDarkColoredTheme,
	#category : #'Toplo-Theme-Iris'
}

{ #category : #accessing }
ToBlackIrisFrappeTheme class >> label [

	^ 'Black Iris Frappé'
]

{ #category : #palette }
ToBlackIrisFrappeTheme class >> palette [

	^ #( primary '232634' accent 'ca9ee6' softAccent '5f4a7a' hover '949cbb' tooltip '3a3a50' ink 'ca9ee6' )
]
