"
I am the skin of the plain buttons in the colored themes. I fill a button with the token `color-bg-button`.

## Examples

```
ToColoredButtonSkin instanceDefault
```

## Design Rationale

- The buttons have their own token, because with `color-bg-container` they have the color of the lists and of the checkboxes.
- A button stamped `#iconic`, `#borderless`, `#text` or `#link` has no fill: it has no visible shape, or belongs to another widget.

## Usage

`ToButton>>newColoredSkin` creates me for the plain buttons only: the checkboxes, tabs, tags and other subclasses of `ToButton` keep their raw skin.
"
Class {
	#name : #ToColoredButtonSkin,
	#superclass : #ToButtonSkin,
	#category : #'Toplo-Theme-Colored'
}

{ #category : #instances }
ToColoredButtonSkin class >> instanceDefault [

	<sampleInstance>
	^ self new
]

{ #category : #'event handling' }
ToColoredButtonSkin >> enabledSkinEvent: anEvent [
	"The raw skin fills the button here, and not when it is installed."

	super enabledSkinEvent: anEvent.
	anEvent elementDo: [ :e |
		(e isMenuButton or: [ #( iconic borderless text link ) anySatisfy: [ :stamp | e hasStamp: stamp ] ]) ifFalse: [
			e background: (e valueOfTokenNamed: #'color-bg-button') ] ]
]
