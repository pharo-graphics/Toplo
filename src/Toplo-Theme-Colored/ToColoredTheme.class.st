"
I am the abstract theme of the themes defined by six colors. My subclasses choose the colors, and I map them to the tokens read by the skins. So all my themes use their colors in the same way in all the widgets.

## Examples

```
ToColoredTheme exampleHeadings
```

## Design Rationale

- A theme has three main colors. The primary one covers most of a window (around 60%), the secondary one the widgets (around 30%), and the accent the parts to notice (10 to 20%). These shares are a guide, not a rule: what matters is where each color is used.
- Primary (`primaryColor`): the page, the panes and the ghost accordions.
- Secondary (`secondaryColor`): the body of the lists, trees, tables, accordions, inner windows, text fields and circular menus, the checkboxes and the selects.
- Accent (`accentColor`): the selected items, the checked toggle buttons (so the selected segment of a segmented list), the switches that are on, and the sector of a circular menu under the mouse. `selectionBorderColor`, another shade of it, draws the border of the selected items and of the focused lists.
- Soft accent (`softAccentColor`): the headers of the accordions and tables, and the selections without the focus.
- Control (`controlColor`): the buttons, the title bars and the segmented lists. It is the soft accent unless a theme chooses another color.
- Ink (`inkColor`): the headings and the checked marks, and by default the links and what is under the mouse (`linkColor` and `highlightColor`).
- The skins never read a color of mine: they ask for a token. Only the methods of my protocol `private - tokens` know which color a token takes, and my subclasses do not redefine them.
- A theme has only six colors (see `palette`). The other ones are computed from them, so a theme stays sober and is quick to define. `ToDarkColoredTheme` computes them for the dark themes.
- I extend `ToRawTheme` because the raw skins cover all the widgets and take most of their colors from tokens. My own skins, named `ToColored…Skin`, replace the ones that do not.

## Usage

1. `BlSpace>>toTheme:` installs an instance of one of my subclasses in a space.
2. `newSkinFor:` asks each element for its skin with `newColoredSkin`.
3. The skins ask their element for the tokens built by `defaultTokenProperties`.

To create a light theme, subclass me and define `label` and `palette`. Subclass `ToDarkColoredTheme` for a dark one. Then redefine the methods of the protocol `colors` only where the computed color does not fit.

To give a skin to another widget, override `newColoredSkin` in its class.
"
Class {
	#name : #ToColoredTheme,
	#superclass : #ToRawTheme,
	#category : #'Toplo-Theme-Colored'
}

