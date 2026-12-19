"
I am the skin of the header of an accordion in the Catppuccin and pastel themes. I fill the header with the token `color-bg-header`, except in an accordion stamped `#ghost`, which has no fill. The header has a border, except in an accordion stamped `#borderless`, and square bottom corners while the accordion is open.

## Examples

```
ToCatppuccinAccordionHeaderSkin instanceDefault
```

## Usage

`ToAccordionHeaderElement>>newCatppuccinSkin` creates me. `ToCatppuccinAccordionSkin` sends `updateShapeOf:` to my class when the accordion opens or closes. I remove the border of the header and give its background back when I am uninstalled, because the skins of the other themes do not write it.
"
Class {
	#name : #ToCatppuccinAccordionHeaderSkin,
	#superclass : #ToAccordionHeaderElementSkin,
	#instVars : [
		'previousBackground'
	],
	#category : #'Toplo-Theme-Catppuccin'
}

{ #category : #instances }
ToCatppuccinAccordionHeaderSkin class >> instanceDefault [

	<sampleInstance>
	^ self new
]

{ #category : #updating }
ToCatppuccinAccordionHeaderSkin class >> updateShapeOf: aHeader [
	"The header of an open accordion touches the body, so its bottom corners are square.
	The header always has a border, because its fill covers the one of the accordion."

	| accordion radius radii |
	accordion := aHeader parent.
	radius := aHeader valueOfTokenNamed: #'border-radius'.
	radii := BlCornerRadii radius: radius.
	accordion isExpanded ifTrue: [
		radii := BlCornerRadii new
			         topLeft: radius;
			         topRight: radius;
			         bottomLeft: 0;
			         bottomRight: 0;
			         yourself ].
	aHeader geometry: (BlRoundedRectangleGeometry cornerRadii: radii).
	aHeader border: ((accordion hasStamp: #borderless)
		 ifTrue: [ BlBorder empty ]
		 ifFalse: [ aHeader valueOfTokenNamed: #'border-paint' ])
]

{ #category : #'event handling' }
ToCatppuccinAccordionHeaderSkin >> installSkinEvent: anEvent [

	super installSkinEvent: anEvent.
	anEvent elementDo: [ :e |
		self class updateShapeOf: e.
		(e parent hasStamp: #ghost) ifFalse: [
			previousBackground := e background.
			e background: (e valueOfTokenNamed: #'color-bg-header') ] ]
]

{ #category : #'api - hooks' }
ToCatppuccinAccordionHeaderSkin >> onUninstalledIn: anElement [

	super onUninstalledIn: anElement.
	anElement border: BlBorder empty.
	previousBackground ifNotNil: [ :background | anElement background: background ]
]
