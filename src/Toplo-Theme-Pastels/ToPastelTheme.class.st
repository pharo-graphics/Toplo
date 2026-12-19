"
I am the abstract theme of the pastel themes, which follow the themes of the same names of Pharo: Naran, Cherry, Bluish, Light Sandy and White Ghost. My subclasses give the few colors of a theme, and I map these colors to the tokens read by the skins.

## Examples

```
ToNaranTheme exampleList
```

## Design Rationale

- A theme has three main colors. The primary one covers most of a window (around 60%), the secondary one the widgets (around 30%), and the accent the parts to notice (10 to 20%). These shares are a guide, not a rule: what matters is where each color is used.
- Primary: the page, the panes and the ghost accordions.
- Secondary, a paler tint of the primary (a deeper one in `ToLightSandyTheme`): the body of the lists, trees, tables, accordions, inner windows and circular menus, the checkboxes, the selects, the text fields and text areas, and the unchecked toggle buttons.
- Soft accent: the headers of the accordions and tables, the title bar of the inner windows, the buttons and the segmented lists.
- Accent: the selected items, the checked toggle buttons (so the selected segment of a segmented list), the switches that are on, and the sector of a circular menu under the mouse. A darker shade of it draws the border of the selected items and of the focused lists.
- Ink: the headings, links, checked marks, the handle of the switches, and the labels under the mouse. The themes of Pharo have no such color, and a pastel color cannot be read there.
- I copy the colors instead of asking the Pharo themes for them, because their package may not be loaded and depends on Morphic.
- I use the skins of the Catppuccin themes: they take all their colors from tokens, so they are not specific to Catppuccin.

## Usage

1. `BlSpace>>toTheme:` installs an instance of one of my subclasses in a space.
2. The skins ask their element for the tokens built by `defaultTokenProperties`.

To create a theme, subclass me and define `label` and `palette`.
"
Class {
	#name : #ToPastelTheme,
	#superclass : #ToRawTheme,
	#category : #'Toplo-Theme-Pastels'
}

