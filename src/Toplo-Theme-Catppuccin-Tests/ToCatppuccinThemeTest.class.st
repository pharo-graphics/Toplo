Class {
	#name : #ToCatppuccinThemeTest,
	#superclass : #BlSpaceTestCase,
	#instVars : [
		'previousTheme'
	],
	#category : #'Toplo-Theme-Catppuccin-Tests'
}

{ #category : #helpers }
ToCatppuccinThemeTest >> assertReadable: aForegroundToken on: backgroundTokens in: aThemeClass [
	"The backgrounds are drawn one over the other, the last one on top.
	4.5 is the minimal contrast that WCAG 2 (AA) asks for a text of normal size."

	| theme valueOf background luminances contrast |
	theme := aThemeClass new.
	valueOf := [ :name | (theme tokenProperties reverse detect: [ :each | each name = name ]) value ].
	background := valueOf value: #'color-bg-container'.
	backgroundTokens do: [ :each |
		| color |
		color := valueOf value: each.
		background := background alphaMixed: 1 - color alpha with: (color alpha: 1.0) ].
	luminances := {
		              (self luminanceOf: (valueOf value: aForegroundToken)).
		              (self luminanceOf: background) }.
	contrast := luminances max + 0.05 / (luminances min + 0.05).
	self assert: contrast >= 4.5 description: [
		'{1}: contrast of {2} on {3} is {4}' format: {
			aThemeClass name.
			aForegroundToken.
			backgroundTokens.
			(contrast printShowingDecimalPlaces: 2) } ]
]

{ #category : #helpers }
ToCatppuccinThemeTest >> foregroundOf: aLabel [

	^ ((aLabel text attributesAt: 1) detect: [ :each | each isKindOf: BlTextForegroundAttribute ]) paint asBlPaint color
]

{ #category : #helpers }
ToCatppuccinThemeTest >> luminanceOf: aColor [
	"Relative luminance, as defined by WCAG 2."

	| linear |
	linear := [ :c |
		          c <= 0.03928
			          ifTrue: [ c / 12.92 ]
			          ifFalse: [ c + 0.055 / 1.055 raisedTo: 2.4 ] ].
	^ 0.2126 * (linear value: aColor red) + (0.7152 * (linear value: aColor green)) + (0.0722 * (linear value: aColor blue))
]

{ #category : #running }
ToCatppuccinThemeTest >> setUp [

	previousTheme := Toplo lastInstalledTheme.
	super setUp
]

{ #category : #helpers }
ToCatppuccinThemeTest >> showCircularMenuSectorIn: aThemeClass [

	| menu |
	menu := ToCircularMenuList new.
	#( 'Cut' 'Copy' 'Paste' ) do: [ :each | menu addItem: (ToMenuItem new labelText: each) ].
	menu extent: 200 @ 200.
	space deferAndSettle: [
		space toTheme: aThemeClass new.
		space root addChild: menu ].
	menu allChildrenBreadthFirstDo: [ :each | (each isKindOf: ToCircularMenuNodeContainer) ifTrue: [ ^ each ] ].
	self fail: 'The menu has no sector'
]

{ #category : #helpers }
ToCatppuccinThemeTest >> showLabelStamped: aCollection in: aThemeClass [

	| label |
	label := ToLabel text: 'Title'.
	label addAllStamps: aCollection.
	space deferAndSettle: [
		space toTheme: aThemeClass new.
		space root addChild: label ].
	^ label
]

{ #category : #helpers }
ToCatppuccinThemeTest >> showScrollbarIn: aThemeClass [
	"A scrollbar must be attached to a scrollable element: answer the one of a list."

	| list |
	list := ToListElement new.
	list nodeBuilder: [ :node :item :holder | node addChild: (ToLabel text: item asString) ].
	list dataAccessor addAll: (1 to: 50).
	list useScrollbar: true.
	list extent: 200 @ 100.
	space deferAndSettle: [
		space toTheme: aThemeClass new.
		space root addChild: list ].
	list allChildrenBreadthFirstDo: [ :each | (each isKindOf: ToScrollbarElement) ifTrue: [ ^ each ] ].
	self fail: 'The list has no scrollbar'
]

{ #category : #running }
ToCatppuccinThemeTest >> tearDown [

	super tearDown.
	Toplo lastInstalledTheme: previousTheme
]

{ #category : #tests }
ToCatppuccinThemeTest >> testCircularMenuGetsTheColorsOfTheNextTheme [

	| sector |
	sector := self showCircularMenuSectorIn: ToCatppuccinMochaTheme.
	space deferAndSettle: [ space toTheme: ToRawTheme new ].
	self assert: sector background paint color equals: (space root valueOfTokenNamed: #'color-bg-container').
	self assert: (sector valueOfTokenNamed: #'color-primary') equals: (space root valueOfTokenNamed: #'color-primary')
]

{ #category : #tests }
ToCatppuccinThemeTest >> testCircularMenuIsReadable [

	ToCatppuccinTheme subclasses do: [ :theme |
		self assertReadable: #'color-text' on: #( #'color-bg-circular-menu' ) in: theme.
		self assertReadable: #'color-text-circular-menu-hover' on: #( #'color-bg-circular-menu-hover' ) in: theme ]
]

{ #category : #tests }
ToCatppuccinThemeTest >> testCircularMenuLabelTakesItsHoverColorUnderTheMouse [

	| sector label |
	sector := self showCircularMenuSectorIn: ToCatppuccinMacchiatoTheme.
	label := nil.
	sector allChildrenBreadthFirstDo: [ :each | (each isKindOf: ToLabel) ifTrue: [ label := each ] ].
	sector node eventSimulator mouseMoveInside.
	space settle.
	self assert: (self foregroundOf: label) equals: (ToCatppuccinMacchiatoTheme colorNamed: #base)
]

{ #category : #tests }
ToCatppuccinThemeTest >> testCircularMenuSectorChangesUnderTheMouse [

	| sector fill |
	sector := self showCircularMenuSectorIn: ToCatppuccinMacchiatoTheme.
	fill := sector background paint color.
	sector node eventSimulator mouseMoveInside.
	space settle.
	self deny: sector background paint color equals: fill.
	self deny: sector background paint color isTranslucent
]

{ #category : #tests }
ToCatppuccinThemeTest >> testCircularMenuSeparatorDoesNotChangeUnderTheMouse [

	| menu separator fill |
	menu := ToCircularMenuList new.
	menu addItem: (ToMenuItem new labelText: 'Cut').
	menu addItem: ToSeparatorMenuItem new.
	menu addItem: (ToMenuItem new labelText: 'Copy').
	menu extent: 200 @ 200.
	space deferAndSettle: [
		space toTheme: ToCatppuccinMacchiatoTheme new.
		space root addChild: menu ].
	separator := nil.
	menu allChildrenBreadthFirstDo: [ :each |
		((each isKindOf: ToCircularMenuNodeContainer) and: [ each item isKindOf: ToSeparatorMenuItem ]) ifTrue: [ separator := each ] ].
	fill := separator background paint color.
	separator node eventSimulator mouseMoveInside.
	space settle.
	self assert: separator background paint color equals: fill
]

{ #category : #tests }
ToCatppuccinThemeTest >> testCircularMenuStandsOutFromThePage [

	ToCatppuccinTheme subclasses do: [ :theme |
		| fill |
		fill := (self showCircularMenuSectorIn: theme) background paint color.
		self deny: fill equals: (theme colorNamed: #base).
		self deny: fill isTranslucent.
		space deferAndSettle: [ space root removeChildren ] ]
]

{ #category : #tests }
ToCatppuccinThemeTest >> testFlavorsHaveTheSameColorNames [

	| names |
	names := [ :flavor | (1 to: flavor palette size by: 2) collect: [ :i | flavor palette at: i ] ].
	self assert: (names value: ToCatppuccinMochaTheme) asSet size equals: 26.
	ToCatppuccinTheme subclasses do: [ :each | self assert: (names value: each) equals: (names value: ToCatppuccinMochaTheme) ]
]

{ #category : #tests }
ToCatppuccinThemeTest >> testHeadingGetsItsColorBackWhenEnabledAgain [

	| label |
	label := self showLabelStamped: #( H1 ) in: ToCatppuccinLatteTheme.
	space deferAndSettle: [ label disabled: true ].
	self assert: (self foregroundOf: label) equals: (ToCatppuccinLatteTheme colorNamed: #overlay0).
	space deferAndSettle: [ label disabled: false ].
	self assert: (self foregroundOf: label) equals: (ToCatppuccinLatteTheme colorNamed: #red)
]

{ #category : #tests }
ToCatppuccinThemeTest >> testHeadingsAreBiggerThanPlainLabels [

	| heights |
	heights := #( #( H1 ) #( H2 ) #( H3 ) #( H4 ) #( H5 ) #(  ) ) collect: [ :stamps |
		           (self showLabelStamped: stamps in: ToCatppuccinLatteTheme) height ].
	self assert: heights equals: (heights sorted: [ :a :b | a >= b ]).
	self assert: heights asSet size equals: 6
]

{ #category : #tests }
ToCatppuccinThemeTest >> testHeadingsHaveTheirOwnColor [

	self
		assert: (self foregroundOf: (self showLabelStamped: #( H1 ) in: ToCatppuccinLatteTheme))
		equals: (ToCatppuccinLatteTheme colorNamed: #red).
	self
		assert: (self foregroundOf: (self showLabelStamped: #( H2 ) in: ToCatppuccinLatteTheme))
		equals: (ToCatppuccinLatteTheme colorNamed: #peach).
	self
		assert: (self foregroundOf: (self showLabelStamped: #(  ) in: ToCatppuccinLatteTheme))
		equals: (ToCatppuccinLatteTheme colorNamed: #text)
]

{ #category : #tests }
ToCatppuccinThemeTest >> testInnerWindowGetsItsTitleBarBackInTheNextTheme [

	| window paint padding effect |
	window := ToInnerWindow new.
	space deferAndSettle: [
		space toTheme: ToRawTheme new.
		space root addChild: window ].
	paint := window topBarElement background paint.
	padding := window topBarElement padding.
	effect := window effect class.
	space deferAndSettle: [ space toTheme: ToCatppuccinMochaTheme new ].
	self deny: window topBarElement background paint equals: paint.
	self deny: window effect class equals: effect.
	space deferAndSettle: [ space toTheme: ToRawTheme new ].
	self assert: window topBarElement background paint equals: paint.
	self assert: window topBarElement padding equals: padding.
	self assert: window effect class equals: effect
]

{ #category : #tests }
ToCatppuccinThemeTest >> testInnerWindowStandsOutFromThePage [

	ToCatppuccinTheme subclasses do: [ :flavor |
		| window |
		window := ToInnerWindow new.
		space deferAndSettle: [
			space toTheme: flavor new.
			space root addChild: window ].
		self assert: window background paint color equals: (flavor colorNamed: #mantle).
		self assert: window topBarElement background paint color equals: (flavor colorNamed: #surface1).
		self assert: window border paint color equals: (flavor colorNamed: #overlay1) ]
]

{ #category : #tests }
ToCatppuccinThemeTest >> testMeaningWinsOverHeadingLevel [

	self
		assert: (self foregroundOf: (self showLabelStamped: #( H1 success ) in: ToCatppuccinLatteTheme))
		equals: (ToCatppuccinLatteTheme colorNamed: #green)
]

{ #category : #tests }
ToCatppuccinThemeTest >> testOnlyTheFlavorsCanBeDefaultThemes [

	self deny: (Toplo supportedThemeClasses includes: ToCatppuccinTheme).
	self assertCollection: Toplo supportedThemeClasses includesAll: ToCatppuccinTheme subclasses
]

{ #category : #tests }
ToCatppuccinThemeTest >> testScrollbarGetsTheColorsOfTheNextTheme [

	| scrollbar |
	scrollbar := self showScrollbarIn: ToCatppuccinMochaTheme.
	space deferAndSettle: [ space toTheme: ToRawTheme new ].
	self assert: scrollbar background paint color equals: (space root valueOfTokenNamed: #'scrollbar-background').
	self
		assert: (self thumbOf: scrollbar) background paint color
		equals: (space root valueOfTokenNamed: #'scrollbar-thumb-background')
]

{ #category : #tests }
ToCatppuccinThemeTest >> testScrollbarTakesTheColorsOfTheFlavor [

	| scrollbar |
	scrollbar := self showScrollbarIn: ToCatppuccinMochaTheme.
	self assert: scrollbar background paint color equals: (ToCatppuccinMochaTheme colorNamed: #mantle).
	self assert: (self thumbOf: scrollbar) background paint color equals: (ToCatppuccinMochaTheme colorNamed: #surface2)
]

{ #category : #tests }
ToCatppuccinThemeTest >> testScrollbarThumbTakesTheAccentColorUnderTheMouse [

	| thumb |
	thumb := self thumbOf: (self showScrollbarIn: ToCatppuccinMochaTheme).
	thumb eventSimulator mouseMoveInside.
	space settle.
	self assert: thumb background paint color equals: ToCatppuccinMochaTheme accentColor
]

{ #category : #tests }
ToCatppuccinThemeTest >> testSelectedItemIsReadableUnderTheMouse [
	"The secondary selection follows the mouse and is drawn over the primary one."

	ToCatppuccinTheme subclasses do: [ :each |
		self
			assertReadable: #'selected-focused-foreground'
			on: #( #'color-list-primary-selection-focused' #'color-secondary-selection' )
			in: each.
		self
			assertReadable: #'selected-unfocused-foreground'
			on: #( #'color-primary-selection-unfocused' #'color-secondary-selection' )
			in: each ]
]

{ #category : #tests }
ToCatppuccinThemeTest >> testSelectedItemIsReadableWhenTheListIsFocused [

	ToCatppuccinTheme subclasses do: [ :each |
		self assertReadable: #'selected-focused-foreground' on: #( #'color-list-primary-selection-focused' ) in: each ]
]

{ #category : #tests }
ToCatppuccinThemeTest >> testSelectedItemIsReadableWhenTheListIsNotFocused [
	"The skin uses the first background when the selection is shown, and the second one when the list loses the focus."

	ToCatppuccinTheme subclasses do: [ :each |
		self assertReadable: #'selected-unfocused-foreground' on: #( #'color-list-primary-selection-unfocused' ) in: each.
		self assertReadable: #'selected-unfocused-foreground' on: #( #'color-primary-selection-unfocused' ) in: each ]
]

{ #category : #tests }
ToCatppuccinThemeTest >> testThemeReplacesTheInheritedColors [

	space deferAndSettle: [ space toTheme: ToCatppuccinMochaTheme new ].
	self assert: (space root valueOfTokenNamed: #'background-color') equals: (Color fromHexString: '1e1e2e').
	self assert: (space root valueOfTokenNamed: #'color-primary') equals: (Color fromHexString: 'cba6f7')
]

{ #category : #helpers }
ToCatppuccinThemeTest >> thumbOf: aScrollbar [

	aScrollbar allChildrenBreadthFirstDo: [ :each | (each isKindOf: ToScrollbarThumbElement) ifTrue: [ ^ each ] ].
	self fail: 'The scrollbar has no thumb'
]
