Class {
	#name : #ToBeeThemeTest,
	#superclass : #ToTestCaseWithSpace,
	#category : #'Toplo-Theme-Bee-Tests'
}

{ #category : #running }
ToBeeThemeTest >> setUp [ 

	super setUp.
	space toTheme: ToBeeTheme new
]

{ #category : #tests }
ToBeeThemeTest >> testButtonDimsItsFormsWhenDisabled [

	{
		ToButton new.
		ToToggleButton new } do: [ :button |
			button
				iconImage: (self iconNamed: #delete);
				endElement: (ToImage inner: (self iconNamed: #delete)).
			space deferAndSettle: [ space root addChild: button ].
			self assert: button icon innerImage opacity equals: 1.0.
			self assert: button endElement innerImage opacity equals: 1.0.

			space deferAndSettle: [ button disable ].
			self assert: button icon innerImage opacity equals: 0.5.
			self assert: button endElement innerImage opacity equals: 0.5.

			space deferAndSettle: [ button iconImage: (self iconNamed: #add) ].
			self assert: button icon innerImage opacity equals: 0.5.

			space deferAndSettle: [ button enable ].
			self assert: button icon innerImage opacity equals: 1.0.
			self assert: button endElement innerImage opacity equals: 1.0 ]
]

{ #category : #tests }
ToBeeThemeTest >> testButtonLabelKeepsTheColorsOfItsText [

	| button text |
	text := 'red text' asRopedText.
	text attribute: (BlTextForegroundAttribute paint: Color red) from: 1 to: 3.
	button := ToButton labelText: text.
	space deferAndSettle: [ space root addChild: button ].
	self assertCollection: (button label text attributesAt: 1) includesAll: { (BlTextForegroundAttribute paint: Color red) }.
	self assertCollection: (button label text attributesAt: 5) includesAll: { (BlTextForegroundDefaultAttribute paint: (button valueOfTokenNamed: #'color-text')) }
]

{ #category : #tests }
ToBeeThemeTest >> testCanReadTheFormDimmedProperty [

	| property image |
	property := space toTheme styleSheet writablePropertyNamed: #formDimmed.
	image := ToImage new.
	self deny: (property read: image).

	property write: true to: image.
	self assert: (property read: image)
]

{ #category : #tests }
ToBeeThemeTest >> testDefaultButtonSkin [

	| button |
	button := ToButton new.
	space deferAndSettle: [ space root addChild: button ].

	self assert: button border width equals: (button valueOfTokenNamed: #'line-width').
	self assert: button border paint isColorPaint.
	self assert: button border paint color equals: (button valueOfTokenNamed: #'color-border').
]

{ #category : #tests }
ToBeeThemeTest >> testLabelEnabledAgainGetsItsColorBack [

	| label danger |
	label := ToLabel text: 'Hello'.
	danger := ToLabel text: 'Hello'.
	danger addStamp: #danger.
	space deferAndSettle: [
		space root addChildren: {
			label.
			danger } ].
	space deferAndSettle: [ space root childrenDo: [ :widget | widget disable ] ].
	space deferAndSettle: [ space root childrenDo: [ :widget | widget enable ] ].

	self assertCollection: (label text attributesAt: 1) includesAll: { (BlTextForegroundDefaultAttribute paint: (label valueOfTokenNamed: #'color-text')) }.
	self assertCollection: (danger text attributesAt: 1) includesAll: { (BlTextForegroundDefaultAttribute paint: (danger valueOfTokenNamed: #'color-error')) }
]

{ #category : #tests }
ToBeeThemeTest >> testPrimaryButtonGivesItsColorToItsLabel [

	| button |
	button := ToButton labelText: 'Hello'.
	button addStamp: #primary.
	space deferAndSettle: [ space root addChild: button ].

	self assertCollection: (button label text attributesAt: 1) includesAll: { (BlTextForegroundDefaultAttribute paint: (button valueOfTokenNamed: #'color-text-light-solid')) }
]

{ #category : #tests }
ToBeeThemeTest >> testSpaceRoot [

	| theme e |
	theme := ToStyleSheetTheme new.
	e := ToElement new
		     extent: 100 @ 100;
		     position: 10 @ 10;
		     addStamp: #machin;
		     background: Color white.
	space deferAndSettle: [
		space toTheme: theme.
		space root addChild: e ].
	self
		assert: space root background paint color
		equals: (space root valueOfTokenNamed: 'background-color').
	theme := ToBeeDarkTheme new.
	space deferAndSettle: [ space toTheme: theme ].
	self
		assert: space root background paint color
		equals: (space root valueOfTokenNamed: 'background-color')
]

{ #category : #tests }
ToBeeThemeTest >> testTextGetsItsLookFromTheTokens [

	| album attributes |
	album := ToAlbum new.
	album text: 'Hello' asRopedText.
	space deferAndSettle: [ space root addChild: album ].
	space deferAndSettle: [ album text: 'World' asRopedText ].

	attributes := album text attributesAt: 1.
	self assertCollection: attributes includesAll: {
		(BlTextForegroundDefaultAttribute paint: (album valueOfTokenNamed: #'color-text')).
		(BlFontSizeDefaultAttribute size: (album valueOfTokenNamed: #'font-size')).
		(BlFontFamilyDefaultAttribute named: (album valueOfTokenNamed: #'font-name')) }
]

{ #category : #tests }
ToBeeThemeTest >> testTokenGivesTheFontFamilyOfALabel [

	| label |
	label := ToLabel text: 'Code'.
	label addTokenNamed: #'font-name' withValue: AeFontManager defaultCodeFontFamilyName.
	space deferAndSettle: [ space root addChild: label ].

	self assertCollection: (label text attributesAt: 1) includesAll: { (BlFontFamilyDefaultAttribute named: AeFontManager defaultCodeFontFamilyName) }
]

{ #category : #tests }
ToBeeThemeTest >> testTokensGiveTheColorAndTheWeightOfALabel [

	| label |
	label := ToLabel text: 'Hello'.
	label
		addTokenNamed: #'color-text' withValue: Color red;
		addTokenNamed: #'font-weight-attribute' withValue: BlFontWeightAttribute bold.
	space deferAndSettle: [ space root addChild: label ].

	self assertCollection: (label text attributesAt: 1) includesAll: {
		(BlTextForegroundDefaultAttribute paint: Color red).
		BlFontWeightAttribute bold }
]

{ #category : #tests }
ToBeeThemeTest >> testWriteablePropertyList [

	| index count  |

	index := IdentityDictionary new.
	space toTheme styleSheet defaultWritablePropertyList do: [ :p |
		index at: p name ifAbsentPut: [ 0 ].
		count := (index at: p name) + 1.
		index at: p name put: count ].
	index keysAndValuesDo: [ :k :v | self assert: v identicalTo: 1 ].
	space toTheme styleSheet defaultWritablePropertyList do: [ :p | self assert: (space toTheme styleSheet writablePropertyNamed: p name) isNotNil ]
]