{ #category : #'private - tokens' }
ToPastelTheme class >> borderColor [
	"The border color of the Pharo themes."

	^ Color fromHexString: 'bfbfbf'
]

{ #category : #testing }
ToPastelTheme class >> canBeDefault [

	^ self isAbstract not
]

{ #category : #palette }
ToPastelTheme class >> circularMenuColor [
	"The fill of the circular menus. Redefine me when the secondary color is too close to white."

	^ self secondaryColor
]

{ #category : #'private - tokens' }
ToPastelTheme class >> circularMenuTokens [

	^ {
		  (#'color-bg-circular-menu' -> self circularMenuColor).
		  (#'color-bg-circular-menu-hover' -> (self colorNamed: #accent)).
		  (#'color-text-circular-menu-hover' -> Color black).
		  (#'color-border-circular-menu' -> self borderColor) }
]

{ #category : #palette }
ToPastelTheme class >> colorNamed: aSymbol [

	^ Color fromHexString: (self palette at: (self palette indexOf: aSymbol) + 1)
]

{ #category : #accessing }
ToPastelTheme class >> defaultColorPrimary [

	^ self colorNamed: #ink
]

{ #category : #accessing }
ToPastelTheme class >> defaultTokenProperties [
	"The last value of a token wins, so mine replace the inherited ones."

	| tokens |
	tokens := self surfaceTokens , self headerTokens , self windowTokens , self scrollbarTokens , self circularMenuTokens
	          , self textTokens , self headingTokens , self inkTokens , self switchTokens , self selectionTokens , self stateTokens.
	^ super defaultTokenProperties , (tokens collect: [ :each | ToTokenProperty name: each key value: each value ])
]

{ #category : #examples }
ToPastelTheme class >> exampleList [
	"A heading, and a list with a selected item."

	<example>
	| space list |
	list := ToListElement new.
	list nodeBuilder: [ :node :item :holder | node addChild: (ToLabel text: item) ].
	list dataAccessor addAll: (Color registeredColorNames collect: [ :each | each asString ]).
	list useScrollbar: true.
	list matchParent.
	list selecter selectIndex: 2.
	space := BlSpace new.
	space toTheme: self instanceDefault.
	space root layout: (BlLinearLayout vertical cellSpacing: 10).
	space root padding: (BlInsets all: 20).
	space root addChild: ((ToLabel text: space toTheme class label)
		 addStamp: #H1;
		 yourself).
	space root addChild: list.
	space show.
	^ space
]

{ #category : #'private - tokens' }
ToPastelTheme class >> headerTokens [

	| softAccent |
	softAccent := self colorNamed: #softAccent.
	^ {
		  (#'color-bg-header' -> softAccent).
		  (#'color-bg-button' -> softAccent).
		  (#'color-bg-button-checked' -> (self colorNamed: #accent)).
		  (#'color-text-button-checked' -> Color black).
		  (#'color-primary-unchecked' -> self secondaryColor) }
]

{ #category : #'private - tokens' }
ToPastelTheme class >> headingTokens [

	| ink |
	ink := self colorNamed: #ink.
	^ {
		  (#'color-heading-H1' -> ink).
		  (#'color-heading-H2' -> ink).
		  (#'color-heading-H3' -> ink).
		  (#'color-heading-H4' -> Color black).
		  (#'color-heading-H5' -> Color black).
		  (#'font-weight-heading-attribute' -> BlFontWeightAttribute bold) }
]

{ #category : #'private - tokens' }
ToPastelTheme class >> inkTokens [

	| ink |
	ink := self colorNamed: #ink.
	^ {
		  (#'color-primary' -> ink).
		  (#'color-primary-checked' -> ink).
		  (#'color-primary-pressed' -> (ink alphaMixed: 0.8 with: Color black)).
		  (#'color-primary-hover' -> (ink alpha: 0.15)).
		  (#'color-primary-indeterminate' -> (ink alpha: 0.5)).
		  (#'color-border-indeterminate' -> ink).
		  (#'text-color-primary-checked' -> Color white).
		  (#'checkbox-color' -> ink).
		  (#'color-link' -> ink).
		  (#'color-link-hover' -> ink).
		  (#'color-link-active' -> ink) }
]

{ #category : #instances }
ToPastelTheme class >> instanceDefault [

	<sampleInstance>
	^ self isAbstract
		  ifTrue: [ ToNaranTheme new ]
		  ifFalse: [ self new ]
]

{ #category : #testing }
ToPastelTheme class >> isAbstract [

	^ self == ToPastelTheme
]

{ #category : #accessing }
ToPastelTheme class >> label [

	^ 'Pastel'
]

{ #category : #palette }
ToPastelTheme class >> palette [
	"Answer an array alternating color names and hexadecimal values.
	- primary is the color of the page,
	- accent is the color of the selection, and softAccent the one of the headers and buttons,
	- hover and tooltip are colors of the Pharo theme,
	- ink is a dark color for the texts and the marks: it can be read on all the other ones.
	The secondary color is computed from primary."

	^ self subclassResponsibility
]

{ #category : #'private - tokens' }
ToPastelTheme class >> scrollbarTokens [

	| ink |
	ink := self colorNamed: #ink.
	^ {
		  (#'color-scrollbar-track' -> ((self colorNamed: #primary) alphaMixed: 0.92 with: Color black)).
		  (#'color-scrollbar-thumb' -> ((self colorNamed: #accent) alphaMixed: 0.6 with: ink)).
		  (#'color-scrollbar-thumb-hover' -> ink) }
]

{ #category : #palette }
ToPastelTheme class >> secondaryColor [
	"The fill of the widgets: a paler tint of the primary color."

	^ (self colorNamed: #primary) alphaMixed: 0.65 with: Color white
]

{ #category : #palette }
ToPastelTheme class >> selectionBorderColor [
	"A darker and more saturated shade of the accent color."

	| accent |
	accent := self colorNamed: #accent.
	^ Color h: accent hue s: (accent saturation * 1.8 min: 1) v: 0.7
]

{ #category : #'private - tokens' }
ToPastelTheme class >> selectionTokens [

	| accent unfocused |
	accent := self colorNamed: #accent.
	unfocused := accent alphaMixed: 0.6 with: Color white.
	^ {
		  (#'selected-focused-foreground' -> Color black).
		  (#'selected-unfocused-foreground' -> Color black).
		  (#'border-color-primary-selection' -> self selectionBorderColor).
		  (#'focus-border-paint' -> self selectionBorderColor).
		  (#'color-list-primary-selection-focused' -> accent).
		  (#'color-list-primary-selection-over-focused' -> (accent alpha: 0.5)).
		  (#'color-list-primary-selection-unfocused' -> unfocused).
		  (#'color-list-primary-selection-over-unfocused' -> (accent alpha: 0.3)).
		  (#'color-primary-selection-focused' -> accent).
		  (#'color-primary-selection-over-focused' -> (accent alpha: 0.5)).
		  (#'color-primary-selection-unfocused' -> unfocused).
		  (#'color-primary-selection-over-unfocused' -> (accent alpha: 0.3)).
		  "Translucent, because it follows the mouse over the selected items."
		  (#'color-secondary-selection' -> (((self colorNamed: #hover) alphaMixed: 0.7 with: Color black) alpha: 0.5)).
		  (#'tab-color-secondary-selection' -> (self colorNamed: #hover)) }
]

{ #category : #'private - tokens' }
ToPastelTheme class >> stateTokens [
	"Darker than the colors of the Pharo themes, which are hard to read on some window colors."

	| red |
	red := Color fromHexString: 'ad0000'.
	^ {
		  (#'color-error' -> red).
		  (#'color-error-hover' -> (red alphaMixed: 0.8 with: Color white)).
		  (#'color-error-pressed' -> (red alphaMixed: 0.8 with: Color black)).
		  (#'border-color-danger-selection' -> red).
		  (#'color-success' -> (Color fromHexString: '005f00')).
		  (#'color-warning' -> (Color fromHexString: '664f00')) }
]

{ #category : #'private - tokens' }
ToPastelTheme class >> surfaceTokens [

	^ {
		  (#'background-color' -> (self colorNamed: #primary)).
		  (#'color-bg-container' -> self secondaryColor).
		  "A paler tint looks white. In a widget, the border shows the field."
		  (#'color-bg-text-field' -> self secondaryColor).
		  (#'color-bg-tooltip' -> (self colorNamed: #tooltip)).
		  (#'color-border' -> self borderColor).
		  "The outline of the accordions, lists and menus. The border color of Pharo cannot be seen on the primary colors."
		  (#'border-paint' -> (Color fromHexString: '707070')).
		  (#'segmented-background' -> (self colorNamed: #softAccent)) }
]

{ #category : #'private - tokens' }
ToPastelTheme class >> switchTokens [
	"The handle is dark, because a white one cannot be seen on a pale accent."

	^ {
		  (#'switch-checked-background' -> (self colorNamed: #accent)).
		  (#'switch-unchecked-background' -> ((self colorNamed: #primary) alphaMixed: 0.85 with: Color black)).
		  (#'switch-handle-enabled-background' -> (self colorNamed: #ink)) }
]

{ #category : #'private - tokens' }
ToPastelTheme class >> textTokens [

	| secondary |
	secondary := Color fromHexString: '505050'.
	^ {
		  (#'color-text' -> Color black).
		  (#'color-text-heading' -> Color black).
		  (#'color-text-description' -> secondary).
		  (#'color-text-secondary' -> secondary).
		  (#'color-text-placeholder' -> Color gray).
		  (#'color-text-disabled' -> Color gray).
		  (#'color-image-disabled' -> Color gray).
		  (#'text-foreground-in-tooltip' -> Color black) }
]

{ #category : #'private - tokens' }
ToPastelTheme class >> windowTokens [

	| shadow |
	shadow := Color black alpha: 0.3.
	^ {
		  (#'color-bg-window' -> self secondaryColor).
		  (#'color-bg-window-title' -> (self colorNamed: #softAccent)).
		  (#'color-border-window' -> Color gray).
		  (#'effect-window' -> (BlGaussianShadowEffect color: shadow width: 20 offset: 0 @ 4)).
		  (#'effect-window-menu' -> (BlGaussianShadowEffect color: shadow width: 15 offset: 0 @ 0)) }
]

{ #category : #'skin creation' }
ToPastelTheme >> newSkinFor: anElement [

	^ anElement newCatppuccinSkin
]
