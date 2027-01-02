"
A ToAlbumTest is a test class for testing the behavior of ToAlbum
"
Class {
	#name : #ToAlbumSkinTest,
	#superclass : #ToParameterizedHostTest,
	#category : #'Toplo-Widget-Album-Tests-TextPane'
}

{ #category : #tests }
ToAlbumSkinTest >> testBorderIsTheOneOfTheSelectElements [

	| field selectElement |
	field := ToTextField new.
	selectElement := ToSingleSelectElement new.
	space deferAndSettle: [
		space root addChildren: {
			field.
			selectElement } ].
	self assert: field border equals: selectElement border.

	space deferAndSettle: [ field requestFocus ].
	self assert: field border paint color equals: (field valueOfTokenNamed: #'focus-border-paint').

	space deferAndSettle: [ selectElement requestFocus ].
	self assert: field border paint color equals: (field valueOfTokenNamed: #'color-border')
]

{ #category : #tests }
ToAlbumSkinTest >> testFocusedSkinEvent [

	| a focusCount |
	a := ToAlbum new.
	a extent: 100 @ 100.
	self deny: a hasFocus.
	focusCount := 0.
	a
		addEventHandlerOn: ToFocusedSkinEvent
		do: [ :event | focusCount := focusCount + 1 ].

	space deferAndSettle: [ space root addChild: a ].
	self assert: focusCount equals: 0.

	space deferAndSettle: [ a requestFocus ].
	self assert: focusCount equals: 1
]

{ #category : #tests }
ToAlbumSkinTest >> testKeepTheColorsOfTheText [
	"The skin only colors the characters that do not have a color of their own"

	| album text |
	text := 'red text' asRopedText.
	text attribute: (BlTextForegroundAttribute paint: Color red) from: 1 to: 3.
	album := ToAlbum new
		         extent: 100 @ 100;
		         text: text;
		         yourself.
	space deferAndSettle: [ space root addChild: album ].
	self assertCollection: (album text attributesAt: 1) includesAll: { (BlTextForegroundAttribute paint: Color red) }.
	self assertCollection: (album text attributesAt: 5) includesAll: { (BlTextForegroundDefaultAttribute paint: (album valueOfTokenNamed: #'color-text')) }
]

{ #category : #tests }
ToAlbumSkinTest >> testOnlyTextWithoutStylerHasTheMarginOfTheSelectElements [

	| field codeEditor |
	field := ToTextField new.
	codeEditor := ToAlbum new
		              styler: BlPharoCodeStyler new;
		              extent: 100 @ 100;
		              yourself.
	space deferAndSettle: [
		space root addChildren: {
			field.
			codeEditor } ].
	self assert: field padding left equals: (field valueOfTokenNamed: #'padding-XS').
	self assert: codeEditor padding left equals: (codeEditor valueOfTokenNamed: #'padding-content-HS')
]

{ #category : #tests }
ToAlbumSkinTest >> testThemeChangeKeepsTheUndoHistory [

	| album |
	album := ToAlbum new
		         extent: 100 @ 100;
		         text: 'Hello' asRopedText;
		         yourself.
	space deferAndSettle: [ space root addChild: album ].
	space deferAndSettle: [
		album inserter
			atEnd;
			string: ' World';
			insert ].
	self assert: album text asString equals: 'Hello World'.

	space deferAndSettle: [ space toTheme: ToRawDarkTheme new ].
	space deferAndSettle: [ album editor undo ].

	self assert: album text asString equals: 'Hello'.
	self assertCollection: (album text attributesAt: 1) includesAll: { (BlTextForegroundDefaultAttribute paint: (album valueOfTokenNamed: #'color-text')) }
]

{ #category : #tests }
ToAlbumSkinTest >> testUnfocusedSkinEvent [

	| a1 a2 unfocusCount |
	a1 := ToListElement new extent: 100 @ 100.
	a2 := ToAlbum new extent: 100 @ 100.
	space deferAndSettle: [ 
		space root addChild: a1.
		space root addChild: a2 ].
	self deny: a1 isFocused.
	self deny: a2 isFocused.
	unfocusCount := 0.
	a2
		addEventHandlerOn: ToUnfocusedSkinEvent
		do: [ :event | unfocusCount := unfocusCount + 1 ].
	space deferAndSettle: [ a2 requestFocus ].
	"Must be in a separate block to allow skin state updates of the first focus change to be processed"
	space deferAndSettle: [ a1 requestFocus ].
	self assert: a1 isFocused.
	self deny: a2 isFocused.
	self assert: unfocusCount equals: 1
]
