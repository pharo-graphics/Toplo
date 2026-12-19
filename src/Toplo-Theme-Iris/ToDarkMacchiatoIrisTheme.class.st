"
I am a dark theme with a mauve selection, between `ToBlackIrisTheme` and `ToBlackIrisFrappeTheme`. My colors come from Macchiato, a flavor of Catppuccin (https://catppuccin.com/palette/).

## Examples

```
ToDarkMacchiatoIrisTheme exampleHeadings
```
"
Class {
	#name : #ToDarkMacchiatoIrisTheme,
	#superclass : #ToDarkColoredTheme,
	#category : #'Toplo-Theme-Iris'
}

{ #category : #accessing }
ToDarkMacchiatoIrisTheme class >> label [

	^ 'Dark Macchiato Iris'
]

{ #category : #palette }
ToDarkMacchiatoIrisTheme class >> palette [

	^ #( primary '181926' accent 'c6a0f6' softAccent '443f60' hover '939ab7' tooltip '2f2d47' ink 'c6a0f6' )
]
