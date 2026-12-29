Class {
	#name : #TToElementWithContextMenuTest,
	#superclass : #ToParameterizedHostTest,
	#category : #'Toplo-Tests-Core'
}

{ #category : #helpers }
TToElementWithContextMenuTest >> newElementWithContextMenuBuilder [

	| e |
	e := ToElement new.
	e contextMenuBuilder: [ :menu :request |
		menu addAllItems: { ToMenuItem new } ].
	^ e
]

{ #category : #tests }
TToElementWithContextMenuTest >> testContextMenu [

	| tt e ttwin |
	e := ToElement new.
	space deferAndSettle: [ space root addChild: e ].
	self deny: e hasContextMenu.

	space deferAndSettle: [ e contextMenuBuilder: [ :win :theElement |
		win addItem: (tt := ToMenuItem new) ] ].
	self deny: e hasContextMenu.
	self assert: e rawContextMenuManager isNotNil.

	ttwin := e newContextMenuOnEvent: nil.
	self assert: e currentContextMenu identicalTo: ttwin.

	space deferAndSettle: [ ttwin popupEvent: (BlMouseDownEvent new position: 0 @ 0) ].
	self assert: ttwin root firstChild nodes first item identicalTo: tt.
	self assert: ttwin anchorElement identicalTo: e.

	space deferAndSettle: [ ttwin close ]
]

{ #category : #tests }
TToElementWithContextMenuTest >> testContextMenuAddItem [
	"test that context menu item are added on popup (an not on window instanciation)"

	| e ttwin |
	e := ToElement new.
	space deferAndSettle: [ space root addChild: e ].
	self assert: e currentContextMenu isNil.
	self assert: e rawContextMenuManager isNil.
	e contextMenuBuilder: [ :win :theElement |
		win addItem: ToMenuItem new ].
	self assert: e rawContextMenuManager isNotNil.
	ttwin := e newContextMenuOnEvent: nil.
	self assert: ttwin isClosed.
	self assert: ttwin root hasChildren.

	space deferAndSettle: [ ttwin popupEvent: (BlMouseDownEvent new position: 0 @ 0) ].
	self assert: ttwin isOpened.
	self assert: ttwin root hasChildren.
	self assert: e ensuredContextMenuManager currentWindow isNotNil.
	self assert: e ensuredContextMenuManager anchorElement identicalTo: e.
	self assert: e currentContextMenu identicalTo: ttwin.
	self
		assert: e currentContextMenu
		identicalTo: e ensuredContextMenuManager currentWindow.

	space deferAndSettle: [ ttwin close ].
	self assert: ttwin isClosed.
	self assert: e currentContextMenu isNil.
	self assert: e ensuredContextMenuManager currentWindow isNil.
	self assert: e ensuredContextMenuManager anchorElement identicalTo: e
]

{ #category : #tests }
TToElementWithContextMenuTest >> testContextMenuBuilder [

	| e b |
	e := ToElement new.
	b := [ :win :theRequest | win addItem: ToMenuItem new ].
	e contextMenuBuilder: b.
	self assert: e rawContextMenuManager isNotNil.
	self
		assert: e rawContextMenuManager windowBuilder
		identicalTo: b.
	
	space deferAndSettle: [ e removeContextMenuBuilder ].
	self assert: e rawContextMenuManager isNil
]

{ #category : #tests }
TToElementWithContextMenuTest >> testContextMenuBuilder2 [

	| e ttwin |
	e := self newElementWithContextMenuBuilder.
	space deferAndSettle: [ space root addChild: e ].
	self assert: e ensuredContextMenuManager currentWindow isNil.

	space deferAndSettle: [
		ttwin := e newContextMenuOnEvent: BlMouseDownEvent new.
		ttwin popupEvent: (BlMouseDownEvent new position: 0 @ 0) ].
	self assert: ttwin root firstChild isNotNil.

	space deferAndSettle: [ e removeContextMenuBuilder ].
	self assert: e currentContextMenu isNil.
	self assert: e hasContextMenu not.

	self should: [ ttwin close ] raise: Error
]

{ #category : #tests }
TToElementWithContextMenuTest >> testContextMenuCanPopupIfElementInSpace [
	"test that context menu item are added on popup (an not on window instanciation)"

	| e ttwin |
	e := ToElement new.
	self assert: e currentContextMenu isNil.
	self assert: e rawContextMenuManager isNil.
	e contextMenuBuilder: [ :win :theElement |
		win addItem: ToMenuItem new ].
	self assert: e rawContextMenuManager isNotNil.
	ttwin := e newContextMenuOnEvent: nil.
	self assert: ttwin isClosed.
	self assert: ttwin root hasChildren.
	self
		should: [ ttwin popupEvent: (BlMouseDownEvent new position: 0 @ 0) ]
		raise: Error.
	self assert: ttwin isClosed.
	self assert: ttwin root hasChildren.

	space deferAndSettle: [
		space root addChild: e.
		ttwin popupEvent: (BlMouseDownEvent new position: 0 @ 0) ].
	self assert: ttwin isOpened.
	self assert: ttwin root hasChildren.
	self assert: e ensuredContextMenuManager currentWindow isNotNil.
	self assert: e ensuredContextMenuManager anchorElement identicalTo: e.
	self assert: e currentContextMenu identicalTo: ttwin.
	self
		assert: e currentContextMenu
		identicalTo: e ensuredContextMenuManager currentWindow.
	
	space deferAndSettle: [ ttwin close ].
	self assert: ttwin isClosed.
	self assert: e currentContextMenu isNil.
	self assert: e ensuredContextMenuManager currentWindow isNil.
	self assert: e ensuredContextMenuManager anchorElement identicalTo: e
]

{ #category : #tests }
TToElementWithContextMenuTest >> testContextMenuRequest [
	"test that context menu item are added on popup (an not on window instanciation)"

	| e ttwin request |
	e := ToElement new.
	space deferAndSettle: [ space root addChild: e ].
	self assert: e currentContextMenu isNil.
	self assert: e rawContextMenuManager isNil.
	e contextMenuBuilder: [ :win :theRequest |
		win addItem: ToMenuItem new.
		request := theRequest ].
	ttwin := e newContextMenuOnEvent: nil.
	self assert: request isNotNil.
	self
		assert: request class
		identicalTo: ttwin manager windowRequestClass.
	self assert: request target identicalTo: e
]

{ #category : #tests }
TToElementWithContextMenuTest >> testContextMenuWithoutItemDoesNotOpen [
	"The right click is then for the menu of a parent"

	| parent child |
	child := ToElement new
		         extent: 50 @ 50;
		         contextMenuBuilder: [ :menu :request |  ];
		         yourself.
	parent := ToElement new
		          extent: 100 @ 100;
		          contextMenuBuilder: [ :menu :request | menu addItem: ToMenuItem new ];
		          addChild: child;
		          yourself.
	space deferAndSettle: [ space root addChild: parent ].
	child eventSimulator secondaryClick.
	self deny: child hasContextMenu.
	self assert: parent hasContextMenu
]

{ #category : #tests }
TToElementWithContextMenuTest >> testCurrentContextMenu [

	| e ttwin |
	e := self newElementWithContextMenuBuilder.
	self assert: e currentContextMenu isNil.
	self assert: (e eventDispatcher hasEventHandlerSuchThat: [ :eh |
			 eh isKindOf: ToContextMenuManager ]).
	ttwin := e newContextMenuOnEvent: nil.
	e contextMenuBuilder: [ :menu :request |
		menu addAllItems: { ToMenuItem new } ].
	self assert: e hasContextMenu.
	self assert: e currentContextMenu isNotNil.
	self assert: e currentContextMenu identicalTo: ttwin
]

{ #category : #tests }
TToElementWithContextMenuTest >> testCurrentContextMenu2 [

	| e |
	e := ToElement new.
	e contextMenuBuilder: [ :menu :request |
		menu addAllItems: { ToMenuItem new } ].
	self assert: e currentContextMenu isNil.
	e newContextMenuOnEvent: nil.
	self assert: e currentContextMenu isNotNil.
	self
		assert: e currentContextMenu class
		equals: e ensuredContextMenuManager windowClass
]

{ #category : #tests }
TToElementWithContextMenuTest >> testEnsuredContextMenuManager [

	| e ttwin |
	e := ToElement new.
	space deferAndSettle: [ space root addChild: e ].
	self assert: e currentContextMenu isNil.
	self assert: e rawContextMenuManager isNil.
	e contextMenuBuilder: [ :win :theElement |
		win addItem: ToMenuItem new ].
	self assert: e rawContextMenuManager isNotNil.
	ttwin := e newContextMenuOnEvent: nil.

	space deferAndSettle: [ ttwin popupEvent: (BlMouseDownEvent new position: 0 @ 0) ].
	self assert: e ensuredContextMenuManager currentWindow isNotNil.
	self assert: e ensuredContextMenuManager anchorElement identicalTo: e.

	space deferAndSettle: [ ttwin close ].
	self assert: e ensuredContextMenuManager currentWindow isNil.
	self assert: e ensuredContextMenuManager anchorElement identicalTo: e
]

{ #category : #tests }
TToElementWithContextMenuTest >> testHasContextMenu [

	| e |
	e := ToElement new.
	self assert: e rawContextMenuManager isNil.
	self should: [ e newContextMenuOnEvent: nil ] raise: Error.
	e contextMenuBuilder: [ :menu :request |
		menu addAllItems: { ToMenuItem new } ].
	self assert: e rawContextMenuManager isNotNil
]

{ #category : #tests }
TToElementWithContextMenuTest >> testNewContextMenu [

	| e |
	e := ToElement new.
	self deny: e hasContextMenu.
	e contextMenuBuilder: [ :menu :request |
		menu addAllItems: { ToMenuItem new } ].
	self assert: e currentContextMenu isNil.
	e newContextMenu.
	self assert: e hasContextMenu.
	self assert: e currentContextMenu isNotNil.
	self
		assert: e currentContextMenu class
		equals: e ensuredContextMenuManager windowClass
]

{ #category : #tests }
TToElementWithContextMenuTest >> testNewContextMenuOnEvent [

	| e |
	e := ToElement new.
	self assert: e currentContextMenu isNil.
	self assert: e rawContextMenuManager isNil.
	self should: [ e newContextMenuOnEvent: nil ] raise: Error.
	e contextMenuBuilder: [ :menu :request | menu addAllItems: {  } ].
	self assert: e rawContextMenuManager isNotNil.
	e newContextMenuOnEvent: nil.
	self assert: e ensuredContextMenuManager currentWindow isNotNil.
	self
		assert: e currentContextMenu
		identicalTo: e ensuredContextMenuManager currentWindow
]

{ #category : #tests }
TToElementWithContextMenuTest >> testRawContextMenuManager [

	| e |
	e := ToElement new.
	self assert: e rawContextMenuManager isNil.
	e contextMenuBuilder: [ :menu :request | menu addAllItems: {  } ].
	self assert: e rawContextMenuManager isNotNil.
	e removeContextMenuBuilder.
	self assert: e rawContextMenuManager isNil
]

{ #category : #tests }
TToElementWithContextMenuTest >> testRemoveContextMenuBuilder [

	| e |
	e := self newElementWithContextMenuBuilder.
	self assert: e rawContextMenuManager isNotNil.
	e removeContextMenuBuilder.
	self assert: e rawContextMenuManager isNil
]
