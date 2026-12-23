"
I am the White Ghost theme: a blue-gray window with a yellow selection.

## Examples

```
ToWhiteGhostTheme exampleList
```
"
Class {
	#name : #ToWhiteGhostTheme,
	#superclass : #ToPastelTheme,
	#category : #'Toplo-Theme-Pastels'
}

{ #category : #accessing }
ToWhiteGhostTheme class >> label [

	^ 'White Ghost'
]

{ #category : #palette }
ToWhiteGhostTheme class >> palette [

	^ #( primary 'c8d2d7' accent 'ffe699' softAccent 'ffeeb8' hover 'd6d6d6' tooltip 'ffffb5' ink '3b525e' )
]
