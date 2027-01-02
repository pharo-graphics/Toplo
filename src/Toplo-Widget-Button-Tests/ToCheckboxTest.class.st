Class {
	#name : #ToCheckboxTest,
	#superclass : #ToParameterizedHostTest,
	#category : #'Toplo-Widget-Button-Tests-Checkable'
}

{ #category : #helpers }
ToCheckboxTest >> assertHasNoBackgroundInAnyState: aCheckbox [
	"Each block brings the check box to another state of its skin."

	{
		[ space root addChild: aCheckbox ].
		[ aCheckbox eventSimulator mouseMoveInside ].
		[ aCheckbox eventSimulator mouseDown ].
		[ aCheckbox eventSimulator mouseUp ].
		[ aCheckbox eventSimulator mouseMoveOutside ].
		[ aCheckbox checked: false ].
		[ aCheckbox disable ].
		[ aCheckbox enable ] } do: [ :changeState |
			changeState value.
			space settle.
			self assert: aCheckbox background isTransparent ]
]

{ #category : #tests }
ToCheckboxTest >> testCheckUncheckStates [

	| cb |
	cb := ToCheckbox new.
	space deferAndSettle: [ space root addChild: cb ].
	self deny: cb checked.

	space deferAndSettle: [ cb checked: true ].
	self assert: cb checked
]

{ #category : #tests }
ToCheckboxTest >> testCheckedWhenDisabled [

	{
		ToCheckbox.
		ToRadioButton.
		ToToggleButton } do: [ :checkableClass |
			| checkable |
			checkable := checkableClass new.
			checkable disable.

			checkable checked: true.
			self assert: checkable isChecked.

			checkable checked: false.
			self deny: checkable isChecked ]
]

{ #category : #tests }
ToCheckboxTest >> testClickWhenDisabled [

	{
		ToCheckbox.
		ToRadioButton.
		ToToggleButton } do: [ :checkableClass |
			| checkable |
			checkable := checkableClass new.
			checkable disable.
			space deferAndSettle: [ space root addChild: checkable ].

			checkable eventSimulator click.
			self deny: checkable isChecked.

			checkable checked: true.
			checkable eventSimulator click.
			self assert: checkable isChecked ]
]

{ #category : #tests }
ToCheckboxTest >> testClickWhenTheSkinChangesBetweenMouseDownAndMouseUp [

	{
		ToCheckbox.
		ToRadioButton } do: [ :checkableClass |
			| checkable |
			checkable := checkableClass new.
			space deferAndSettle: [ space root addChild: checkable ].

			checkable icon eventSimulator mouseDown.
			space deferAndSettle: [ checkable labelText: 'Pressed' ].
			checkable icon eventSimulator mouseUp.
			self assert: checkable isChecked ]
]

{ #category : #tests }
ToCheckboxTest >> testDisabledToggleButtonDimsFormIcon [

	#( true false ) do: [ :checked |
		| toggleButton |
		toggleButton := ToToggleButton new.
		toggleButton
			iconImage: (self iconNamed: #delete);
			checked: checked.
		space deferAndSettle: [ space root addChild: toggleButton ].
		self assert: toggleButton icon innerImage opacity equals: 1.0.

		space deferAndSettle: [ toggleButton disable ].
		self assert: toggleButton icon innerImage opacity equals: 0.5.

		space deferAndSettle: [ toggleButton checked: checked not ].
		self assert: toggleButton icon innerImage opacity equals: 0.5.

		space deferAndSettle: [ toggleButton enable ].
		self assert: toggleButton icon innerImage opacity equals: 1.0 ]
]

{ #category : #tests }
ToCheckboxTest >> testHasNoBackground [

	self assertHasNoBackgroundInAnyState: ToCheckbox new
]

{ #category : #tests }
ToCheckboxTest >> testIcon [

	| cb |
	cb := ToCheckbox new.
	self assert: cb icon isNil.

	space deferAndSettle: [ space root addChild: cb ].
	self assert: cb icon isNotNil "Skin sets the icon"
]

{ #category : #tests }
ToCheckboxTest >> testIndeterminateIsDrawnFromTheStart [

	| checkbox |
	checkbox := ToCheckbox new.
	checkbox allowIndeterminate: true.
	space deferAndSettle: [ space root addChild: checkbox ].
	space deferAndSettle: [ checkbox checked: #indeterminate ].

	self assert: checkbox icon sourceImage equals: (checkbox valueOfTokenNamed: #'checkbox-indeterminate-image')
]

{ #category : #tests }
ToCheckboxTest >> testIndeterminateState [

	| cb |
	cb := ToCheckbox new.
	space deferAndSettle: [ space root addChild: cb ].
	self should: [ cb checked: nil ] raise: Error.
	self assert: cb isIndeterminate not.
	self assert: cb isUnchecked 
]

{ #category : #tests }
ToCheckboxTest >> testLabel [

	| cb |
	cb := ToCheckbox new.
	self assert: cb label isNil.

	space deferAndSettle: [
		space root addChild: cb.
		cb label: (ToLabel text: 'Checkbox') ].

	self assert: cb label text asString equals: 'Checkbox'
]

{ #category : #tests }
ToCheckboxTest >> testRadioButtonHasNoBackground [

	self assertHasNoBackgroundInAnyState: ToRadioButton new
]

{ #category : #tests }
ToCheckboxTest >> testStartChecked [

	| cb |
	cb := ToCheckbox new.
	self deny: cb checked.

	space deferAndSettle: [
		space root addChild: cb.
		cb checked: true ].
	self assert: cb checked.

	space deferAndSettle: [ cb disable ].
	self assert: cb checked
]

{ #category : #tests }
ToCheckboxTest >> testSwitchButtonShowsItsStateWhenDisabled [

	| switchButton switchIcon |
	switchButton := ToSwitchButton new.
	switchButton disable.
	space deferAndSettle: [ space root addChild: switchButton ].
	switchIcon := switchButton icon.

	space deferAndSettle: [ switchButton checked: true ].
	self assert: switchIcon track position equals: switchIcon trackOnExpectedPosition.

	space deferAndSettle: [ switchButton checked: false ].
	self assert: switchIcon track position equals: switchIcon trackOffExpectedPosition
]

{ #category : #tests }
ToCheckboxTest >> testSwitchToNextCheckStateOnClick [

	| cb |
	cb := ToCheckbox new.
	space deferAndSettle: [ space root addChild: cb ].
	self deny: cb checked.

	cb eventSimulator click.
	self assert: cb checked.

	space deferAndSettle: [
		cb switchToNextCheckStateOnClick: false ].
	cb eventSimulator click.
	self assert: cb checked
]

{ #category : #tests }
ToCheckboxTest >> testSwitchToNextCheckStateOnDoubleClick [

	| cb |
	cb := ToCheckbox new.
	space deferAndSettle: [ space root addChild: cb ].
	self deny: cb checked.

	cb eventSimulator click.
	self assert: cb checked.

	cb eventSimulator click.
	self deny: cb checked
]

{ #category : #tests }
ToCheckboxTest >> testToggleButtonShowsItsStateWhenDisabled [

	| toggleButton uncheckedBackground |
	toggleButton := ToToggleButton new.
	toggleButton disable.
	space deferAndSettle: [ space root addChild: toggleButton ].
	uncheckedBackground := toggleButton background.

	space deferAndSettle: [ toggleButton checked: true ].
	self deny: toggleButton background equals: uncheckedBackground.

	space deferAndSettle: [ toggleButton checked: false ].
	self assert: toggleButton background equals: uncheckedBackground
]
