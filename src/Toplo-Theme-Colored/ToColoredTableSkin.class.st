"
I am the skin of the tables in the colored themes. I fill a table with the color of the containers, as the skin of the lists does, so that it stands out from the page.

## Examples

```
ToColoredTableSkin instanceDefault
```

## Usage

`ToTableElement>>newColoredSkin` creates me. I give its background back to the table when I am uninstalled, because the skins of the other themes do not write it.
"
Class {
	#name : #ToColoredTableSkin,
	#superclass : #ToTableElementSkin,
	#instVars : [
		'previousBackground'
	],
	#category : #'Toplo-Theme-Colored'
}

{ #category : #instances }
ToColoredTableSkin class >> instanceDefault [

	<sampleInstance>
	^ self new
]

{ #category : #'event handling' }
ToColoredTableSkin >> installSkinEvent: anEvent [

	super installSkinEvent: anEvent.
	anEvent elementDo: [ :e |
		previousBackground := e background.
		e background: (e valueOfTokenNamed: #'color-bg-container') ]
]

{ #category : #'api - hooks' }
ToColoredTableSkin >> onUninstalledIn: anElement [

	super onUninstalledIn: anElement.
	previousBackground ifNotNil: [ :background | anElement background: background ]
]
