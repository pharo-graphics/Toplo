"
I am the skin of the plain buttons in the Catppuccin and pastel themes. I fill a button with the token `color-bg-button`.

## Examples

```
ToCatppuccinButtonSkin instanceDefault
```

## Design Rationale

- The buttons have their own token, because with `color-bg-container` they have the color of the lists and of the checkboxes.
- A button stamped `#iconic`, `#borderless`, `#text` or `#link` has no fill: it has no visible shape, or belongs to another widget.

## Usage

`ToButton>>newCatppuccinSkin` creates me for the plain buttons only: the checkboxes, tabs, tags and other subclasses of `ToButton` keep their raw skin.
"
Class {
	#name : #ToCatppuccinButtonSkin,
	#superclass : #ToButtonSkin,
	#category : #'Toplo-Theme-Catppuccin'
}

{ #category : #instances }
ToCatppuccinButtonSkin class >> instanceDefault [

	<sampleInstance>
	^ self new
]

{ #category : #'event handling' }
ToCatppuccinButtonSkin >> enabledSkinEvent: anEvent [
	"The raw skin fills the button here, and not when it is installed."

	super enabledSkinEvent: anEvent.
	anEvent elementDo: [ :e |
		(e isMenuButton or: [ #( iconic borderless text link ) anySatisfy: [ :stamp | e hasStamp: stamp ] ]) ifFalse: [
			e background: (e valueOfTokenNamed: #'color-bg-button') ] ]
]
