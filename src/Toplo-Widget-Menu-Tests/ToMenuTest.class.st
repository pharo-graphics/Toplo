Class {
	#name : #ToMenuTest,
	#superclass : #ToParameterizedHostTest,
	#instVars : [
		'm'
	],
	#category : #'Toplo-Widget-Menu-Tests-Items'
}

{ #category : #running }
ToMenuTest >> setUp [

	super setUp. 
	m := ToMenu new labelText: 'Menu'.
	space deferAndSettle: [ space root addChild: m ]
]

{ #category : #tests }
ToMenuTest >> testAddItem [

	| n item |
	item := ToMenuItem new labelText: 'Menu'.
	space deferAndSettle: [ 
		m addItem: item.
		m popupEvent: nil ].
	self assert: m menuWindow itemList nodes size equals: 1.
	n := m manager currentWindow itemList nodes first.
	self assert: (n isKindOf: ToMenuItemNode).
	self assert: (n holder isKindOf: ToItemNodeHolder).
	self assert: (n holder dataItem isKindOf: ToMenuItem).
	self assert: item listElement identicalTo: m menuWindow itemList.
	self assert: item positionInList equals: 1
]

{ #category : #tests }
ToMenuTest >> testBuilderDisableItemAfterAdding [

	| n item |
	space deferAndSettle: [ 
		m builder: [ :theMenu :theRequest |
			item := ToMenuItem new labelText: 'Item #1'.
			theMenu addItem: item.
			item disable ].
		m popupEvent: nil ].
	self assert: m menuWindow itemList nodes size equals: 1.
	n := m menuWindow itemList nodes first.
	self assert:
		(m menuWindow itemList disabledSelectionModel containsIndex:
			 item positionInList).
	self assert: item isDisabled.
	self assert: n isDisabled
]

{ #category : #tests }
ToMenuTest >> testBuilderDisableItemBeforeAdding [

	| n item |
	space deferAndSettle: [ 
		m builder: [ :theMenu :theRequest |
			item := ToMenuItem new labelText: 'Item #1'.
			item disable.
			theMenu addItem: item ].
		m popupEvent: nil ].
	self assert: m menuWindow itemList nodes size equals: 1.
	n := m menuWindow itemList nodes first.
	self assert:
		(m menuWindow itemList disabledSelectionModel containsIndex:
			 item positionInList).
	self assert: item isDisabled.
	self assert: n isDisabled
]

{ #category : #tests }
ToMenuTest >> testCheckableItem [

	| item |
	item := ToRadioMenuItem new
			 label: (ToLabel text: 'Dark theme');
			 yourself.
	space deferAndSettle: [ 
		m addItem: item.
		m popupEvent: nil ].
	self assert: m menuWindow itemList nodes size equals: 1.

	space deferAndSettle: [ item checked: true ].
	self assert: item isChecked.

	space deferAndSettle: [ item checked: false ].
	self deny: item isChecked
]

{ #category : #tests }
ToMenuTest >> testDisableItemAfterAdding [

	| n item |
	item := ToMenuItem new labelText: 'Item #1'.
	space deferAndSettle: [ 
		m addItem: item.
		item disable.
		m popupEvent: nil ].
	self assert: m menuWindow itemList nodes size equals: 1.
	n := m menuWindow itemList nodes first.
	self assert:
		(m menuWindow itemList disabledSelectionModel containsIndex:
			 item positionInList).
	self assert: item isDisabled.
	self assert: n isDisabled
]

{ #category : #tests }
ToMenuTest >> testDisableItemBeforeAdding [

	| n item |
	item := ToMenuItem new labelText: 'Menu'.
	space deferAndSettle: [ 
		item disable.
		m addItem: item.
		m popupEvent: nil ].
	self assert: m menuWindow itemList nodes size equals: 1.
	n := m menuWindow itemList nodes first.
	self assert:
		(m menuWindow itemList disabledSelectionModel containsIndex:
			 item positionInList).
	self assert: item isDisabled.
	self assert: n isDisabled
]

{ #category : #tests }
ToMenuTest >> testDisabledItemDimsFormIcon [

	| item |
	item := ToMenuItem new
		        iconImage: (self iconNamed: #delete);
		        yourself.
	space deferAndSettle: [ space root addChild: item ].
	self assert: item icon innerImage opacity equals: 1.0.

	space deferAndSettle: [ item disable ].
	self assert: item icon innerImage opacity equals: 0.5.

	space deferAndSettle: [ item enable ].
	self assert: item icon innerImage opacity equals: 1.0
]

{ #category : #tests }
ToMenuTest >> testEnabledCheckedItemDoesNotDimFormIcon [

	| item |
	item := ToToggleMenuItem new.
	item
		iconImage: (self iconNamed: #delete);
		checked: true;
		disable.
	space deferAndSettle: [ space root addChild: item ].
	self assert: item icon innerImage opacity equals: 0.5.

	space deferAndSettle: [ item enable ].
	self assert: item isChecked.
	self assert: item icon innerImage opacity equals: 1.0
]

{ #category : #tests }
ToMenuTest >> testHorizontalMenuPaneMatchingItsParentKeepsItsOwnHeight [

	| menuPane row |
	menuPane := ToMenuPane horizontal
		            addItem: (ToMenuItem new labelText: 'Item');
		            vMatchParent;
		            yourself.
	row := BlElement new
		       layout: BlLinearLayout horizontal;
		       fitContent;
		       addChildren: {
			       menuPane.
			       (BlElement new extent: 100 @ 100) };
		       yourself.

	space deferAndSettle: [ space root addChild: row ].

	self assert: row height equals: 100.
	self assert: menuPane height equals: menuPane items first height + menuPane padding height
]

{ #category : #tests }
ToMenuTest >> testToggleMenuItemShowsItsStateWhenDisabled [

	| item uncheckedBackground |
	item := ToToggleMenuItem new.
	item disable.
	space deferAndSettle: [ space root addChild: item ].
	uncheckedBackground := item background.

	space deferAndSettle: [ item checked: true ].
	self deny: item background equals: uncheckedBackground.

	space deferAndSettle: [ item checked: false ].
	self assert: item background equals: uncheckedBackground
]
