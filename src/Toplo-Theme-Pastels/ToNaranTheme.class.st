"
I am the Naran theme: an orange window with a blue selection.

## Examples

```
ToNaranTheme exampleList
```
"
Class {
	#name : #ToNaranTheme,
	#superclass : #ToPastelTheme,
	#category : #'Toplo-Theme-Pastels'
}

{ #category : #accessing }
ToNaranTheme class >> label [

	^ 'Naran'
]

{ #category : #palette }
ToNaranTheme class >> palette [

	^ #( primary 'fddca0' accent 'a0c1fd' softAccent 'b9d1fe' hover '6e9ffd' tooltip 'e0eaff' ink '2450a8' )
]
