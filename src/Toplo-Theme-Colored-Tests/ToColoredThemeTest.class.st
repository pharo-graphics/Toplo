"
I test what the themes of `ToColoredTheme` have in common: the widgets in which each color is used.
The contrasts and the skins are tested by the test classes of the theme families. I need these families to be loaded, because `ToColoredTheme` is abstract.
"
Class {
	#name : #ToColoredThemeTest,
	#superclass : #TestCase,
	#category : #'Toplo-Theme-Colored-Tests'
}

{ #category : #tests }
ToColoredThemeTest >> testOnlyTheConcreteThemesCanBeDefaultThemes [

	ToColoredTheme withAllSubclasses do: [ :theme |
		self assert: (Toplo supportedThemeClasses includes: theme) equals: theme isAbstract not ]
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
