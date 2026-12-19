"
I am the skin of the labels in the Catppuccin themes. I add to my superclass the stamps `#H1` to `#H5`, which give a size and a color to a heading, and the stamps `#danger`, `#warning`, `#success`, `#link` and `#secondary`, which give a meaning to a label through its color.

## Examples

```
ToCatppuccinLabelSkin instanceDefault
```

## Design Rationale

- A meaning wins over a heading level: a heading stamped `#danger` keeps its size and takes the error color.

## Usage

`ToLabel>>newCatppuccinSkin` creates me, at the request of `ToCatppuccinTheme>>newSkinFor:`.
"
Class {
	#name : #ToCatppuccinLabelSkin,
	#superclass : #ToLabelSkin,
	#category : #'Toplo-Theme-Catppuccin'
}

{ #category : #instances }
ToCatppuccinLabelSkin class >> instanceDefault [

	<sampleInstance>
	^ self new
]

{ #category : #'event handling' }
ToCatppuccinLabelSkin >> deselectedSkinEvent: anEvent [

	super deselectedSkinEvent: anEvent.
	anEvent elementDo: [ :e | e foreground: (self foregroundOf: e) ]
]

{ #category : #'event handling' }
ToCatppuccinLabelSkin >> enabledSkinEvent: anEvent [

	super enabledSkinEvent: anEvent.
	anEvent elementDo: [ :e | e foreground: (self foregroundOf: e) ]
]

{ #category : #private }
ToCatppuccinLabelSkin >> foregroundOf: anElement [
	"A stamp giving a meaning to the label wins over its heading level."

	| tokens |
	tokens := {
		          (#danger -> #'color-error').
		          (#warning -> #'color-warning').
		          (#success -> #'color-success').
		          (#link -> #'color-link').
		          (#secondary -> #'color-text-secondary') }.
	tokens do: [ :each | (anElement hasStamp: each key) ifTrue: [ ^ anElement valueOfTokenNamed: each value ] ].
	^ anElement valueOfTokenNamed:
		  ((self headingOf: anElement) ifNil: [ #'color-text' ] ifNotNil: [ :heading | ('color-heading-' , heading) asSymbol ])
]

{ #category : #private }
ToCatppuccinLabelSkin >> headingOf: anElement [

	^ #( H1 H2 H3 H4 H5 ) detect: [ :each | anElement hasStamp: each ] ifNone: [ nil ]
]

{ #category : #'event handling' }
ToCatppuccinLabelSkin >> installSkinEvent: anEvent [

	super installSkinEvent: anEvent.
	anEvent elementDo: [ :e |
		(self headingOf: e) ifNotNil: [ :heading |
			e textAttributesBuilder
				defaultFontSize: (e valueOfTokenNamed: ('font-size-' , heading) asSymbol);
				lineSpacing: (e valueOfTokenNamed: ('line-height-' , heading) asSymbol);
				attribute: (e valueOfTokenNamed: #'font-weight-heading-attribute') ].
		e textAttributesBuilder foreground: (self foregroundOf: e).
		e applyStyle ]
]
