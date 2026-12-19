"
I test the Iris themes, the contrast of their texts, and the skins of `ToColoredTheme`.
The colors used by each widget are tested by `ToColoredThemeTest`, for all the themes.
"
Class {
	#name : #ToIrisThemeTest,
	#superclass : #BlSpaceTestCase,
	#instVars : [
		'previousTheme'
	],
	#category : #'Toplo-Theme-Iris-Tests'
}

{ #category : #helpers }
ToIrisThemeTest >> assertReadable: aForegroundToken on: backgroundTokens in: aThemeClass [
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
ToIrisThemeTest >> foregroundOf: aLabel [

	^ ((aLabel text attributesAt: 1) detect: [ :each | each isKindOf: BlTextForegroundAttribute ]) paint asBlPaint color
]

{ #category : #helpers }
ToIrisThemeTest >> luminanceOf: aColor [
	"Relative luminance, as defined by WCAG 2."

	| linear |
	linear := [ :c |
		          c <= 0.03928
			          ifTrue: [ c / 12.92 ]
			          ifFalse: [ c + 0.055 / 1.055 raisedTo: 2.4 ] ].
	^ 0.2126 * (linear value: aColor red) + (0.7152 * (linear value: aColor green)) + (0.0722 * (linear value: aColor blue))
]

{ #category : #running }
ToIrisThemeTest >> setUp [

	previousTheme := Toplo lastInstalledTheme.
	super setUp
]

{ #category : #helpers }
ToIrisThemeTest >> show: anElement in: aThemeClass [

	space deferAndSettle: [
		space toTheme: aThemeClass new.
		space root addChild: anElement ].
	^ anElement
]

{ #category : #helpers }
ToIrisThemeTest >> showCircularMenuSectorIn: aThemeClass [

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
ToIrisThemeTest >> showLabelStamped: aCollection in: aThemeClass [

	| label |
	label := ToLabel text: 'Title'.
	label addAllStamps: aCollection.
	space deferAndSettle: [
		space toTheme: aThemeClass new.
		space root addChild: label ].
	^ label
]

{ #category : #helpers }
ToIrisThemeTest >> showScrollbarIn: aThemeClass [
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
ToIrisThemeTest >> tearDown [

	super tearDown.
	Toplo lastInstalledTheme: previousTheme
]

{ #category : #tests }
ToIrisThemeTest >> testAccordionAndTableLoseTheirFillInTheNextTheme [

	{
		ToAccordionElement.
		ToTableElement } do: [ :widget |
			| element |
			element := self show: widget new in: ToBlackIrisTheme.
			self deny: element background isTransparent.
			space deferAndSettle: [ space toTheme: ToRawTheme new ].
			self assert: element background isTransparent ]
]

{ #category : #tests }
ToIrisThemeTest >> testAccordionBorderIsVisible [
	"3 is the minimal contrast that WCAG 2 (AA) asks for the outline of a widget."

	self themes do: [ :theme |
		| accordion luminances |
		accordion := ToAccordionElement new.
		space deferAndSettle: [
			space toTheme: theme new.
			space root addChild: accordion ].
		luminances := {
			              (self luminanceOf: accordion border paint color).
			              (self luminanceOf: theme secondaryColor) }.
		self assert: luminances max + 0.05 / (luminances min + 0.05) >= 3 description: [ theme name ] ]
]

{ #category : #tests }
ToIrisThemeTest >> testBlackIrisHeadersAndSelectionsAreShadesOfTheSameColor [

	| tokens valueOf main |
	tokens := ToBlackIrisTheme new tokenProperties reverse.
	valueOf := [ :name | (tokens detect: [ :each | each name = name ]) value ].
	main := valueOf value: #'color-list-primary-selection-focused'.
	#( #'color-bg-header' #'color-list-primary-selection-unfocused' #'color-primary-selection-unfocused'
	   #'border-color-primary-selection' #'focus-border-paint' ) do: [ :each |
		| shade |
		shade := valueOf value: each.
		self deny: shade isTranslucent.
		self deny: shade equals: main.
		self assert: (shade hue - main hue) abs < 10 ]
]

{ #category : #tests }
ToIrisThemeTest >> testCheckedToggleButtonIsReadable [
	"In a segmented list, and alone."

	| testSpace |
	testSpace := BlSpace new.
	testSpace host: BlHeadlessHost default.
	[
		testSpace show.
		{
			ToLatteIrisTheme.
			ToDarkMacchiatoIrisTheme } do: [ :theme |
				| segmented alone buttons |
				segmented := ToWidgetSpecimenCatalog new segmentedLabels.
				alone := ToToggleButton new
					         labelText: 'Alone';
					         yourself.
				testSpace deferAndSettle: [
					testSpace root removeChildren.
					testSpace toTheme: theme new.
					testSpace root addChildren: {
						segmented.
						alone } ].
				testSpace deferAndSettle: [ alone checked: true ].
				buttons := OrderedCollection with: alone.
				segmented allChildrenBreadthFirstDo: [ :each |
					((each isKindOf: ToToggleButton) and: [ each isChecked ]) ifTrue: [ buttons add: each ] ].
				self assert: buttons size equals: 2.
				buttons do: [ :each |
					| foreground |
					foreground := (each label text attributesAt: 1) detect: [ :any | any isKindOf: BlTextForegroundAttribute ].
					self assert: foreground paint equals: (each valueOfTokenNamed: #'color-text-button-checked') ] ] ] ensure: [ testSpace close ]
]

{ #category : #tests }
ToIrisThemeTest >> testCircularMenuGetsTheColorsOfTheNextTheme [

	| sector |
	sector := self showCircularMenuSectorIn: ToBlackIrisTheme.
	space deferAndSettle: [ space toTheme: ToRawTheme new ].
	self assert: sector background paint color equals: (space root valueOfTokenNamed: #'color-bg-container').
	self assert: (sector valueOfTokenNamed: #'color-primary') equals: (space root valueOfTokenNamed: #'color-primary')
]

{ #category : #tests }
ToIrisThemeTest >> testCircularMenuHasAVisibleOutline [

	#( ToBlackIrisTheme ToBlackIrisFrappeTheme ToDarkMacchiatoIrisTheme ) do: [ :name |
		| theme |
		theme := self class environment at: name.
		{
			theme primaryColor.
			theme circularMenuColor } do: [ :fill |
			self assert: (self luminanceOf: theme circularMenuBorderColor) + 0.05 / ((self luminanceOf: fill) + 0.05) >= 1.5 ] ]
]

{ #category : #tests }
ToIrisThemeTest >> testCircularMenuHasTheColorOfTheAccordionHeaders [

	self themes do: [ :theme |
		| accordion sector |
		accordion := self show: ToAccordionElement new in: theme.
		sector := self showCircularMenuSectorIn: theme.
		self assert: sector background paint color equals: accordion header background paint color.
		space deferAndSettle: [ space root removeChildren ] ]
]

{ #category : #tests }
ToIrisThemeTest >> testCircularMenuIsReadable [

	self themes do: [ :theme |
		self assertReadable: #'color-text' on: #( #'color-bg-circular-menu' ) in: theme.
		self assertReadable: #'color-text-circular-menu-hover' on: #( #'color-bg-circular-menu-hover' ) in: theme ]
]

{ #category : #tests }
ToIrisThemeTest >> testCircularMenuLabelTakesItsHoverColorUnderTheMouse [

	| sector label |
	sector := self showCircularMenuSectorIn: ToDarkMacchiatoIrisTheme.
	label := nil.
	sector allChildrenBreadthFirstDo: [ :each | (each isKindOf: ToLabel) ifTrue: [ label := each ] ].
	sector node eventSimulator mouseMoveInside.
	space settle.
	self assert: (self foregroundOf: label) equals: ToDarkMacchiatoIrisTheme textOnAccentColor
]

{ #category : #tests }
ToIrisThemeTest >> testCircularMenuSectorChangesUnderTheMouse [

	| sector fill |
	sector := self showCircularMenuSectorIn: ToDarkMacchiatoIrisTheme.
	fill := sector background paint color.
	sector node eventSimulator mouseMoveInside.
	space settle.
	self deny: sector background paint color equals: fill.
	self deny: sector background paint color isTranslucent
]

{ #category : #tests }
ToIrisThemeTest >> testCircularMenuSeparatorDoesNotChangeUnderTheMouse [

	| menu separator fill |
	menu := ToCircularMenuList new.
	menu addItem: (ToMenuItem new labelText: 'Cut').
	menu addItem: ToSeparatorMenuItem new.
	menu addItem: (ToMenuItem new labelText: 'Copy').
	menu extent: 200 @ 200.
	space deferAndSettle: [
		space toTheme: ToDarkMacchiatoIrisTheme new.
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
ToIrisThemeTest >> testCircularMenuStandsOutFromThePage [

	self themes do: [ :theme |
		| fill |
		fill := (self showCircularMenuSectorIn: theme) background paint color.
		self deny: fill equals: theme primaryColor.
		self deny: fill isTranslucent.
		space deferAndSettle: [ space root removeChildren ] ]
]

{ #category : #tests }
ToIrisThemeTest >> testGhostAccordionHasNoFill [

	| accordion |
	accordion := self
		             show: (ToAccordionElement new
			              addStamp: #ghost;
			              yourself)
		             in: ToBlackIrisTheme.
	self assert: accordion background isTransparent
]

{ #category : #tests }
ToIrisThemeTest >> testHeadingGetsItsColorBackWhenEnabledAgain [

	| label |
	label := self showLabelStamped: #( H1 ) in: ToLatteIrisTheme.
	space deferAndSettle: [ label disabled: true ].
	self assert: (self foregroundOf: label) equals: ToLatteIrisTheme disabledTextColor.
	space deferAndSettle: [ label disabled: false ].
	self assert: (self foregroundOf: label) equals: ToLatteIrisTheme inkColor
]

{ #category : #tests }
ToIrisThemeTest >> testHeadingsAreBiggerThanPlainLabels [

	| heights |
	heights := #( #( H1 ) #( H2 ) #( H3 ) #( H4 ) #( H5 ) #(  ) ) collect: [ :stamps |
		           (self showLabelStamped: stamps in: ToLatteIrisTheme) height ].
	self assert: heights equals: (heights sorted: [ :a :b | a >= b ]).
	self assert: heights asSet size equals: 6
]

{ #category : #tests }
ToIrisThemeTest >> testHeadingsShareTheMainColor [

	self themes do: [ :theme |
		#( H1 H2 H3 H4 H5 ) do: [ :each |
			self assert: (self foregroundOf: (self showLabelStamped: { each } in: theme)) equals: theme inkColor ].
		self assert: (self foregroundOf: (self showLabelStamped: #(  ) in: theme)) equals: theme textColor ]
]

{ #category : #tests }
ToIrisThemeTest >> testInnerWindowGetsItsTitleBarBackInTheNextTheme [

	| window paint padding effect |
	window := ToInnerWindow new.
	space deferAndSettle: [
		space toTheme: ToRawTheme new.
		space root addChild: window ].
	paint := window topBarElement background paint.
	padding := window topBarElement padding.
	effect := window effect class.
	space deferAndSettle: [ space toTheme: ToBlackIrisTheme new ].
	self deny: window topBarElement background paint equals: paint.
	self deny: window effect class equals: effect.
	space deferAndSettle: [ space toTheme: ToRawTheme new ].
	self assert: window topBarElement background paint equals: paint.
	self assert: window topBarElement padding equals: padding.
	self assert: window effect class equals: effect
]

{ #category : #tests }
ToIrisThemeTest >> testInnerWindowStandsOutFromThePage [

	self themes do: [ :flavor |
		| window |
		window := ToInnerWindow new.
		space deferAndSettle: [
			space toTheme: flavor new.
			space root addChild: window ].
		self assert: window background paint color equals: flavor windowColor.
		self assert: window topBarElement background paint color equals: flavor controlColor.
		self assert: window border paint color equals: flavor outlineColor ]
]

{ #category : #tests }
ToIrisThemeTest >> testListsWithTheirOwnRawSkinKeepIt [
	"Not initialized, because a popup list cannot be created without its select."

	{
		ToMultiSelectHeaderListElement.
		ToSelectPopupListElement.
		ToTreeTableListElement } do: [ :each |
		self assert: each basicNew newColoredSkin class equals: each basicNew newRawSkin class ]
]

{ #category : #tests }
ToIrisThemeTest >> testMeaningWinsOverHeadingLevel [

	self
		assert: (self foregroundOf: (self showLabelStamped: #( H1 success ) in: ToLatteIrisTheme))
		equals: ToLatteIrisTheme successColor
]

{ #category : #tests }
ToIrisThemeTest >> testProgressBarShowsItsProgress [
	"The remaining bar is drawn over the progress one, so I look at the pixels.
	I export the root, because the remaining bar is translucent and takes the color of the page."

	self themes do: [ :theme |
		| bar form done remaining |
		bar := ToProgressBar new
			       extent: 200 @ 24;
			       valueInPercentage: 0.5;
			       yourself.
		self show: bar in: theme.
		space settle.
		form := space root exportAsForm.
		done := form colorAt: 50 @ 12.
		remaining := form colorAt: 150 @ 12.
		self assert: (done hue - theme inkColor hue) abs < 10 description: [ theme name ].
		self assert: ((self luminanceOf: done) - (self luminanceOf: remaining)) abs > 0.1 description: [ theme name ].
		space deferAndSettle: [ space root removeChildren ] ]
]

{ #category : #tests }
ToIrisThemeTest >> testProgressCircleTakesTheColorOfTheNextTheme [

	| circle |
	circle := ToProgressCircle new
		          extent: 100 @ 100;
		          valueInPercentage: 0.75;
		          yourself.
	self show: circle in: ToLatteIrisTheme.
	self assert: circle progressBar border paint color equals: ToLatteIrisTheme inkColor.
	space deferAndSettle: [ space toTheme: ToBlackIrisFrappeTheme new ].
	self assert: circle progressBar border paint color equals: ToBlackIrisFrappeTheme inkColor
]

{ #category : #tests }
ToIrisThemeTest >> testScrollbarGetsTheColorsOfTheNextTheme [

	| scrollbar |
	scrollbar := self showScrollbarIn: ToBlackIrisTheme.
	space deferAndSettle: [ space toTheme: ToRawTheme new ].
	self assert: scrollbar background paint color equals: (space root valueOfTokenNamed: #'scrollbar-background').
	self
		assert: (self thumbOf: scrollbar) background paint color
		equals: (space root valueOfTokenNamed: #'scrollbar-thumb-background')
]

{ #category : #tests }
ToIrisThemeTest >> testScrollbarTakesTheColorsOfTheTheme [

	| scrollbar |
	scrollbar := self showScrollbarIn: ToBlackIrisTheme.
	self assert: scrollbar background paint color equals: ToBlackIrisTheme scrollbarTrackColor.
	self assert: (self thumbOf: scrollbar) background paint color equals: ToBlackIrisTheme scrollbarThumbColor
]

{ #category : #tests }
ToIrisThemeTest >> testScrollbarThumbTakesTheHighlightColorUnderTheMouse [

	| thumb |
	thumb := self thumbOf: (self showScrollbarIn: ToDarkMacchiatoIrisTheme).
	thumb eventSimulator mouseMoveInside.
	space settle.
	self assert: thumb background paint color equals: ToDarkMacchiatoIrisTheme highlightColor
]

{ #category : #tests }
ToIrisThemeTest >> testSelectedItemIsReadableUnderTheMouse [
	"The secondary selection follows the mouse and is drawn over the primary one."

	self themes do: [ :each |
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
ToIrisThemeTest >> testSelectedItemIsReadableWhenTheListIsFocused [

	self themes do: [ :each |
		self assertReadable: #'selected-focused-foreground' on: #( #'color-list-primary-selection-focused' ) in: each ]
]

{ #category : #tests }
ToIrisThemeTest >> testSelectedItemIsReadableWhenTheListIsNotFocused [
	"The skin uses the first background when the selection is shown, and the second one when the list loses the focus."

	self themes do: [ :each |
		self assertReadable: #'selected-unfocused-foreground' on: #( #'color-list-primary-selection-unfocused' ) in: each.
		self assertReadable: #'selected-unfocused-foreground' on: #( #'color-primary-selection-unfocused' ) in: each ]
]

{ #category : #tests }
ToIrisThemeTest >> testShadowOfTheWindowsIsVisibleOnADarkPage [

	(self themes select: [ :theme | theme isDark ]) do: [ :theme |
		| window shadow |
		window := self show: ToInnerWindow new in: theme.
		shadow := window effect color.
		self assert: (self luminanceOf: shadow) > (self luminanceOf: theme primaryColor).
		self assert: shadow isTranslucent.
		space deferAndSettle: [ space root removeChildren ] ]
]

{ #category : #tests }
ToIrisThemeTest >> testSwitchHandleIsVisible [
	"3 is the minimal contrast that WCAG 2 (AA) asks for a graphical element."

	self themes do: [ :theme |
		{
			theme accentColor.
			theme switchUncheckedColor } do: [ :fill |
				| luminances |
				luminances := {
					              (self luminanceOf: theme switchHandleColor).
					              (self luminanceOf: fill) }.
				self assert: luminances max + 0.05 / (luminances min + 0.05) >= 3 description: [ theme name ] ] ]
]

{ #category : #tests }
ToIrisThemeTest >> testTagIsReadable [

	self themes do: [ :theme |
		self assertReadable: #'border-color-primary-selection' on: #( #'color-primary-selection-unfocused' ) in: theme ]
]

{ #category : #tests }
ToIrisThemeTest >> testTextFieldsWithTheirOwnRawSkinKeepIt [
	"Not initialized, because a filter field cannot be created without its select."

	{
		ToSelectableLabel.
		ToSelectFilterTextField } do: [ :each |
		self assert: each basicNew newColoredSkin class equals: each basicNew newRawSkin class ]
]

{ #category : #tests }
ToIrisThemeTest >> testTextIsReadableOnTheHeadersAndButtons [

	self themes do: [ :theme |
		#( #'color-bg-header' #'color-bg-button' #'color-bg-window-title' #'segmented-background' ) do: [ :each |
			self assertReadable: #'color-text' on: { each } in: theme ] ]
]

{ #category : #tests }
ToIrisThemeTest >> testTextsAreReadableOnThePageAndInTheWidgets [

	self themes do: [ :theme |
		#( #'background-color' #'color-bg-container' ) do: [ :background |
			#( #'color-text' #'color-text-secondary' #'color-link' #'color-heading-H1' #'color-error' #'color-success' #'color-warning' )
				do: [ :text | self assertReadable: text on: { background } in: theme ] ].
		self assertReadable: #'color-text' on: #( #'color-bg-tooltip' ) in: theme.
		self assertReadable: #'text-color-primary-checked' on: #( #'color-primary-checked' ) in: theme ]
]

{ #category : #tests }
ToIrisThemeTest >> testThemeReplacesTheInheritedColors [

	space deferAndSettle: [ space toTheme: ToBlackIrisTheme new ].
	self assert: (space root valueOfTokenNamed: #'background-color') equals: (Color fromHexString: '11111b').
	self assert: (space root valueOfTokenNamed: #'color-bg-container') equals: ToBlackIrisTheme secondaryColor.
	self assert: (space root valueOfTokenNamed: #'color-primary') equals: (Color fromHexString: 'cba6f7')
]

{ #category : #tests }
ToIrisThemeTest >> testWidgetsStandOutFromThePage [

	self themes do: [ :theme |
		{
			ToAccordionElement.
			ToTableElement.
			ToTreeElement.
			ToListElement } do: [ :widget |
				| fill |
				fill := (self show: widget new in: theme) background paint color.
				self assert: fill equals: theme secondaryColor.
				self deny: fill equals: space root background paint color ] ]
]

{ #category : #helpers }
ToIrisThemeTest >> themes [

	^ {
		  ToBlackIrisTheme.
		  ToBlackIrisFrappeTheme.
		  ToDarkMacchiatoIrisTheme.
		  ToLatteIrisTheme }
]

{ #category : #helpers }
ToIrisThemeTest >> thumbOf: aScrollbar [

	aScrollbar allChildrenBreadthFirstDo: [ :each | (each isKindOf: ToScrollbarThumbElement) ifTrue: [ ^ each ] ].
	self fail: 'The scrollbar has no thumb'
]
