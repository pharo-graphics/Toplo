"
I am a light theme: a page and widgets tinted with mauve, and a pale mauve selection. I started from Latte, the light flavor of Catppuccin (https://catppuccin.com/palette/). Its mauve is too dark for a black text, so my selection is paler.

## Examples

```
ToLatteIrisTheme exampleHeadings
```
"
Class {
	#name : #ToLatteIrisTheme,
	#superclass : #ToColoredTheme,
	#category : #'Toplo-Theme-Iris'
}

{ #category : #colors }
ToLatteIrisTheme class >> circularMenuColor [
	"The color of the headers, as in the dark Iris themes."

	^ self softAccentColor
]

{ #category : #accessing }
ToLatteIrisTheme class >> label [

	^ 'Latte Iris'
]

{ #category : #palette }
ToLatteIrisTheme class >> palette [

	^ #( primary 'dfd8ec' accent 'c5a3f7' softAccent 'd9c4fa' hover 'b9a3dc' tooltip 'f0e8fd' ink '6d2dbf' )
]

{ #category : #colors }
ToLatteIrisTheme class >> selectionBorderColor [
	"The default shade is too pale for the text of the tags. My ink color has the hue of the selection too."

	^ self inkColor
]
