"
I test `ToPastelTheme` and its subclasses: the mapping of their colors to tokens, and the contrast of the texts.
The skins are those of `ToColoredTheme`, tested by `ToIrisThemeTest`.
"
Class {
	#name : #ToPastelThemeTest,
	#superclass : #BlSpaceTestCase,
	#instVars : [
		'previousTheme'
	],
	#category : #'Toplo-Theme-Pastels-Tests'
}

{ #category : #helpers }
ToPastelThemeTest >> assertReadable: aForegroundToken on: aBackgroundToken [
	"4.5 is the minimal contrast that WCAG 2 (AA) asks for a text of normal size."

	self pastelAndBlackThemes do: [ :theme |
		| background contrast |
		background := self valueOf: aBackgroundToken in: theme.
		self deny: background isTranslucent.
		contrast := self contrastOf: (self valueOf: aForegroundToken in: theme) with: background.
		self assert: contrast >= 4.5 description: [
			'{1}: contrast of {2} on {3} is {4}' format: {
				theme name.
				aForegroundToken.
				aBackgroundToken.
				(contrast printShowingDecimalPlaces: 2) } ] ]
]

{ #category : #helpers }
ToPastelThemeTest >> colorOf: aTokenName over: aColor in: aThemeClass [

	| color |
	color := self valueOf: aTokenName in: aThemeClass.
	^ aColor alphaMixed: 1 - color alpha with: (color alpha: 1.0)
]

{ #category : #helpers }
ToPastelThemeTest >> contrastOf: aColor with: anotherColor [

	| luminances |
	luminances := {
		              (self luminanceOf: aColor).
		              (self luminanceOf: anotherColor) }.
	^ luminances max + 0.05 / (luminances min + 0.05)
]

{ #category : #helpers }
ToPastelThemeTest >> luminanceOf: aColor [
	"Relative luminance, as defined by WCAG 2."

	| linear |
	linear := [ :c |
		          c <= 0.03928
			          ifTrue: [ c / 12.92 ]
			          ifFalse: [ c + 0.055 / 1.055 raisedTo: 2.4 ] ].
	^ 0.2126 * (linear value: aColor red) + (0.7152 * (linear value: aColor green)) + (0.0722 * (linear value: aColor blue))
]

{ #category : #helpers }
ToPastelThemeTest >> pastelAndBlackThemes [

	^ ToPastelTheme subclasses asArray , { ToBlackNaranTheme. ToBlackBlueishTheme }
]

{ #category : #running }
ToPastelThemeTest >> setUp [

	previousTheme := Toplo lastInstalledTheme.
	super setUp
]

{ #category : #helpers }
ToPastelThemeTest >> show: anElement in: aThemeClass [

	space deferAndSettle: [
		space toTheme: aThemeClass new.
		space root addChild: anElement ].
	^ anElement
]

{ #category : #running }
ToPastelThemeTest >> tearDown [

	super tearDown.
	Toplo lastInstalledTheme: previousTheme
]

{ #category : #tests }
ToPastelThemeTest >> testAccordionIsVisiblyTinted [
	"Closer to the primary color than to white, but not the primary color."

	| fill primary |
	fill := (self show: ToAccordionElement new in: ToBluishTheme) background paint color.
	primary := ToBluishTheme colorNamed: #primary.
	self assert: fill saturation > (primary saturation / 2).
	self assert: fill saturation < primary saturation
]

{ #category : #tests }
ToPastelThemeTest >> testBlackBlueishTakesItsColorsFromNaran [

	self assert: ToBlackBlueishTheme accentColor equals: ToNaranTheme accentColor.
	self assert: ToBlackBlueishTheme inkColor equals: ToNaranTheme primaryColor.
	self assert: (ToBlackBlueishTheme primaryColor hue - ToNaranTheme primaryColor hue) abs < 5.
	self assert: (ToBlackBlueishTheme secondaryColor hue - ToNaranTheme primaryColor hue) abs < 5
]

{ #category : #tests }
ToPastelThemeTest >> testBlackNaranIsOrange [

	self assert: ToBlackNaranTheme accentColor equals: ToNaranTheme primaryColor.
	#( primary softAccent hover tooltip ink ) do: [ :each |
		self assert: ((ToBlackNaranTheme colorNamed: each) hue between: 25 and: 45) ]
]

{ #category : #tests }
ToPastelThemeTest >> testBorderIsVisibleOnTheWindow [
	"3 is the minimal contrast that WCAG 2 (AA) asks for the outline of a widget."

	ToPastelTheme subclasses do: [ :theme |
		| border luminances |
		border := self valueOf: #'border-paint' in: theme.
		self deny: border isTranslucent.
		luminances := {
			              (self luminanceOf: border).
			              (self luminanceOf: (self valueOf: #'background-color' in: theme)) }.
		self assert: luminances max + 0.05 / (luminances min + 0.05) >= 3 description: [ theme name ] ]
]

{ #category : #tests }
ToPastelThemeTest >> testButtonsWithoutShapeHaveNoFill [

	| reference |
	reference := ToBluishTheme colorNamed: #softAccent.
	#( iconic borderless text link ) do: [ :stamp |
		| button |
		button := self
			          show: (ToButton new
				           labelText: 'Button';
				           addStamp: stamp;
				           yourself)
			          in: ToBluishTheme.
		self deny: ((button background isKindOf: BlPaintBackground) and: [ button background paint color = reference ]) ]
]

{ #category : #tests }
ToPastelThemeTest >> testCheckedItemAndTitleBarAreReadable [

	self assertReadable: #'text-color-primary-checked' on: #'color-primary-checked'.
	self assertReadable: #'color-text' on: #'color-bg-window-title'.
	self assertReadable: #'color-text' on: #'color-bg-tooltip'.
	self assertReadable: #'color-text-circular-menu-hover' on: #'color-bg-circular-menu-hover'
]

{ #category : #tests }
ToPastelThemeTest >> testCircularMenuIsNotWhite [

	ToPastelTheme subclasses do: [ :theme |
		| fill primary |
		fill := self valueOf: #'color-bg-circular-menu' in: theme.
		primary := theme colorNamed: #primary.
		self deny: fill isTranslucent.
		self assert: (fill hue - primary hue) abs < 5.
		self assert: (self contrastOf: fill with: Color white) >= 1.1 description: [ theme name ].
		self assert: (self contrastOf: Color black with: fill) >= 4.5 ]
]

{ #category : #tests }
ToPastelThemeTest >> testClosingAnAccordionRestoresItsHeader [
	"The header keeps its border when it is closed, because its fill covers the one of the accordion.
	The second settle waits for the skin states, which may be applied after the first one."

	| accordion radii |
	accordion := self show: ToWidgetSpecimenCatalog new accordionCollapsed in: ToBluishTheme.
	self assert: accordion header border width > 0.
	space deferAndSettle: [ accordion expand ].
	space settle.
	self assert: accordion header geometry cornerRadii bottomLeft equals: 0.
	self assert: accordion header border width > 0.
	space deferAndSettle: [ accordion collapse ].
	space settle.
	radii := accordion header geometry cornerRadii.
	self assert: radii bottomLeft > 0.
	self assert: radii bottomLeft equals: radii topLeft.
	self assert: accordion header border width > 0
]

{ #category : #tests }
ToPastelThemeTest >> testFocusedListAndTreeTakeTheSelectionBorder [

	{
		ToListElement.
		ToTreeElement } do: [ :widget |
			| element |
			element := widget new.
			space deferAndSettle: [
				space toTheme: ToBluishTheme new.
				space root addChild: element ].
			self assert: element border paint color equals: ToBluishTheme borderColor.
			space deferAndSettle: [ element requestFocus ].
			self assert: element border paint color equals: ToBluishTheme selectionBorderColor ]
]

{ #category : #tests }
ToPastelThemeTest >> testHeadersAndButtonsAreReadable [

	#( #'color-text' #'color-primary' ) do: [ :text |
		self assertReadable: text on: #'color-bg-header'.
		self assertReadable: text on: #'color-bg-button' ]
]

{ #category : #tests }
ToPastelThemeTest >> testHeadersAndButtonsTakeTheSoftAccent [

	ToPastelTheme subclasses do: [ :theme |
		| accordion table button softAccent |
		softAccent := theme colorNamed: #softAccent.
		accordion := ToAccordionElement new.
		accordion headerBuilder: [ :header | header addChild: (ToLabel text: 'Header') ].
		self show: accordion in: theme.
		table := self show: ToTableElement new in: theme.
		button := self
			          show: (ToButton new
				           labelText: 'Button';
				           yourself)
			          in: theme.
		self assert: accordion header background paint color equals: softAccent.
		self assert: table header background paint color equals: softAccent.
		self assert: button background paint color equals: softAccent ]
]

{ #category : #tests }
ToPastelThemeTest >> testHoveredItemIsVisibleAndReadable [
	"The hover is drawn over the list, or over the selected item."

	ToPastelTheme subclasses do: [ :theme |
		| surface hovered |
		surface := self valueOf: #'color-bg-container' in: theme.
		hovered := self colorOf: #'color-secondary-selection' over: surface in: theme.
		self assert: (self contrastOf: hovered with: surface) >= 1.35 description: [ theme name ].
		self assert: (self contrastOf: Color black with: hovered) >= 4.5.
		hovered := self colorOf: #'color-secondary-selection' over: (theme colorNamed: #accent) in: theme.
		self assert: (self contrastOf: Color black with: hovered) >= 4.5 ]
]

{ #category : #tests }
ToPastelThemeTest >> testListBordersAreADarkerSelectionColor [

	ToPastelTheme subclasses do: [ :theme |
		| accent |
		accent := theme colorNamed: #accent.
		#( #'border-color-primary-selection' #'focus-border-paint' ) do: [ :token |
			| border |
			border := self valueOf: token in: theme.
			self assert: (border hue - accent hue) abs < 5.
			self assert: (self luminanceOf: border) < (self luminanceOf: accent).
			self assert: (self contrastOf: border with: accent) >= 1.8 description: [ theme name ] ] ]
]

{ #category : #tests }
ToPastelThemeTest >> testListShowsTheSelectionColor [

	| list colors |
	list := ToListElement new.
	list nodeBuilder: [ :node :item :holder | node addChild: (ToLabel text: item) ].
	list dataAccessor addAll: #( 'One' 'Two' ).
	list extent: 200 @ 100.
	space deferAndSettle: [
		space toTheme: ToNaranTheme new.
		space root addChild: list.
		list requestFocus.
		list selecter selectIndex: 1 ].
	colors := Set new.
	list allChildrenBreadthFirstDo: [ :each |
		(each background isKindOf: BlPaintBackground) ifTrue: [ colors add: each background paint color ] ].
	self assert: (colors includes: (ToNaranTheme colorNamed: #accent))
]

{ #category : #tests }
ToPastelThemeTest >> testOpenAccordionHasABorderedHeaderWithSquareBottomCorners [

	| accordion radii |
	accordion := self show: ToWidgetSpecimenCatalog new accordionExpanded in: ToBluishTheme.
	radii := accordion header geometry cornerRadii.
	self assert: radii topLeft > 0.
	self assert: radii bottomLeft equals: 0.
	self assert: radii bottomRight equals: 0.
	self assert: accordion header border width > 0
]

{ #category : #tests }
ToPastelThemeTest >> testOpenBorderlessAccordionHasNoHeaderBorder [

	| accordion |
	accordion := self show: ToWidgetSpecimenCatalog new accordionBorderless expand in: ToBluishTheme.
	self assert: accordion header geometry cornerRadii bottomLeft equals: 0.
	self assert: accordion header border width equals: 0
]

{ #category : #tests }
ToPastelThemeTest >> testScrollbarTrackIsTinted [

	ToPastelTheme subclasses do: [ :theme |
		| track primary |
		track := self valueOf: #'color-scrollbar-track' in: theme.
		primary := theme colorNamed: #primary.
		self assert: (track hue - primary hue) abs < 5.
		self assert: (self luminanceOf: track) < (self luminanceOf: primary) ]
]

{ #category : #tests }
ToPastelThemeTest >> testSelectedItemIsReadable [

	self assertReadable: #'selected-focused-foreground' on: #'color-list-primary-selection-focused'.
	self assertReadable: #'selected-unfocused-foreground' on: #'color-list-primary-selection-unfocused'.
	self assertReadable: #'selected-unfocused-foreground' on: #'color-primary-selection-unfocused'
]

{ #category : #tests }
ToPastelThemeTest >> testSelectedItemTakesTheSelectionColor [

	ToPastelTheme subclasses do: [ :theme |
		self assert: (self valueOf: #'color-list-primary-selection-focused' in: theme) equals: (theme colorNamed: #accent) ]
]

{ #category : #tests }
ToPastelThemeTest >> testSelectedSegmentTakesTheSelectionColor [

	ToPastelTheme subclasses do: [ :theme |
		| segmented buttons |
		segmented := self show: ToWidgetSpecimenCatalog new segmentedLabels in: theme.
		buttons := OrderedCollection new.
		segmented allChildrenBreadthFirstDo: [ :each | (each isKindOf: ToToggleButton) ifTrue: [ buttons add: each ] ].
		self assert: buttons first background paint color equals: (theme colorNamed: #accent).
		self assert: buttons second background paint color equals: theme secondaryColor ]
]

{ #category : #tests }
ToPastelThemeTest >> testSwitchTakesTheSelectionColor [

	ToPastelTheme subclasses do: [ :theme |
		| checked unchecked handle |
		checked := self valueOf: #'switch-checked-background' in: theme.
		unchecked := self valueOf: #'switch-unchecked-background' in: theme.
		handle := self valueOf: #'switch-handle-enabled-background' in: theme.
		self assert: checked equals: (theme colorNamed: #accent).
		self assert: (self contrastOf: handle with: checked) >= 3 description: [ theme name ].
		self assert: (self contrastOf: handle with: unchecked) >= 3 description: [ theme name ] ]
]

{ #category : #tests }
ToPastelThemeTest >> testTextFieldHasTheTintOfTheWidgets [

	ToPastelTheme subclasses do: [ :theme |
		{
			ToTextField new.
			ToAlbum new } do: [ :each |
				self show: each in: theme.
				self assert: each background paint color equals: theme secondaryColor.
				self deny: each background paint color equals: (theme colorNamed: #primary) ] ]
]

{ #category : #tests }
ToPastelThemeTest >> testTextIsReadableOnTheWindowAndInTheLists [

	#( #'background-color' #'color-bg-container' ) do: [ :background |
		#( #'color-text' #'color-text-secondary' #'color-primary' #'color-error' #'color-success' #'color-warning' #'color-link'
		   #'color-heading-H1' #'color-heading-H2' #'color-heading-H3' #'color-heading-H4' #'color-heading-H5' ) do: [ :text |
			self assertReadable: text on: background ] ]
]

{ #category : #tests }
ToPastelThemeTest >> testThemesCanBeDefaultThemes [

	self deny: (Toplo supportedThemeClasses includes: ToPastelTheme).
	self assertCollection: Toplo supportedThemeClasses includesAll: ToPastelTheme subclasses
]

{ #category : #tests }
ToPastelThemeTest >> testThemesHaveTheSameColorNames [

	ToPastelTheme subclasses do: [ :theme |
		self
			assert: ((1 to: theme palette size by: 2) collect: [ :i | theme palette at: i ])
			equals: #( primary accent softAccent hover tooltip ink ) ]
]

{ #category : #tests }
ToPastelThemeTest >> testWidgetsHaveATintOfTheWindowColor [
	"The tint can be seen on the window color, and does not look white."

	ToPastelTheme subclasses do: [ :theme |
		| primary |
		primary := self valueOf: #'background-color' in: theme.
		self assert: primary equals: (theme colorNamed: #primary).
		#( #'color-bg-container' #'color-bg-window' #'color-bg-text-field' ) do: [ :token |
			| fill |
			fill := self valueOf: token in: theme.
			self deny: fill isTranslucent.
			self assert: (self contrastOf: fill with: Color white) >= 1.1.
			self assert: (self contrastOf: fill with: primary) >= 1.05.
			self assert: (fill hue - primary hue) abs < 5 ] ]
]

{ #category : #helpers }
ToPastelThemeTest >> valueOf: aTokenName in: aThemeClass [

	^ (aThemeClass new tokenProperties reverse detect: [ :each | each name = aTokenName ]) value
]
