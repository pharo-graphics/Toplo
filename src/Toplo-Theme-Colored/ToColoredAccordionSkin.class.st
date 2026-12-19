"
I am the skin of the accordions in the colored themes. I fill an accordion with the color of the containers, so that it stands out from the page.

## Examples

```
ToColoredAccordionSkin instanceDefault
```

## Design Rationale

- The raw skin draws only a border: the accordion has the color of the page.
- An accordion stamped `#ghost` has no fill: it is meant to melt into the page.

## Usage

`ToAccordionElement>>newColoredSkin` creates me. I give its background back to the accordion when I am uninstalled, because the skins of the other themes do not write it.
"
Class {
	#name : #ToColoredAccordionSkin,
	#superclass : #ToAccordionElementSkin,
	#instVars : [
		'previousBackground'
	],
	#category : #'Toplo-Theme-Colored'
}

{ #category : #instances }
ToColoredAccordionSkin class >> instanceDefault [

	<sampleInstance>
	^ self new
]

{ #category : #'event handling' }
ToColoredAccordionSkin >> collapseHeader: aHeader [

	super collapseHeader: aHeader.
	ToColoredAccordionHeaderSkin updateShapeOf: aHeader
]

{ #category : #'event handling' }
ToColoredAccordionSkin >> expandHeader: aHeader [

	super expandHeader: aHeader.
	ToColoredAccordionHeaderSkin updateShapeOf: aHeader
]

{ #category : #'event handling' }
ToColoredAccordionSkin >> installSkinEvent: anEvent [

	super installSkinEvent: anEvent.
	anEvent elementDo: [ :e |
		(e hasStamp: #ghost) ifFalse: [
			previousBackground := e background.
			e background: (e valueOfTokenNamed: #'color-bg-container') ] ]
]

{ #category : #'api - hooks' }
ToColoredAccordionSkin >> onUninstalledIn: anElement [

	super onUninstalledIn: anElement.
	previousBackground ifNotNil: [ :background | anElement background: background ]
]
