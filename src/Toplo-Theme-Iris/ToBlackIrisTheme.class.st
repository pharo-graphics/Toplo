"
I am a dark theme, almost black, with a mauve selection. My colors come from Mocha, a flavor of Catppuccin (https://catppuccin.com/palette/).

## Examples

```
ToBlackIrisTheme exampleHeadings
```
"
Class {
	#name : #ToBlackIrisTheme,
	#superclass : #ToDarkColoredTheme,
	#category : #'Toplo-Theme-Iris'
}

{ #category : #accessing }
ToBlackIrisTheme class >> label [

	^ 'Black Iris'
]

{ #category : #palette }
ToBlackIrisTheme class >> palette [

	^ #( primary '11111b' accent 'cba6f7' softAccent '52476a' hover '9399b2' tooltip '2a2540' ink 'cba6f7' )
]
