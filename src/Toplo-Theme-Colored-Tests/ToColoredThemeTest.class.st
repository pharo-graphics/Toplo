"
I test what the themes of `ToColoredTheme` have in common: the widgets in which each color is used.
The contrasts and the skins are tested by the test classes of the theme families. I need these families to be loaded, because `ToColoredTheme` is abstract.
"
Class {
	#name : #ToColoredThemeTest,
	#superclass : #TestCase,
	#category : #'Toplo-Theme-Colored-Tests'
}

{ #category : #helpers }
ToColoredThemeTest >> assertReadable: aButton in: aThemeClass [

	self
		assert: (self contrastOf: (self foregroundOf: aButton) and: aButton background paint color) >= 4.5
		description: [ 'A button is not readable in {1}' format: { aThemeClass label } ]
]

{ #category : #helpers }
ToColoredThemeTest >> contrastOf: aColor and: anotherColor [
	"The contrast defined by WCAG 2."

	| luminances |
	luminances := { aColor. anotherColor } collect: [ :color |
		| channels |
		channels := { color red. color green. color blue } collect: [ :each |
			each <= 0.03928 ifTrue: [ each / 12.92 ] ifFalse: [ (each + 0.055 / 1.055) raisedTo: 2.4 ] ].
		(channels first * 0.2126) + (channels second * 0.7152) + (channels third * 0.0722) ].
	^ luminances max + 0.05 / (luminances min + 0.05)
]

{ #category : #helpers }
ToColoredThemeTest >> foregroundOf: aButton [

	^ ((aButton label text attributesAt: 1) detect: [ :each | each isKindOf: BlTextForegroundAttribute ]) paint
]

{ #category : #helpers }
ToColoredThemeTest >> lookOf: aButton [

	^ {
		  aButton background paint color.
		  (self foregroundOf: aButton).
		  aButton border paint color.
		  aButton border style dashArray asArray }
]

{ #category : #helpers }
ToColoredThemeTest >> showButtonsStamped: stampCollections in: aThemeClass do: aBlock [
	"Evaluate aBlock with the space and one button for each collection of stamps."

	| previousTheme space buttons |
	previousTheme := Toplo lastInstalledTheme.
	space := BlSpace new.
	space host: BlHeadlessHost default.
	[
	buttons := stampCollections collect: [ :stamps |
		| button |
		button := ToButton new labelText: 'Button'; yourself.
		stamps do: [ :each | button addStamp: each ].
		button ].
	space toTheme: aThemeClass new.
	space root layout: (BlLinearLayout vertical cellSpacing: 10).
	space root addChildren: buttons.
	space show.
	space settle.
	space settle.
	aBlock value: space value: buttons ] ensure: [
		space close.
		Toplo lastInstalledTheme: previousTheme ]
]

{ #category : #tests }
ToColoredThemeTest >> testButtonsAreReadable [

	self themes do: [ :theme |
		self showButtonsStamped: #( #(  ) #( primary ) #( danger ) #( dashed ) #( primary danger ) ) in: theme do: [ :space :buttons |
			buttons do: [ :each | self assertReadable: each in: theme ] ] ]
]

{ #category : #tests }
ToColoredThemeTest >> testKindsOfButtonsLookDifferent [

	self themes do: [ :theme |
		self showButtonsStamped: #( #(  ) #( primary ) #( danger ) #( dashed ) #( primary danger ) ) in: theme do: [ :space :buttons |
			self assert: (buttons collect: [ :each | self lookOf: each ] as: Set) size equals: buttons size ] ]
]

{ #category : #tests }
ToColoredThemeTest >> testOnlyTheConcreteThemesCanBeDefaultThemes [

	ToColoredTheme withAllSubclasses do: [ :theme |
		self assert: (Toplo supportedThemeClasses includes: theme) equals: theme isAbstract not ]
]

{ #category : #tests }
ToColoredThemeTest >> testStampedButtonLosesItsColorsInTheNextTheme [

	self showButtonsStamped: #( #( primary ) #(  ) ) in: self themes first do: [ :space :buttons |
		space deferAndSettle: [ space toTheme: ToRawTheme new ].
		space settle.
		self assert: (self lookOf: buttons first) equals: (self lookOf: buttons second) ]
]

{ #category : #tests }
ToColoredThemeTest >> testStampedButtonsAreReadableUnderTheMouse [

	self themes do: [ :theme |
		self showButtonsStamped: #( #( primary ) #( danger ) #( dashed ) #( primary danger ) ) in: theme do: [ :space :buttons |
			buttons do: [ :each |
				each eventSimulator mouseMoveInside.
				space settle.
				self assertReadable: each in: theme ] ] ]
]

{ #category : #tests }
ToColoredThemeTest >> testStampedButtonsGetTheirColorsBackWhenTheMouseLeaves [

	self showButtonsStamped: #( #( primary ) #( danger ) #( dashed ) ) in: self themes first do: [ :space :buttons |
		buttons do: [ :each |
			| before |
			before := self lookOf: each.
			each eventSimulator mouseMoveInside.
			space settle.
			self deny: (self lookOf: each) equals: before.
			each eventSimulator mouseMoveOutside.
			space settle.
			self assert: (self lookOf: each) equals: before ] ]
]

{ #category : #tests }
ToColoredThemeTest >> testThemesDoNotRedefineTheTokens [

	| tokenMethods |
	tokenMethods := ToColoredTheme class selectorsInProtocol: #'private - tokens'.
	self deny: tokenMethods isEmpty.
	ToColoredTheme allSubclasses do: [ :theme |
		self assertEmpty: (theme class selectors select: [ :each | tokenMethods includes: each ]) ]
]

{ #category : #tests }
ToColoredThemeTest >> testThemesHaveDifferentLabels [

	| labels |
	labels := self themes collect: [ :each | each label ].
	self assert: labels asSet size equals: self themes size
]

{ #category : #tests }
ToColoredThemeTest >> testThemesHaveTheSameSixColors [

	self themes do: [ :theme |
		| palette |
		palette := theme palette.
		self
			assertCollection: ((1 to: palette size by: 2) collect: [ :i | palette at: i ])
			hasSameElements: #( #primary #accent #softAccent #hover #tooltip #ink ) ]
]

{ #category : #tests }
ToColoredThemeTest >> testThemesUseTheirColorsInTheSameWidgets [

	self deny: self themes isEmpty.
	self themes do: [ :theme |
		{
			(#'background-color' -> #primaryColor).
			(#'color-bg-container' -> #secondaryColor).
			(#'color-bg-header' -> #softAccentColor).
			(#'color-bg-button' -> #controlColor).
			(#'segmented-background' -> #controlColor).
			(#'color-bg-window-title' -> #controlColor).
			(#'color-list-primary-selection-focused' -> #accentColor).
			(#'color-list-primary-selection-unfocused' -> #softAccentColor).
			(#'focus-border-paint' -> #selectionBorderColor).
			(#'color-bg-button-checked' -> #accentColor).
			(#'switch-checked-background' -> #accentColor).
			(#'color-bg-circular-menu-hover' -> #accentColor).
			(#'color-heading-H1' -> #inkColor).
			(#'color-heading-H5' -> #inkColor) } do: [ :each |
			self assert: (self valueOf: each key in: theme) equals: (theme perform: each value) ] ]
]

{ #category : #helpers }
ToColoredThemeTest >> themes [

	^ ToColoredTheme allSubclasses reject: [ :each | each isAbstract ]
]

{ #category : #helpers }
ToColoredThemeTest >> valueOf: aTokenName in: aThemeClass [

	^ (aThemeClass new tokenProperties reverse detect: [ :each | each name = aTokenName ]) value
]
