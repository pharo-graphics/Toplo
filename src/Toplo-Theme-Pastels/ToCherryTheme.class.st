"
I am the Cherry theme: a mint window with a pink selection.

## Examples

```
ToCherryTheme exampleList
```
"
Class {
	#name : #ToCherryTheme,
	#superclass : #ToPastelTheme,
	#category : #'Toplo-Theme-Pastels'
}

{ #category : #accessing }
ToCherryTheme class >> label [

	^ 'Cherry'
]

{ #category : #palette }
ToCherryTheme class >> palette [

	^ #( primary 'adf4ec' accent 'f196a1' softAccent 'f7c3c9' hover 'd6d6d6' tooltip 'ffffb5' ink 'a8243a' )
]
