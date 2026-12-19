"
I am the abstract theme of the Catppuccin flavors (https://catppuccin.com/palette/). My subclasses give the 26 colors of a flavor, and I map these colors to the tokens read by the skins.

## Examples

```
ToBlackIrisTheme exampleHeadings
```

## Design Rationale

- I extend `ToRawTheme` because the raw skins cover all the widgets and take most of their colors from tokens: a flavor is only a palette.
- The labels have their own skin, `ToCatppuccinLabelSkin`, because the raw one ignores the stamps of the headings.
- The headings use the colors that Catppuccin gives to the headings of a Markdown document.

## Usage

1. `BlSpace>>toTheme:` installs an instance of one of my subclasses in a space.
2. The skins ask their element for the tokens built by `defaultTokenProperties`.

To create a flavor, subclass me and define `palette`, `label`, and `isDark` when it is a light one. Override `accentColor` to use another color than mauve for the primary and selected elements, and `headingTokens` to change the headings.

To give a skin to another widget, override `newCatppuccinSkin` in its class.
"
Class {
	#name : #ToCatppuccinTheme,
	#superclass : #ToRawTheme,
	#category : #'Toplo-Theme-Catppuccin'
}

{ #category : #palette }
ToCatppuccinTheme class >> accentColor [
	"The color of the primary, checked and selected elements. Override me to choose another color of the palette."

	^ self colorNamed: #mauve
]

{ #category : #'private - tokens' }
ToCatppuccinTheme class >> accentTokens [

	| accent onAccent |
	accent := self accentColor.
	onAccent := self colorNamed: #base.
	^ {
		  (#'color-primary' -> accent).
		  (#'color-primary-checked' -> accent).
		  (#'color-primary-pressed' -> (accent alpha: 0.7)).
		  (#'color-primary-hover' -> (accent alpha: 0.15)).
		  (#'color-primary-indeterminate' -> (accent alpha: 0.5)).
		  (#'color-primary-unchecked' -> onAccent).
		  (#'color-border-indeterminate' -> accent).
		  (#'text-color-primary-checked' -> onAccent).
		  (#'focus-border-paint' -> accent).
		  (#'selected-focused-foreground' -> onAccent).
		  "The accent is hard to read on the accent-tinted background of an unfocused selection."
		  (#'selected-unfocused-foreground' -> (self colorNamed: #text)).
		  (#'border-color-primary-selection' -> accent).
		  (#'color-list-primary-selection-focused' -> accent).
		  (#'color-list-primary-selection-over-focused' -> (accent alpha: 0.3)).
		  (#'color-list-primary-selection-unfocused' -> (accent alpha: 0.2)).
		  (#'color-list-primary-selection-over-unfocused' -> (accent alpha: 0.1)).
		  (#'color-primary-selection-focused' -> (accent alpha: 0.3)).
		  (#'color-primary-selection-over-focused' -> (accent alpha: 0.15)).
		  (#'color-primary-selection-unfocused' -> (accent alpha: 0.2)).
		  (#'color-primary-selection-over-unfocused' -> (accent alpha: 0.1)).
		  (#'color-primary-selection-disabled' -> (self colorNamed: #surface1)).
		  "Translucent, because it follows the mouse over the selected items."
		  (#'color-secondary-selection' -> ((self colorNamed: #overlay2) alpha: 0.15)).
		  (#'tab-color-secondary-selection' -> (self colorNamed: #surface2)) }
]

{ #category : #testing }
ToCatppuccinTheme class >> canBeDefault [

	^ self isAbstract not
]

{ #category : #'private - tokens' }
ToCatppuccinTheme class >> circularMenuTokens [
	"The fills are opaque because a circular context menu is opened over other widgets."

	^ {
		  (#'color-bg-circular-menu' -> (self colorNamed: #surface0)).
		  (#'color-bg-circular-menu-hover' -> self accentColor).
		  (#'color-text-circular-menu-hover' -> (self colorNamed: #base)).
		  (#'color-border-circular-menu' -> (self colorNamed: #crust)) }
]

{ #category : #palette }
ToCatppuccinTheme class >> colorNamed: aSymbol [

	^ Color fromHexString: (self palette at: (self palette indexOf: aSymbol) + 1)
]

{ #category : #'private - tokens' }
ToCatppuccinTheme class >> controlTokens [

	^ {
		  (#'checkbox-color' -> self accentColor).
		  (#'switch-checked-background' -> self accentColor).
		  (#'switch-unchecked-background' -> (self colorNamed: #surface2)).
		  (#'switch-disabled-background' -> (self colorNamed: #surface1)).
		  (#'switch-handle-enabled-background' -> (self colorNamed: #base)).
		  (#'switch-handle-disabled-background' -> (self colorNamed: #overlay0)) }
]

{ #category : #accessing }
ToCatppuccinTheme class >> defaultColorPrimary [

	^ self accentColor
]

{ #category : #accessing }
ToCatppuccinTheme class >> defaultTokenProperties [
	"The last value of a token wins, so mine replace the inherited ones."

	| tokens |
	tokens := self surfaceTokens , self headerTokens , self windowTokens , self scrollbarTokens , self circularMenuTokens
	          , self textTokens , self headingTokens , self accentTokens , self stateTokens , self controlTokens , self flavorTokens.
	^ super defaultTokenProperties , (tokens collect: [ :each | ToTokenProperty name: each key value: each value ])
]

{ #category : #examples }
ToCatppuccinTheme class >> exampleHeadings [
	"The five headings followed by a plain label."

	<example>
	| space |
	space := BlSpace new.
	space toTheme: self instanceDefault.
	space root layout: (BlLinearLayout vertical cellSpacing: 10).
	space root padding: (BlInsets all: 20).
	#( H1 H2 H3 H4 H5 ) do: [ :each |
		space root addChild: ((ToLabel text: 'Heading ' , each)
			 addStamp: each;
			 yourself) ].
	space root addChild: (ToLabel text: 'Plain label').
	space show.
	^ space
]

{ #category : #'private - tokens' }
ToCatppuccinTheme class >> flavorTokens [
	"The tokens that a flavor colors differently from the other ones. They replace mine."

	^ #(  )
]

{ #category : #'private - tokens' }
ToCatppuccinTheme class >> headerTokens [

	| base |
	base := self colorNamed: #base.
	^ {
		  (#'color-bg-header' -> base).
		  (#'color-bg-button' -> base).
		  (#'color-bg-button-checked' -> self accentColor).
		  (#'color-text-button-checked' -> base) }
]

{ #category : #'private - tokens' }
ToCatppuccinTheme class >> headingTokens [
	"The colors are those Catppuccin gives to the headings of a Markdown document."

	^ {
		  (#'color-heading-H1' -> (self colorNamed: #red)).
		  (#'color-heading-H2' -> (self colorNamed: #peach)).
		  (#'color-heading-H3' -> (self colorNamed: #yellow)).
		  (#'color-heading-H4' -> (self colorNamed: #green)).
		  (#'color-heading-H5' -> (self colorNamed: #sapphire)).
		  (#'font-weight-heading-attribute' -> BlFontWeightAttribute bold) }
]

{ #category : #instances }
ToCatppuccinTheme class >> instanceDefault [

	<sampleInstance>
	^ self isAbstract
		  ifTrue: [ ToBlackIrisTheme new ]
		  ifFalse: [ self new ]
]

{ #category : #testing }
ToCatppuccinTheme class >> isAbstract [

	^ self == ToCatppuccinTheme
]

{ #category : #testing }
ToCatppuccinTheme class >> isDark [

	^ true
]

{ #category : #accessing }
ToCatppuccinTheme class >> label [

	^ 'Catppuccin'
]

{ #category : #palette }
ToCatppuccinTheme class >> palette [
	"Answer an array alternating the names of the 26 Catppuccin colors and their hexadecimal values."

	^ self subclassResponsibility
]

{ #category : #'private - tokens' }
ToCatppuccinTheme class >> scrollbarTokens [

	^ {
		  (#'color-scrollbar-track' -> (self colorNamed: #mantle)).
		  (#'color-scrollbar-thumb' -> (self colorNamed: #surface2)).
		  (#'color-scrollbar-thumb-hover' -> self accentColor) }
]

{ #category : #'private - tokens' }
ToCatppuccinTheme class >> shadowOfWidth: aNumber offset: aPoint [

	^ BlGaussianShadowEffect color: ((self colorNamed: #crust) alpha: 0.5) width: aNumber offset: aPoint
]

{ #category : #'private - tokens' }
ToCatppuccinTheme class >> stateTokens [

	| red |
	red := self colorNamed: #red.
	^ {
		  (#'color-error' -> red).
		  (#'color-error-bg' -> (red alpha: 0.15)).
		  (#'color-error-hover' -> (self colorNamed: #maroon)).
		  (#'color-error-pressed' -> (red alpha: 0.7)).
		  (#'border-color-danger-selection' -> red).
		  (#'color-success' -> (self colorNamed: #green)).
		  (#'color-warning' -> (self colorNamed: #yellow)).
		  (#'color-link' -> (self colorNamed: #blue)).
		  (#'color-link-hover' -> (self colorNamed: #sky)).
		  (#'color-link-active' -> (self colorNamed: #sapphire)) }
]

{ #category : #'private - tokens' }
ToCatppuccinTheme class >> surfaceTokens [
	"The page is darker than the widgets placed on it."

	| base surface0 surface1 |
	base := self colorNamed: #base.
	surface0 := self colorNamed: #surface0.
	surface1 := self colorNamed: #surface1.
	^ {
		  (#'background-color' -> (self colorNamed: #crust)).
		  (#'color-bg-container' -> base).
		  (#'color-bg-container-disabled' -> surface0).
		  (#'color-bg-text-field' -> surface0).
		  (#'color-bg-tooltip' -> (self colorNamed: #mantle)).
		  (#'color-bg-text-active' -> surface1).
		  (#'color-bg-text-hover' -> surface0).
		  (#'color-border' -> surface1).
		  (#'color-border-disabled' -> surface0).
		  "The outline of the accordions, lists and menus. The overlay1 of the light flavor is too close to its base."
		  (#'border-paint' -> (self colorNamed: (self isDark
			     ifTrue: [ #overlay1 ]
			     ifFalse: [ #overlay2 ]))).
		  (#'segmented-background' -> (self colorNamed: #mantle)).
		  (#'text-editor-background-disabled' -> surface0).
		  (#'divider-hovered-background' -> surface0).
		  (#'divider-pressed-background' -> surface1).
		  (#'effect-window' -> (self shadowOfWidth: 20 offset: 0 @ 4)).
		  (#'effect-window-menu' -> (self shadowOfWidth: 15 offset: 0 @ 0)) }
]

{ #category : #'private - tokens' }
ToCatppuccinTheme class >> textTokens [

	| text subtext |
	text := self colorNamed: #text.
	subtext := self colorNamed: #subtext0.
	^ {
		  (#'sh-style-table' -> (self isDark
			    ifTrue: [ self darkStyleTable ]
			    ifFalse: [ self lightStyleTable ])).
		  (#'color-text' -> text).
		  (#'color-text-heading' -> text).
		  (#'color-text-description' -> subtext).
		  (#'color-text-secondary' -> subtext).
		  (#'color-text-placeholder' -> (self colorNamed: #overlay1)).
		  (#'color-text-disabled' -> (self colorNamed: #overlay0)).
		  (#'color-image-disabled' -> (self colorNamed: #overlay0)).
		  (#'color-text-light-solid' -> (self colorNamed: #base)).
		  (#'color-image-light-solid' -> (self colorNamed: #base)).
		  (#'text-foreground-in-tooltip' -> text) }
]

{ #category : #'private - tokens' }
ToCatppuccinTheme class >> windowTokens [

	^ {
		  (#'color-bg-window' -> (self colorNamed: #mantle)).
		  (#'color-bg-window-title' -> (self colorNamed: #surface1)).
		  (#'color-border-window' -> (self colorNamed: #overlay1)) }
]

{ #category : #'skin creation' }
ToCatppuccinTheme >> newSkinFor: anElement [

	^ anElement newCatppuccinSkin
]