{ #category : #colors }
ToColoredTheme class >> accentColor [
	"The color of what must be noticed: the selected and checked elements."

	^ self colorNamed: #accent
]

{ #category : #colors }
ToColoredTheme class >> borderColor [
	"The discreet borders."

	^ self shade: 0.25
]

{ #category : #testing }
ToColoredTheme class >> canBeDefault [

	^ self isAbstract not
]

{ #category : #colors }
ToColoredTheme class >> circularMenuBorderColor [

	^ self borderColor
]

{ #category : #colors }
ToColoredTheme class >> circularMenuColor [

	^ self secondaryColor
]

{ #category : #'private - tokens' }
ToColoredTheme class >> circularMenuTokens [
	"The fills must be opaque because a circular context menu is opened over other widgets."

	^ {
		  (#'color-bg-circular-menu' -> self circularMenuColor).
		  (#'color-bg-circular-menu-hover' -> self accentColor).
		  (#'color-text-circular-menu-hover' -> self textOnAccentColor).
		  (#'color-border-circular-menu' -> self circularMenuBorderColor) }
]

{ #category : #palette }
ToColoredTheme class >> colorNamed: aSymbol [

	^ Color fromHexString: (self palette at: (self palette indexOf: aSymbol) + 1)
]

{ #category : #colors }
ToColoredTheme class >> controlColor [
	"The fill of the buttons, title bars and segmented lists."

	^ self softAccentColor
]

{ #category : #accessing }
ToColoredTheme class >> defaultColorPrimary [

	^ self inkColor
]

{ #category : #accessing }
ToColoredTheme class >> defaultTokenProperties [
	"The last value of a token wins, so mine replace the inherited ones."

	| tokens |
	tokens := self surfaceTokens , self headerTokens , self windowTokens , self scrollbarTokens , self circularMenuTokens
	          , self textTokens , self headingTokens , self inkTokens , self switchTokens , self selectionTokens , self stateTokens.
	^ super defaultTokenProperties , (tokens collect: [ :each | ToTokenProperty name: each key value: each value ])
]

{ #category : #colors }
ToColoredTheme class >> disabledTextColor [

	^ Color gray
]

{ #category : #colors }
ToColoredTheme class >> errorColor [

	^ Color fromHexString: 'ad0000'
]

{ #category : #'private - tokens' }
ToColoredTheme class >> exampleHeadings [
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
ToColoredTheme class >> exampleList [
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

{ #category : #colors }
ToColoredTheme class >> fieldColor [
	"The fill of the text fields."

	^ self secondaryColor
]

{ #category : #'private - tokens' }
ToColoredTheme class >> headerTokens [

	^ {
		  (#'color-bg-header' -> self softAccentColor).
		  (#'color-bg-button' -> self controlColor).
		  (#'segmented-background' -> self controlColor).
		  (#'color-bg-button-checked' -> self accentColor).
		  (#'color-text-button-checked' -> self textOnAccentColor) }
]

{ #category : #'private - tokens' }
ToColoredTheme class >> headingTokens [
	"The headings share one color: their size tells their level."

	^ {
		  (#'color-heading-H1' -> self inkColor).
		  (#'color-heading-H2' -> self inkColor).
		  (#'color-heading-H3' -> self inkColor).
		  (#'color-heading-H4' -> self inkColor).
		  (#'color-heading-H5' -> self inkColor).
		  (#'font-weight-heading-attribute' -> BlFontWeightAttribute bold) }
]

{ #category : #colors }
ToColoredTheme class >> highlightColor [
	"The color of the links and scrollbar thumbs under the mouse."

	^ self inkColor
]

{ #category : #colors }
ToColoredTheme class >> hoverColor [
	"Translucent, because it follows the mouse over the selected items."

	^ ((self colorNamed: #hover) alphaMixed: 0.7 with: Color black) alpha: 0.5
]

{ #category : #colors }
ToColoredTheme class >> inkColor [
	"The color of the headings, links and marks."

	^ self colorNamed: #ink
]

{ #category : #'private - tokens' }
ToColoredTheme class >> inkTokens [

	| ink |
	ink := self inkColor.
	^ {
		  (#'color-primary' -> ink).
		  (#'color-primary-checked' -> ink).
		  (#'color-primary-unchecked' -> self secondaryColor).
		  (#'color-primary-pressed' -> (ink alphaMixed: 0.8 with: Color black)).
		  (#'color-primary-hover' -> (ink alpha: 0.15)).
		  (#'color-primary-indeterminate' -> (ink alpha: 0.5)).
		  (#'color-border-indeterminate' -> ink).
		  (#'text-color-primary-checked' -> self textOnInkColor).
		  (#'checkbox-color' -> ink).
		  (#'color-link' -> self linkColor).
		  (#'color-link-hover' -> self highlightColor).
		  (#'color-link-active' -> self highlightColor) }
]

{ #category : #'private - tokens' }
ToColoredTheme class >> instanceDefault [

	<sampleInstance>
	^ self isAbstract
		  ifTrue: [ (self allSubclasses detect: [ :each | each isAbstract not ]) new ]
		  ifFalse: [ self new ]
]

{ #category : #testing }
ToColoredTheme class >> isAbstract [

	^ self == ToColoredTheme
]

{ #category : #testing }
ToColoredTheme class >> isDark [

	^ false
]

{ #category : #accessing }
ToColoredTheme class >> label [

	^ 'Colored'
]

{ #category : #colors }
ToColoredTheme class >> linkColor [

	^ self inkColor
]

{ #category : #colors }
ToColoredTheme class >> outlineColor [
	"The outline of the accordions, lists, menus and inner windows. It must be seen on the primary color."

	^ self shade: 0.55
]

{ #category : #palette }
ToColoredTheme class >> palette [
	"Answer an array alternating color names and hexadecimal values. A theme has six colors:
	- primary is the color of the page,
	- accent is the color of the selection, and softAccent the one of the headers and buttons: the text must be readable on it,
	- hover is the color of what is under the mouse, and tooltip the one of the tooltips,
	- ink is the color of the headings and marks: it must be readable on all the other ones, except accent in a dark theme.
	The other colors are computed from these ones."

	^ self subclassResponsibility
]

{ #category : #colors }
ToColoredTheme class >> placeholderTextColor [

	^ Color gray
]

{ #category : #colors }
ToColoredTheme class >> primaryColor [
	"The color of the page, which covers most of a window."

	^ self colorNamed: #primary
]

{ #category : #colors }
ToColoredTheme class >> progressColor [
	"The part already done of the progress bars and circles, and the button of the sliders."

	^ self inkColor
]

{ #category : #colors }
ToColoredTheme class >> scrollbarThumbColor [

	^ self accentColor alphaMixed: 0.6 with: self inkColor
]

{ #category : #'private - tokens' }
ToColoredTheme class >> scrollbarTokens [

	^ {
		  (#'color-scrollbar-track' -> self scrollbarTrackColor).
		  (#'color-scrollbar-thumb' -> self scrollbarThumbColor).
		  (#'color-scrollbar-thumb-hover' -> self highlightColor) }
]

{ #category : #colors }
ToColoredTheme class >> scrollbarTrackColor [

	^ self primaryColor alphaMixed: 0.92 with: self textColor
]

{ #category : #colors }
ToColoredTheme class >> secondaryColor [
	"The fill of the widgets: a paler tint of the primary color."

	^ self primaryColor alphaMixed: 0.65 with: Color white
]

{ #category : #colors }
ToColoredTheme class >> secondaryTextColor [

	^ self shade: 0.7
]

{ #category : #colors }
ToColoredTheme class >> selectionBorderColor [
	"The border of the selected items and of the focused lists, and the text of the tags: a darker and more saturated shade of the accent color."

	| accent |
	accent := self accentColor.
	^ Color h: accent hue s: (accent saturation * 1.8 min: 1) v: 0.7
]

{ #category : #'private - tokens' }
ToColoredTheme class >> selectionTokens [

	| accent |
	accent := self accentColor.
	^ {
		  (#'selected-focused-foreground' -> self textOnAccentColor).
		  (#'selected-unfocused-foreground' -> self textColor).
		  (#'border-color-primary-selection' -> self selectionBorderColor).
		  (#'focus-border-paint' -> self selectionBorderColor).
		  (#'color-list-primary-selection-focused' -> accent).
		  (#'color-list-primary-selection-over-focused' -> (accent alpha: 0.4)).
		  (#'color-list-primary-selection-unfocused' -> self softAccentColor).
		  (#'color-list-primary-selection-over-unfocused' -> (accent alpha: 0.2)).
		  (#'color-primary-selection-focused' -> self textSelectionColor).
		  (#'color-primary-selection-over-focused' -> (accent alpha: 0.4)).
		  (#'color-primary-selection-unfocused' -> self softAccentColor).
		  (#'color-primary-selection-over-unfocused' -> (accent alpha: 0.2)).
		  (#'color-primary-selection-disabled' -> (self shade: 0.15)).
		  (#'color-secondary-selection' -> self hoverColor).
		  (#'tab-color-secondary-selection' -> self tabHoverColor) }
]

{ #category : #colors }
ToColoredTheme class >> shade: aNumber [
	"The secondary color, closer to the text color when aNumber grows from 0 to 1."

	^ self secondaryColor alphaMixed: 1 - aNumber with: self textColor
]

{ #category : #colors }
ToColoredTheme class >> shadowColor [

	^ Color black alpha: 0.3
]

{ #category : #colors }
ToColoredTheme class >> softAccentColor [
	"A softer shade of the accent color, for the headers, the buttons and the selections without the focus."

	^ self colorNamed: #softAccent
]

{ #category : #'private - tokens' }
ToColoredTheme class >> stateTokens [

	| error |
	error := self errorColor.
	^ {
		  (#'color-error' -> error).
		  (#'color-error-bg' -> (error alpha: 0.15)).
		  (#'color-error-hover' -> (error alphaMixed: 0.8 with: Color white)).
		  (#'color-error-pressed' -> (error alphaMixed: 0.8 with: Color black)).
		  (#'border-color-danger-selection' -> error).
		  (#'color-success' -> self successColor).
		  (#'color-warning' -> self warningColor) }
]

{ #category : #colors }
ToColoredTheme class >> successColor [

	^ Color fromHexString: '005f00'
]

{ #category : #'private - tokens' }
ToColoredTheme class >> surfaceTokens [

	^ {
		  (#'background-color' -> self primaryColor).
		  (#'color-bg-container' -> self secondaryColor).
		  "Translucent, because the progress bars and circles draw it over the part already done."
		  (#'color-bg-container-disabled' -> (self textColor alpha: 0.08)).
		  (#'color-progress' -> self progressColor).
		  (#'color-bg-text-field' -> self fieldColor).
		  (#'color-bg-tooltip' -> self tooltipColor).
		  (#'color-bg-text-active' -> (self shade: 0.15)).
		  (#'color-bg-text-hover' -> (self shade: 0.08)).
		  (#'color-border' -> self borderColor).
		  (#'color-border-disabled' -> (self shade: 0.08)).
		  (#'border-paint' -> self outlineColor).
		  (#'text-editor-background-disabled' -> (self shade: 0.08)).
		  (#'divider-hovered-background' -> (self shade: 0.08)).
		  (#'divider-pressed-background' -> (self shade: 0.15)) }
]

{ #category : #colors }
ToColoredTheme class >> switchHandleColor [
	"It must be seen on the accent color and on the one of an unchecked switch."

	^ self inkColor
]

{ #category : #'private - tokens' }
ToColoredTheme class >> switchTokens [

	^ {
		  (#'switch-checked-background' -> self accentColor).
		  (#'switch-unchecked-background' -> self switchUncheckedColor).
		  (#'switch-disabled-background' -> (self shade: 0.15)).
		  (#'switch-handle-enabled-background' -> self switchHandleColor).
		  (#'switch-handle-disabled-background' -> self disabledTextColor) }
]

{ #category : #colors }
ToColoredTheme class >> switchUncheckedColor [

	^ self primaryColor alphaMixed: 0.85 with: self textColor
]

{ #category : #colors }
ToColoredTheme class >> tabHoverColor [

	^ self colorNamed: #hover
]

{ #category : #colors }
ToColoredTheme class >> textColor [

	^ Color black
]

{ #category : #colors }
ToColoredTheme class >> textOnAccentColor [

	^ Color black
]

{ #category : #colors }
ToColoredTheme class >> textOnInkColor [

	^ Color white
]

{ #category : #colors }
ToColoredTheme class >> textSelectionColor [
	"The fill of the selected items of an album."

	^ self accentColor
]

{ #category : #'private - tokens' }
ToColoredTheme class >> textTokens [

	^ {
		  (#'sh-style-table' -> (self isDark
			    ifTrue: [ self darkStyleTable ]
			    ifFalse: [ self lightStyleTable ])).
		  (#'color-text' -> self textColor).
		  (#'color-text-heading' -> self textColor).
		  (#'color-text-description' -> self secondaryTextColor).
		  (#'color-text-secondary' -> self secondaryTextColor).
		  (#'color-text-placeholder' -> self placeholderTextColor).
		  (#'color-text-disabled' -> self disabledTextColor).
		  (#'color-image-disabled' -> self disabledTextColor).
		  (#'color-text-light-solid' -> self textOnInkColor).
		  (#'color-image-light-solid' -> self textOnInkColor).
		  (#'text-foreground-in-tooltip' -> self textColor) }
]

{ #category : #colors }
ToColoredTheme class >> tooltipColor [

	^ self colorNamed: #tooltip
]

{ #category : #colors }
ToColoredTheme class >> warningColor [

	^ Color fromHexString: '664f00'
]

{ #category : #colors }
ToColoredTheme class >> windowColor [
	"The body of the inner windows."

	^ self secondaryColor
]

{ #category : #'private - tokens' }
ToColoredTheme class >> windowTokens [

	^ {
		  (#'color-bg-window' -> self windowColor).
		  (#'color-bg-window-title' -> self controlColor).
		  (#'color-border-window' -> self outlineColor).
		  (#'effect-window' -> (BlGaussianShadowEffect color: self shadowColor width: 20 offset: 0 @ 4)).
		  (#'effect-window-menu' -> (BlGaussianShadowEffect color: self shadowColor width: 15 offset: 0 @ 0)) }
]

{ #category : #'skin creation' }
ToColoredTheme >> newSkinFor: anElement [

	^ anElement newColoredSkin
]
