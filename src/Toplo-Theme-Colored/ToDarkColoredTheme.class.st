"
I am the abstract theme of the dark themes defined by six colors. I compute the other colors for a light text on a dark page: the widgets, fields and menus are lighter than the page. See `ToColoredTheme` for the use of each color.

## Examples

```
ToDarkColoredTheme exampleHeadings
```

## Design Rationale

- I am a class, rather than a test of `isDark` in each method of `ToColoredTheme`, so that a color is computed in one way in each class.

## Usage

To create a dark theme, subclass me and define `label` and `palette`.
"
Class {
	#name : #ToDarkColoredTheme,
	#superclass : #ToColoredTheme,
	#category : #'Toplo-Theme-Colored'
}

{ #category : #colors }
ToDarkColoredTheme class >> circularMenuBorderColor [

	^ self shade: 0.4
]

{ #category : #colors }
ToDarkColoredTheme class >> circularMenuColor [
	"The color of the headers, so that the menu stands out from the widgets under it."

	^ self softAccentColor
]

{ #category : #colors }
ToDarkColoredTheme class >> errorColor [

	^ Color fromHexString: 'f38ba8'
]

{ #category : #colors }
ToDarkColoredTheme class >> fieldColor [
	"Lighter than the widgets, so that a field is seen in them."

	^ self shade: 0.08
]

{ #category : #colors }
ToDarkColoredTheme class >> hoverColor [

	^ (self colorNamed: #hover) alpha: 0.15
]

{ #category : #colors }
ToDarkColoredTheme class >> isAbstract [

	^ self == ToDarkColoredTheme
]

{ #category : #colors }
ToDarkColoredTheme class >> isDark [

	^ true
]

{ #category : #colors }
ToDarkColoredTheme class >> label [

	^ 'Dark colored'
]

{ #category : #colors }
ToDarkColoredTheme class >> scrollbarThumbColor [

	^ self shade: 0.35
]

{ #category : #colors }
ToDarkColoredTheme class >> secondaryColor [
	"The fill of the widgets: the primary color, lighter and slightly tinted by the accent color."

	^ self primaryColor alphaMixed: 0.92 with: self accentColor
]

{ #category : #colors }
ToDarkColoredTheme class >> selectionBorderColor [
	"A lighter shade of the accent color. It must be seen on the selected items, and read on the tags."

	^ self accentColor alphaMixed: 0.5 with: Color white
]

{ #category : #colors }
ToDarkColoredTheme class >> shadowColor [
	"White, because a dark shadow cannot be seen on a dark page."

	^ Color white alpha: 0.3
]

{ #category : #colors }
ToDarkColoredTheme class >> successColor [

	^ Color fromHexString: 'a6e3a1'
]

{ #category : #colors }
ToDarkColoredTheme class >> switchHandleColor [
	"Dark, because the accent and unchecked colors are light."

	^ self primaryColor
]

{ #category : #colors }
ToDarkColoredTheme class >> switchUncheckedColor [

	^ self primaryColor alphaMixed: 0.5 with: self textColor
]

{ #category : #colors }
ToDarkColoredTheme class >> tabHoverColor [

	^ self shade: 0.25
]

{ #category : #colors }
ToDarkColoredTheme class >> textColor [

	^ Color white alphaMixed: 0.85 with: self primaryColor
]

{ #category : #colors }
ToDarkColoredTheme class >> textOnInkColor [

	^ Color black
]

{ #category : #colors }
ToDarkColoredTheme class >> textSelectionColor [
	"Translucent, because the text of an album keeps its color when it is selected."

	^ self accentColor alpha: 0.3
]

{ #category : #colors }
ToDarkColoredTheme class >> warningColor [

	^ Color fromHexString: 'f9e2af'
]
