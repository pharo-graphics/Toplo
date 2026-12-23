"
I am the abstract theme of the pastel themes, which follow the themes of the same names of Pharo: Naran, Cherry, Bluish, Light Sandy and White Ghost. My subclasses give the six colors of a theme in their `palette`, and I use the borders of the Pharo themes. See `ToColoredTheme` for the use of each color.

## Examples

```
ToNaranTheme exampleList
```

## Design Rationale

- I copy the colors instead of asking the Pharo themes for them, because their package may not be loaded and depends on Morphic.
- The themes of Pharo have no ink color. I add one because a pastel color cannot be read on another one.

## Usage

To create a theme, subclass me and define `label` and `palette`.
"
Class {
	#name : #ToPastelTheme,
	#superclass : #ToColoredTheme,
	#category : #'Toplo-Theme-Pastels'
}

{ #category : #colors }
ToPastelTheme class >> borderColor [
	"The border color of the Pharo themes."

	^ Color fromHexString: 'bfbfbf'
]

{ #category : #testing }
ToPastelTheme class >> isAbstract [

	^ self == ToPastelTheme
]

{ #category : #accessing }
ToPastelTheme class >> label [

	^ 'Pastel'
]

{ #category : #colors }
ToPastelTheme class >> outlineColor [
	"The border color of the Pharo themes cannot be seen on the primary colors."

	^ Color fromHexString: '707070'
]

{ #category : #colors }
ToPastelTheme class >> secondaryTextColor [

	^ Color fromHexString: '505050'
]
