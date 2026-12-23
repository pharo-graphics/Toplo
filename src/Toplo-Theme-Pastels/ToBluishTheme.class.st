"
I am the Bluish theme: a light blue window with a yellow selection.

## Examples

```
ToBluishTheme exampleList
```
"
Class {
	#name : #ToBluishTheme,
	#superclass : #ToPastelTheme,
	#category : #'Toplo-Theme-Pastels'
}

{ #category : #accessing }
ToBluishTheme class >> label [

	^ 'Bluish'
]

{ #category : #palette }
ToBluishTheme class >> palette [

	^ #( primary 'cfe2f3' accent 'ffecb3' softAccent 'ffe599' hover 'd6d6d6' tooltip 'ffffb5' ink '2b5c8a' )
]
