Class {
	#name : #ToButtonTest,
	#superclass : #ToParameterizedHostTest,
	#category : #'Toplo-Widget-Button-Tests-Core'
}

{ #category : #tests }
ToButtonTest >> testButton [
	"Test default values of a new button"

	| button |
	button := ToButton new.

	self assert: button isHorizontal.

	self assert: button isStartToEnd.
	self deny: button isEndToStart.

	self assert: button icon isNil.
	self assert: button label isNil
]

{ #category : #'click handler' }
ToButtonTest >> testCheckable [

	| but handler |
	but := ToButton new.
	self deny: but isCheckable.
	self assert: but checkableState isNil.
	handler := but checkableEventHandler.
	self assert: handler isNil.
	but checkable: true.
	self assert: but checkableState isNotNil.
	handler := but checkableEventHandler.
	self assert: handler isNotNil.
	self assert: (but eventDispatcher handlers includes: handler).
	but checkable: false.
	self assert: but checkableState isNil.
	self deny: (but eventDispatcher handlers includes: handler).
	self assert: but checkableEventHandler isNil
]

{ #category : #'click handler' }
ToButtonTest >> testClickAborted [

	| button count |
	count := 0.
	button := ToButton new.
	button labelText: 'XXXXX'.
	button icon: (ToImage inner: (BlElement new
				  extent: 30 @ 30;
				  background: Color blue;
				  yourself)).
	button matchParent.
	button clickAction: [ count := count + 1 ].
	space deferAndSettle: [ space root addChild: button ].

	button eventSimulator mouseDown.
	button icon eventSimulator mouseUp.
	self assert: count equals: 1.

	button icon eventSimulator mouseDown.
	button eventSimulator mouseUp.
	self assert: count equals: 2.

	button label eventSimulator mouseDown.
	button eventSimulator mouseUp.
	self assert: count equals: 3.

	button eventSimulator mouseDown.
	button label eventSimulator mouseUp.
	self assert: count equals: 4
]

{ #category : #'click handler' }
ToButtonTest >> testClickAborted2 [

	| button count |
	count := 0.
	button := ToButton new.
	button labelText: 'XXXXX'.
	button icon: (ToImage inner: (BlElement new
				  extent: 30 @ 30;
				  background: Color blue;
				  yourself)).
	button matchParent.
	button clickAction: [ count := count + 1 ].
	space deferAndSettle: [ space root addChild: button ].

	button label eventSimulator mouseDown.
	button icon eventSimulator mouseUp.
	self assert: count equals: 1
]

{ #category : #'click handler' }
ToButtonTest >> testClickWhenDisabled [

	| but done |
	but := ToButton new.
	done := 0.
	but clickAction: [ done := done + 1 ].
	but disable.
	space deferAndSettle: [ space root addChild: but ].

	but eventSimulator click.
	self assert: done equals: 0
]

{ #category : #'click handler' }
ToButtonTest >> testClickWith1Action [

	| but done |
	but := ToButton new.
	space deferAndSettle: [ space root addChild: but ].
	done := 0.
	but clickAction: [ done := done + 1 ].
	but dispatchEvent: BlMouseUpEvent primary asClickEvent.
	self assert: done equals: 1
]

{ #category : #'click handler' }
ToButtonTest >> testClickWith2Actions [

	| but done link1 link2 |
	but := ToButton new.
	space deferAndSettle: [ space root addChild: but ].
	done := 0.
	link1 := but newClickAction: [ done := done + 1 ].
	but dispatchEvent: BlMouseUpEvent primary asClickEvent.
	self assert: done equals: 1.

	link2 := but newClickAction: [ done := done + 10 ].
	but dispatchEvent: BlMouseUpEvent primary asClickEvent.
	self assert: done equals: 12.

	link2 unlink.
	but dispatchEvent: BlMouseUpEvent primary asClickEvent.
	self assert: done equals: 13.

	link1 unlink.
	but dispatchEvent: BlMouseUpEvent primary asClickEvent.
	self assert: done equals: 13
]

{ #category : #'click handler' }
ToButtonTest >> testClickWithoutAction [

	| but |
	but := ToButton new.
	but dispatchEvent: BlMouseUpEvent primary asClickEvent
]

{ #category : #tests }
ToButtonTest >> testDisabledButtonDimsFormEndElement [

	| button |
	button := ToButton new.
	button endElement: (ToImage inner: (self iconNamed: #delete)).
	space deferAndSettle: [ space root addChild: button ].
	self assert: button endElement innerImage opacity equals: 1.0.

	space deferAndSettle: [ button disable ].
	self assert: button endElement innerImage opacity equals: 0.5.

	space deferAndSettle: [ button enable ].
	self assert: button endElement innerImage opacity equals: 1.0
]

{ #category : #tests }
ToButtonTest >> testDisabledButtonDimsFormIcon [

	| button |
	button := ToButton new.
	button iconImage: (self iconNamed: #delete).
	space deferAndSettle: [ space root addChild: button ].
	self assert: button icon innerImage opacity equals: 1.0.

	space deferAndSettle: [ button disable ].
	self assert: button icon innerImage opacity equals: 0.5.

	space deferAndSettle: [ button enable ].
	self assert: button icon innerImage opacity equals: 1.0
]

{ #category : #tests }
ToButtonTest >> testDisabledButtonDimsNewFormIcon [

	| button |
	button := ToButton new.
	button disable.
	space deferAndSettle: [ space root addChild: button ].

	space deferAndSettle: [ button iconImage: (self iconNamed: #delete) ].
	self assert: button icon innerImage opacity equals: 0.5.

	space deferAndSettle: [ button icon innerImage: (self iconNamed: #add) ].
	self assert: button icon innerImage opacity equals: 0.5
]

{ #category : #tests }
ToButtonTest >> testDisabledButtonDoesNotDimSvgIconTwice [
	"The color of a disabled icon is already translucent."

	| button |
	button := ToButton new.
	button iconImage: ToMiscellaneousIcons filled_pending_work.
	button disable.
	space deferAndSettle: [ space root addChild: button ].
	self assert: button icon innerImage opacity equals: 1.0
]

{ #category : #tests }
ToButtonTest >> testLabelKeepsTheColorsOfItsText [

	| button text |
	text := 'red text' asRopedText.
	text attribute: (BlTextForegroundAttribute paint: Color red) from: 1 to: 3.
	button := ToButton labelText: text.
	space deferAndSettle: [ space root addChild: button ].
	self assertCollection: (button label text attributesAt: 1) includesAll: { (BlTextForegroundAttribute paint: Color red) }.
	self assertCollection: (button label text attributesAt: 5) includesAll: { (BlTextForegroundDefaultAttribute paint: (button valueOfTokenNamed: #'color-text')) }.

	button eventSimulator mouseMoveInside.
	space settle.
	self assertCollection: (button label text attributesAt: 1) includesAll: { (BlTextForegroundAttribute paint: Color red) }.
	self assertCollection: (button label text attributesAt: 5) includesAll: { (BlTextForegroundDefaultAttribute paint: (button valueOfTokenNamed: #'color-primary')) }
]

{ #category : #'click handler' }
ToButtonTest >> testLinkClickAction [

	| but count |
	count := 0.
	but := ToButton new.
	but matchParent.
	but clickAction: [ count := count + 1 ].
	space deferAndSettle: [ space root addChild: but ].
	but eventSimulator mouseDown.
	but eventSimulator mouseUp.
	self assert: count equals: 1
]

{ #category : #'click handler' }
ToButtonTest >> testRemoveClickAction [

	| but done link |
	but := ToButton new.
	space deferAndSettle: [ space root addChild: but ].
	done := 0.
	link := but newClickAction: [ done := done + 1 ].
	but dispatchEvent: BlMouseUpEvent primary asClickEvent.
	self assert: done equals: 1.

	link unlink.
	but dispatchEvent: BlMouseUpEvent primary asClickEvent.
	self assert: done equals: 1
]
