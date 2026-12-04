"
A ToStyleSheetTest is a test class for testing the behavior of ToStyleSheet
"
Class {
	#name : #ToStyleSheetApplicationTest,
	#superclass : #ToTestCaseWithSpace,
	#instVars : [
		'styleSheet',
		'theme'
	],
	#category : #'Toplo-Tests-Core-StyleSheet'
}

{ #category : #running }
ToStyleSheetApplicationTest >> setUp [

	super setUp.
	styleSheet := ToStyleSheet new
		              inherits: false;
		              local: false;
		              yourself.
	theme := ToStyleSheetTheme new
]

{ #category : #tests }
ToStyleSheetApplicationTest >> testButtonLabelSkin0 [

	| button labelSkin attributes foregroundAttr prop writers label |
	" declare a local only stylesheet "
	prop := ToPseudoProperty new name: #'text-attributes'.
	prop writer: [ :e :v |
		e text attributes:
			(BlTextAttributesBuilder new foreground: v) attributes ].

	styleSheet
		select: ((ToStampSelector new addStamp: #'button-label')
				 withParent:
				 (ToStampSelector new addAllStamps: #( #button #danger ))
				 atDepth: 2)
		style: [ :sr |
			sr write: prop with: [ :e | e valueOfTokenNamed: #'color-error' ].
			sr
				when: ToDisabledSkinEvent
				write: prop
				with: [ :e | e valueOfTokenNamed: #'color-text-disabled' ].
			sr
				when: ToInstallSkinEvent
				write: prop
				with: [ :e | e valueOfTokenNamed: #'color-error' ].
			sr
				when: ToHoveredSkinEvent
				write: prop
				with: [ :e | e valueOfTokenNamed: #'color-error-hover' ].
			sr
				when: ToPressedSkinEvent
				write: prop
				with: [ :e | e valueOfTokenNamed: #'color-error-pressed' ] ].

	button := ToButton new.
	label := (ToLabel text: 'Default') defaultSkin: nil.
	label addStamp: #'button-label'.
	button label: label.
	space deferAndSettle: [
		space toTheme: theme.
		space root addChild: button.
		button styleSheet: styleSheet].
	labelSkin := ToBeeSkin new.
	self assert: (button hasStamp: #danger) not.
	self assert: (button label hasStamp: #'button-label').

	writers := theme applicableListenersFor: button label.
	" writers should be empty since the label rule expect the button 
	to be of class #danger and the label to be with style class #'button-label'"
	self assert: writers isEmpty.

	space deferAndSettle: [
		button addAllStamps: #( #button #danger ).
		button applyConfiguration ].
	writers := theme applicableListenersFor: button label.
	self assert: writers size equals: 4.

	space deferAndSettle: [
		labelSkin skinEventListeners: writers.
		button label defaultSkin: labelSkin.
		button label skinManager installNewSkinIn: button label ].
	attributes := button label text attributesAt: 1.
	self assert: attributes isNotEmpty.

	foregroundAttr := attributes
		detect: [ :eachAttribute |
			eachAttribute isKindOf: BlTextForegroundAttribute ]
		ifNone: [
			self fail: 'should have a foreground attribute (toTheme colorError)' ].
	self
		assert: foregroundAttr paint
		equals: (button valueOfTokenNamed: #'color-error')
]

{ #category : #tests }
ToStyleSheetApplicationTest >> testButtonSkin0 [

	| button skin labelSkin attributes foregroundAttr writers label nb |

	" default button rule "
	styleSheet
		select: (ToStampSelector new addStamp: #button)
		style: [ :sr |
			| p |
			p := ToFeatureProperty new name: #background.
			sr
				when: ToDisabledSkinEvent
				write: p
				with: [ :e | e valueOfTokenNamed: #'color-bg-container-disabled' ].

			p := ToFeatureProperty new name: #border.

			sr
				when: ToDisabledSkinEvent
				write: p
				with: [ :e | e valueOfTokenNamed: #'color-border-disabled' ].
			sr
				when: ToInstallSkinEvent
				write: p
				with: [ :e | e valueOfTokenNamed: #'color-border' ].
			sr
				when: ToHoveredSkinEvent
				write: p
				with: [ :e | e valueOfTokenNamed: #'color-primary-hover' ].
			sr
				when: ToPressedSkinEvent
				write: p
				with: [ :e | e valueOfTokenNamed: #'color-primary-pressed' ] ].

	styleSheet script
		select: ((ToStampSelector new addStamp: #'button-label')
				 withParent:
				 (ToStampSelector new addAllStamps: #( #button #danger ))
				 atDepth: 2)
		style: [ :sr |
			| tp |
			tp := ToPseudoProperty new name: #'text-attributes'.
			tp writer: [ :e :v |
				e text attributes:
					(BlTextAttributesBuilder new foreground: v) attributes ].

			sr
				when: ToDisabledSkinEvent
				write: tp
				with: [ :e | e valueOfTokenNamed: #'color-text-disabled' ].
			sr
				when: ToInstallSkinEvent
				write: tp
				with: [ :e | e valueOfTokenNamed: #'color-error' ].
			sr
				when: ToHoveredSkinEvent
				write: tp
				with: [ :e | e valueOfTokenNamed: #'color-error-hover' ].
			sr
				when: ToPressedSkinEvent
				write: tp
				with: [ :e | e valueOfTokenNamed: #'color-error-pressed' ] ].

	button := ToButton new.
	space deferAndSettle: [
		space toTheme: theme.
		space root addChild: button.
		button addStamp: #button.
		button styleSheet: styleSheet ].
	writers := theme applicableListenersFor: button.
	self assert: writers size equals: 5.

	skin := ToBeeSkin new.
	skin skinEventListeners: writers.
	space deferAndSettle: [
		button defaultSkin: nil.
		"self assert: button skinManager installedSkin isNil."
		button defaultSkin: skin.
		button skinManager installNewSkinIn: button ].
	self assert: button border width equals: 1.
	self assert: button border paint isColorPaint.
	self
		assert: button border paint color
		equals: (button valueOfTokenNamed: #'color-border').

	label := ToLabel text: 'Default'.
	label defaultSkin: nil.
	space deferAndSettle: [ button label: label ].
	labelSkin := ToStyleSheetSkin new.
	writers := theme applicableListenersFor: button label.
	nb := writers size.
	self assert: nb equals: 0.

	button label addStamp: #'button-label'.
	writers := theme applicableListenersFor: button label.
	" should be empty since the label rule expect the button to be of class #danger "
	self assert: writers size equals: nb.

	button addAllStamps: #( #button #danger ).
	button applyConfiguration.
	writers := theme applicableListenersFor: button label.
	self assert: writers size equals: nb + 4.

	labelSkin skinEventListeners: writers.
	space deferAndSettle: [
		label defaultSkin: labelSkin.
		label skinManager installNewSkinIn: label ].
	attributes := button label text attributesAt: 1.
	self assert: attributes isNotEmpty.

	foregroundAttr := attributes
		detect: [ :eachAttribute |
			eachAttribute isKindOf: BlTextForegroundAttribute ]
		ifNone: [
			self fail: 'should have a foreground attribute (toTheme colorError)' ].
	self
		assert: foregroundAttr paint
		equals: (button label valueOfTokenNamed: #'color-error')
]

{ #category : #tests }
ToStyleSheetApplicationTest >> testButtonSkinWithInterspace [

	| elem writers skin interspaceProp layoutProp |

	interspaceProp := ToPseudoProperty
		                  name: #'layout-interspace'
		                  reader: [ :e | e layout startInterspace ]
		                  writer: [ :e :v | e layout interspace: v ].
	layoutProp := ToFeatureProperty name: #layout.

	styleSheet
		select: (ToStampSelector new addStamp: #button)
			|| (ToStampSelector new addAllStamps: #( #button #horizontal ))
		style: [ :sr |
			sr write: layoutProp with: BlLinearLayout horizontal.
			sr write: interspaceProp with: 10 ].

	elem := ToElement new.
	elem styleSheet: styleSheet.
	space deferAndSettle: [ space root addChild: elem ].
	writers := theme applicableListenersFor: elem.
	self assert: writers size equals: 0.

	elem addStamp: #button.
	writers := theme applicableListenersFor: elem.
	self assert: writers size equals: 2.

	skin := ToStyleSheetSkin new.
	skin skinEventListeners: writers.
	space deferAndSettle: [
		elem defaultSkin: skin.
		elem skinManager installNewSkinIn: elem ].
	self assert: (elem layout isKindOf: BlLinearLayout).
	self assert: elem layout interspace equals: 10
]

{ #category : #tests }
ToStyleSheetApplicationTest >> testEmptyStyleSheet [

	self assert: (theme applicableListenersFor: ToElement new) isEmpty
]

{ #category : #tests }
ToStyleSheetApplicationTest >> testSkinWith2SkinEventActionOnSameSkinEventEvent [

	| elem listeners skin |

	" here the border should be blue because only the last one is applied (for the same event) "
	styleSheet select: (ToIdSelector new id: #a) style: [ :sr |
		sr
			when: ToInstallSkinEvent
			do: [ :e :evt | e border: (BlBorder paint: Color red width: 3) ].
		sr
			when: ToInstallSkinEvent
			do: [ :e :evt | e border: (BlBorder paint: Color blue width: 1) ] ].

	elem := ToElement new.
	elem styleSheet: styleSheet.
	elem id: #a.
	space deferAndSettle: [ space root addChild: elem ].
	listeners := theme applicableListenersFor: elem.
	self assert: listeners size equals: 1.

	skin := ToStyleSheetSkin new.
	skin skinEventListeners: listeners.
	space deferAndSettle: [
		elem defaultSkin: skin.
		elem skinManager installNewSkinIn: elem ].
	self assert: elem border width equals: 1.
	self assert: elem border paint isColorPaint.
	self assert: elem border paint color equals: Color blue
]

{ #category : #tests }
ToStyleSheetApplicationTest >> testSkinWithAnUniversalRule [

	| elem skin writers |

	styleSheet select: ToUniversalSelector new style: [ :sr |
		sr
			when: ToInstallSkinEvent
			write: (ToFeatureProperty new name: #background)
			with: Color red ].

	elem := ToElement new.
	elem styleSheet: styleSheet.
	space deferAndSettle: [ space root addChild: elem ].
	writers := theme applicableListenersFor: elem.
	self assert: writers size equals: 1.

	skin := ToStyleSheetSkin new.
	skin skinEventListeners: writers.
	space deferAndSettle: [
		elem defaultSkin: skin.
		elem skinManager installNewSkinIn: elem ].
	self assert: elem background paint color equals: Color red
]

{ #category : #tests }
ToStyleSheetApplicationTest >> testSkinWithChildRule [
	" with a direct child "

	| skin parent child writers|

	styleSheet
		select: ((ToIdSelector new id: #child) withParent:
				 (ToStampSelector new addStamp: #parent))
		style: [ :sr |
			sr
				when: ToInstallSkinEvent
				write: (ToFeatureProperty new name: #border)
				with: (BlBorder paint: Color red width: 3) ].

	parent := ToElement new addStamp: #parent.
	parent styleSheet: styleSheet.
	space deferAndSettle: [ space root addChild: parent ].
	child := ToElement new id: #child.
	writers := theme applicableListenersFor: child.
	self assert: writers size equals: 0.

	parent addChild: child.
	writers := theme applicableListenersFor: child.
	self assert: writers size equals: 1.

	skin := ToStyleSheetSkin new.
	skin skinEventListeners: writers.
	space deferAndSettle: [
		child defaultSkin: skin.
		parent skinManager installNewSkinIn: parent.
		child skinManager installNewSkinIn: child ].
	self assert: child border width equals: 3.
	self assert: child border paint isColorPaint.
	self assert: child border paint color equals: Color red
]

{ #category : #tests }
ToStyleSheetApplicationTest >> testSkinWithChildRule2 [
	" with a direct child "

	| skin parent child writers subParent |

	styleSheet
		select: ((ToIdSelector new id: #child)
				 withParent: (ToStampSelector new addStamp: #parent)
				 atDepth: 2)
		style: [ :sr |
			sr
				when: ToInstallSkinEvent
				write: (ToFeatureProperty new name: #border)
				with: (BlBorder paint: Color red width: 3) ].

	parent := ToElement new addStamp: #parent.
	parent styleSheet: styleSheet.
	space deferAndSettle: [ space root addChild: parent ].
	subParent := ToElement new.
	child := ToElement new id: #child.
	writers := theme applicableListenersFor: child.
	self assert: writers size equals: 0.

	space deferAndSettle: [
		parent addChild: subParent.
		subParent addChild: child ].
	writers := theme applicableListenersFor: child.
	self assert: writers size equals: 1.

	skin := ToStyleSheetSkin new.
	skin skinEventListeners: writers.
	space deferAndSettle: [
		child defaultSkin: skin.
		parent skinManager installNewSkinIn: parent.
		child skinManager installNewSkinIn: child ].
	self assert: child border width equals: 3.
	self assert: child border paint isColorPaint.
	self assert: child border paint color equals: Color red
]

{ #category : #tests }
ToStyleSheetApplicationTest >> testSkinWithIdRule [

	| elem writers skin |

	styleSheet select: (ToIdSelector new id: #a) style: [ :sr |
		sr
			write: (ToFeatureProperty new name: #border)
			with: (BlBorder paint: Color red width: 3) ].

	elem := ToElement new.
	elem styleSheet: styleSheet.
	space deferAndSettle: [ space root addChild: elem ].
	writers := theme applicableListenersFor: elem.
	self assert: writers size equals: 0.

	space deferAndSettle: [ elem id: #a ].
	writers := theme applicableListenersFor: elem.
	self assert: writers size equals: 1.

	skin := ToStyleSheetSkin new.
	skin skinEventListeners: writers.
	space deferAndSettle: [ elem defaultSkin: skin ].
	self assert: elem border width equals: 3.
	self assert: elem border paint isColorPaint.
	self assert: elem border paint color equals: Color red
]

{ #category : #tests }
ToStyleSheetApplicationTest >> testSkinWithSkinEventAction [

	| elem listeners skin |

	styleSheet select: (ToIdSelector new id: #a) style: [ :sr |
		sr do: [ :e | e border: (BlBorder paint: Color red width: 3) ] ].

	elem := ToElement new.
	elem styleSheet: styleSheet.
	space deferAndSettle: [ space root addChild: elem ].
	listeners := theme applicableListenersFor: elem.
	self assert: listeners size equals: 0.

	space deferAndSettle: [ elem id: #a ].
	listeners := theme applicableListenersFor: elem.
	self assert: listeners size equals: 1.

	skin := ToStyleSheetSkin new.
	skin skinEventListeners: listeners.
	space deferAndSettle: [ elem defaultSkin: skin ].
	self assert: elem border width equals: 3.
	self assert: elem border paint isColorPaint.
	self assert: elem border paint color equals: Color red
]

{ #category : #tests }
ToStyleSheetApplicationTest >> testSkinWithSkinEventAction2 [

	| elem listeners skin |

	styleSheet select: (ToIdSelector new id: #a) style: [ :sr |
		sr
			when: ToInstallSkinEvent
			do: [ :e | e border: (BlBorder paint: Color red width: 3) ] ].

	elem := ToElement new.
	elem styleSheet: styleSheet.
	space deferAndSettle: [ space root addChild: elem ].
	listeners := theme applicableListenersFor: elem.
	self assert: listeners size equals: 0.

	space deferAndSettle: [ elem id: #a ].
	listeners := theme applicableListenersFor: elem.
	self assert: listeners size equals: 1.

	skin := ToStyleSheetSkin new.
	skin skinEventListeners: listeners.
	space deferAndSettle: [ elem defaultSkin: skin ].
	self assert: elem border width equals: 3.
	self assert: elem border paint isColorPaint.
	self assert: elem border paint color equals: Color red
]

{ #category : #tests }
ToStyleSheetApplicationTest >> testSkinWithSkinEventActionMixedWithWriter [

	| elem listeners skin |

	" here the border should be blue even the skinEventAction is added after "
	styleSheet select: (ToIdSelector new id: #a) style: [ :sr |
		sr
			write: (ToFeatureProperty new name: #border)
			with: (BlBorder paint: Color blue width: 1).
		sr
			when: ToInstallSkinEvent
			do: [ :e | e border: (BlBorder paint: Color red width: 3) ] ].

	elem := ToElement new.
	elem styleSheet: styleSheet.
	space deferAndSettle: [ space root addChild: elem ].
	listeners := theme applicableListenersFor: elem.
	self assert: listeners size equals: 0.

	space deferAndSettle: [ elem id: #a ].
	listeners := theme applicableListenersFor: elem.
	self assert: listeners size equals: 2.

	skin := ToStyleSheetSkin new.
	skin skinEventListeners: listeners.
	space deferAndSettle: [ elem defaultSkin: skin ].
	self assert: elem border width equals: 1.
	self assert: elem border paint isColorPaint.
	self assert: elem border paint color equals: Color blue
]

{ #category : #'tests - style sheet style' }
ToStyleSheetApplicationTest >> testStyleSheetStyle0 [

	| button skin writers |

	styleSheet select: #button asStampSelector style: [ :sr |
		sr write: (styleSheet property: #background) with: Color white.
		sr
			when: ToInstallSkinEvent
			write: (styleSheet property: #background)
			with: [ :e | Color black ].
		sr
			when: ToDisabledSkinEvent
			write: (styleSheet property: #background)
			with: [ :e | e valueOfTokenNamed: #'color-bg-container-disabled' ] ].

	button := ToElement new.
	button styleSheet: styleSheet.
	button addStamp: #button.
	space deferAndSettle: [ space root addChild: button ].
	writers := theme applicableListenersFor: button.
	self assert: writers size equals: 2.

	skin := ToStyleSheetSkin new.
	skin skinEventListeners: writers.
	space deferAndSettle: [
		button defaultSkin: skin.
		button skinManager installNewSkinIn: button ].
	self assert: button background paint isColorPaint.
	self assert: button background paint color equals: Color black
]

{ #category : #'tests - style sheet style' }
ToStyleSheetApplicationTest >> testStyleSheetStyleWithSubRules0 [

	| button skin writers |
	styleSheet select: #button asStampSelector style: [ :sr |
		sr select: #danger asStampSelector style: [
			sr write: (styleSheet property: #background) with: Color red.
			sr
				when: ToDisabledSkinEvent
				write: (styleSheet property: #background)
				with: [ :e | Color red alpha: 0.1 ] ].
		sr write: (styleSheet property: #background) with: Color white.
		sr
			when: ToInstallSkinEvent
			write: (styleSheet property: #background)
			with: [ :e | Color black ].
		sr
			when: ToDisabledSkinEvent
			write: (styleSheet property: #background)
			with: [ :e | Color yellow ] ].

	button := ToElement new.
	space deferAndSettle: [
		space root addChild: button.
		button styleSheet: styleSheet.
		button addStamp: #button ].

	writers := theme applicableListenersFor: button.
	self assert: writers size equals: 2.

	skin := ToStyleSheetSkin new.
	skin skinEventListeners: writers.
	space deferAndSettle: [ button defaultSkin: skin ].
	"button skinManager installNewSkinIn: button."
	self assert: button background paint isColorPaint.
	self assert: button background paint color equals: Color black.

	space deferAndSettle: [ button disabled: true ].
	self assert: button background paint isColorPaint.
	self assert: button background paint color equals: Color yellow.

	space deferAndSettle: [
		button disabled: false.
		button addStamp: #danger ].
	writers := theme applicableListenersFor: button.
	skin := ToStyleSheetSkin new.
	skin skinEventListeners: writers.
	space deferAndSettle: [ button defaultSkin: skin ].
	"button skinManager installNewSkinIn: button."
	self assert: button background paint isColorPaint.
	self assert: button background paint color equals: Color red.

	space deferAndSettle: [ button disabled: true ].
	self assert: button background paint isColorPaint.
	self
		assert: button background paint color
		equals: (Color red alpha: 0.1)
]

{ #category : #'tests - style sheet style' }
ToStyleSheetApplicationTest >> testStyleSheetStyleWithSubRules1 [

	| elem child childchild1 childchild2 skin writers |

	elem := ToElement new addStamp: #elem.
	space deferAndSettle: [ space root addChild: elem ].

	child := ToElement new addStamp: #child.
	childchild1 := ToElement new addStamp: #childchild1.
	childchild2 := ToElement new addStamp: #childchild2.

	child styleSheet: styleSheet.
	" default button rule "
	styleSheet select: #child asStampSelector style: [ :sr |
		sr select: sr any style: [
			sr
				write: (styleSheet property: #background)
				with: [ :e | Color red ] ] ].

	space deferAndSettle: [
		elem addChild: child.
		child addChild: childchild1.
		child addChild: childchild2 ].

	writers := theme applicableListenersFor: elem.
	self assert: writers size equals: 0.
	writers := theme applicableListenersFor: childchild1.
	self assert: writers size equals: 0.
	writers := theme applicableListenersFor: childchild1.
	self assert: writers size equals: 0.
	writers := theme applicableListenersFor: child.
	self assert: writers size equals: 1.

	skin := ToStyleSheetSkin new.
	skin skinEventListeners: writers.
	space deferAndSettle: [
		child defaultSkin: skin.
		child skinManager installNewSkinIn: child ].
	self assert: child background paint isColorPaint.
	self assert: child background paint color equals: Color red
]

{ #category : #'tests - style sheet style' }
ToStyleSheetApplicationTest >> testStyleSheetStyleWithSubRules2 [

	| elem child childchild1 childchild2 skin writers |

	elem := ToElement new addStamp: #elem.
	child := ToElement new addStamp: #child.
	childchild1 := ToElement new addStamp: #childchild1.
	childchild2 := ToElement new addStamp: #childchild2.
	elem styleSheet: styleSheet.
	elem addChild: child.
	child addChild: childchild1.
	child addChild: childchild2.
	space deferAndSettle: [
		space root addChild: elem ].

	" default button rule "
	styleSheet
		select: (#child asStampSelector withParent: #elem asStampSelector)
		style: [ :sr |
			sr select: sr any style: [
				sr
					write: (styleSheet property: #background)
					with: [ :e | Color red ] ] ].

	writers := theme applicableListenersFor: elem.
	self assert: writers size equals: 0.
	writers := theme applicableListenersFor: childchild1.
	self assert: writers size equals: 0.
	writers := theme applicableListenersFor: childchild1.
	self assert: writers size equals: 0.
	writers := theme applicableListenersFor: child.
	self assert: writers size equals: 1.

	skin := ToStyleSheetSkin new.
	skin skinEventListeners: writers.
	space deferAndSettle: [
		child defaultSkin: skin.
		child skinManager installNewSkinIn: child ].
	self assert: child background paint isColorPaint.
	self assert: child background paint color equals: Color red
]

{ #category : #'tests - style sheet style' }
ToStyleSheetApplicationTest >> testStyleSheetStyleWithSubRules22 [

	| elem child childchild1 childchild2 skin writers |

	elem := ToElement new addAllStamps: #( elem #red ).
	child := ToElement new addStamp: #child.
	childchild1 := ToElement new addStamp: #childchild1.
	childchild2 := ToElement new addStamp: #childchild2.
	elem styleSheet: styleSheet.
	elem addChild: child.
	child addChild: childchild1.
	child addChild: childchild2.
	space deferAndSettle: [
		space root addChild: elem ].

	" default button rule "
	styleSheet
		select: (#child asStampSelector withParent: #elem asStampSelector)
		style: [ :sr |
			sr select: (sr withParent: #red asStampSelector) style: [
				sr
					write: (styleSheet property: #background)
					with: [ :e | Color red ] ] ].

	writers := theme applicableListenersFor: elem.
	self assert: writers size equals: 0.
	writers := theme applicableListenersFor: childchild1.
	self assert: writers size equals: 0.
	writers := theme applicableListenersFor: childchild1.
	self assert: writers size equals: 0.
	writers := theme applicableListenersFor: child.
	self assert: writers size equals: 1.

	skin := ToStyleSheetSkin new.
	skin skinEventListeners: writers.
	space deferAndSettle: [
		child defaultSkin: skin.
		child skinManager installNewSkinIn: child ].
	self assert: child background paint isColorPaint.
	self assert: child background paint color equals: Color red
]

{ #category : #'tests - style sheet style' }
ToStyleSheetApplicationTest >> testStyleSheetStyleWithSubRules3 [

	| elem child childchild1 childchild2 skin writers |

	elem := ToElement new addAllStamps: #( elem #red ).
	child := ToElement new addStamp: #child.
	childchild1 := ToElement new addStamp: #childchild1.
	childchild2 := ToElement new addStamp: #childchild2.
	elem styleSheet: styleSheet.
	elem addChild: child.
	child addChild: childchild1.
	child addChild: childchild2.
	space deferAndSettle: [
		space root addChild: elem ].

	" default button rule "
	styleSheet
		select:
			(#child asStampSelector withParent:
				 ((#( #elem #red ) asStampSelector
					   withChild: #childchild1 asStampSelector
					   atDepth: 2) withChild: #childchild2 asStampSelector atDepth: 2))
		style: [ :sr |
			sr
				write: (styleSheet property: #background)
				with: [ :e | Color red ] ].

	writers := theme applicableListenersFor: elem.
	self assert: writers size equals: 0.
	writers := theme applicableListenersFor: childchild1.
	self assert: writers size equals: 0.
	writers := theme applicableListenersFor: childchild1.
	self assert: writers size equals: 0.
	writers := theme applicableListenersFor: child.
	self assert: writers size equals: 1.

	skin := ToStyleSheetSkin new.
	skin skinEventListeners: writers.
	space deferAndSettle: [
		child defaultSkin: skin.
		child skinManager installNewSkinIn: child ].
	self assert: child background paint isColorPaint.
	self assert: child background paint color equals: Color red
]

{ #category : #'tests - style sheet style' }
ToStyleSheetApplicationTest >> testStyleSheetStyleWithSubRules32 [

	| elem child childchild1 childchild2 skin writers |

	elem := ToElement new addAllStamps: #( elem #red ).
	child := ToElement new addStamp: #child.
	childchild1 := ToElement new addStamp: #childchild1.
	childchild2 := ToElement new addStamp: #childchild2.
	elem styleSheet: styleSheet.
	elem addChild: child.
	child addChild: childchild1.
	child addChild: childchild2.
	space deferAndSettle: [
		space root addChild: elem ].

	styleSheet
		select: (#child asStampSelector withParent: #elem asStampSelector)
		style: [ :sr |
			sr
				select: (((sr withParent: #red asStampSelector)
						  withChild: #childchild1 asStampSelector
						  atDepth: 1) withChild: #childchild2 asStampSelector atDepth: 1)
				style: [
					sr
						write: (styleSheet property: #background)
						with: [ :e | Color red ] ] ].

	writers := theme applicableListenersFor: elem.
	self assert: writers size equals: 0.
	writers := theme applicableListenersFor: childchild1.
	self assert: writers size equals: 0.
	writers := theme applicableListenersFor: childchild1.
	self assert: writers size equals: 0.
	writers := theme applicableListenersFor: child.
	self assert: writers size equals: 1.

	skin := ToStyleSheetSkin new.
	skin skinEventListeners: writers.
	space deferAndSettle: [
		child defaultSkin: skin.
		child skinManager installNewSkinIn: child ].
	self assert: child background paint isColorPaint.
	self assert: child background paint color equals: Color red
]

{ #category : #'tests - style sheet style' }
ToStyleSheetApplicationTest >> testStyleSheetStyleWithSubRules33 [

	| elem child childchild1 childchild2 skin writers |

	elem := ToElement new addAllStamps: #( elem #red ).
	child := ToElement new addStamp: #child.
	childchild1 := ToElement new addStamp: #childchild1.
	childchild2 := ToElement new addStamp: #childchild2.
	elem styleSheet: styleSheet.
	elem addChild: child.
	child addChild: childchild1.
	child addChild: childchild2.
	space deferAndSettle: [
		space root addChild: elem ].

	styleSheet
		select: (#child asStampSelector withParent: #elem asStampSelector)
		style: [ :sr |
			sr
				select: ((sr withParent: #red asStampSelector)
						 withChild: #childchild1 asStampSelector
						 atDepth: 1)
				style: [
					sr
						select: (sr withChild: #childchild2 asStampSelector atDepth: 1)
						style: [
							sr
								write: (styleSheet property: #background)
								with: [ :e | Color red ] ] ] ].

	writers := theme applicableListenersFor: elem.
	self assert: writers size equals: 0.
	writers := theme applicableListenersFor: childchild1.
	self assert: writers size equals: 0.
	writers := theme applicableListenersFor: childchild1.
	self assert: writers size equals: 0.
	writers := theme applicableListenersFor: child.
	self assert: writers size equals: 1.

	skin := ToStyleSheetSkin new.
	skin skinEventListeners: writers.
	space deferAndSettle: [
		child defaultSkin: skin.
		child skinManager installNewSkinIn: child ].
	self assert: child background paint isColorPaint.
	self assert: child background paint color equals: Color red
]

{ #category : #'tests - style sheet style' }
ToStyleSheetApplicationTest >> testStyleSheetStyleWithoutSubRules1 [

	| elem child childchild1 childchild2 skin writers |

	elem := ToElement new addStamp: #elem.
	child := ToElement new addStamp: #child.
	childchild1 := ToElement new addStamp: #childchild1.
	childchild2 := ToElement new addStamp: #childchild2.
	elem styleSheet: styleSheet.
	elem addChild: child.
	child addChild: childchild1.
	child addChild: childchild2.
	space deferAndSettle: [
		space root addChild: elem ].

	" default button rule "
	styleSheet select: #child asStampSelector style: [ :sr |
		sr
			write: (styleSheet property: #background)
			with: [ :e | Color red ] ].

	writers := theme applicableListenersFor: child.
	self assert: writers size equals: 1.

	skin := ToStyleSheetSkin new.
	skin skinEventListeners: writers.
	space deferAndSettle: [
		child defaultSkin: skin.
		child skinManager installNewSkinIn: child ].
	self assert: child background paint isColorPaint.
	self assert: child background paint color equals: Color red
]

{ #category : #'tests - style sheet style' }
ToStyleSheetApplicationTest >> testStyleSheetStyleWithoutSubRules2 [

	| elem child childchild1 childchild2 skin writers |

	elem := ToElement new addStamp: #elem.
	child := ToElement new addStamp: #child.
	childchild1 := ToElement new addStamp: #childchild1.
	childchild2 := ToElement new addStamp: #childchild2.
	elem styleSheet: styleSheet.
	elem addChild: child.
	child addChild: childchild1.
	child addChild: childchild2.
	space deferAndSettle: [
		space root addChild: elem ].

	" default button rule "
	styleSheet
		select: (#child asStampSelector withParent: #elem asStampSelector)
		style: [ :sr |
			sr
				write: (styleSheet property: #background)
				with: [ :e | Color red ] ].

	writers := theme applicableListenersFor: child.
	self assert: writers size equals: 1.

	skin := ToStyleSheetSkin new.
	skin skinEventListeners: writers.
	space deferAndSettle: [
		child defaultSkin: skin.
		child skinManager installNewSkinIn: child ].
	self assert: child background paint isColorPaint.
	self assert: child background paint color equals: Color red
]

{ #category : #'tests - style sheet style' }
ToStyleSheetApplicationTest >> testStyleSheetStyleWithoutSubRules3 [

	| elem child childchild1 childchild2 skin writers |

	elem := ToElement new addAllStamps: #( elem #red ).
	child := ToElement new addStamp: #child.
	childchild1 := ToElement new addStamp: #childchild1.
	childchild2 := ToElement new addStamp: #childchild2.
	elem styleSheet: styleSheet.
	elem addChild: child.
	child addChild: childchild1.
	child addChild: childchild2.
	space deferAndSettle: [
		space root addChild: elem ].

	" default button rule "
	styleSheet
		select:
			(#child asStampSelector withParent:
				 ((#( #elem #red ) asStampSelector
					   withChild: #childchild1 asStampSelector
					   atDepth: 2) withChild: #childchild2 asStampSelector atDepth: 2))
		style: [ :sr |
			sr
				write: (styleSheet property: #background)
				with: [ :e | Color red ] ].

	writers := theme applicableListenersFor: child.
	self assert: writers size equals: 1.

	skin := ToStyleSheetSkin new.
	skin skinEventListeners: writers.
	space deferAndSettle: [
		child defaultSkin: skin.
		child skinManager installNewSkinIn: child ].
	self assert: child background paint isColorPaint.
	self assert: child background paint color equals: Color red
]

{ #category : #'tests - style sheet style' }
ToStyleSheetApplicationTest >> testStyleSheetStyleWithoutSubRules4 [

	| elem child childchild1 childchild2 writers skin |

	elem := ToElement new addAllStamps: #( #elem #red ).
	child := ToElement new addStamp: #child.
	childchild1 := ToElement new addStamp: #childchild1.
	childchild2 := ToElement new addStamp: #childchild2.
	elem styleSheet: styleSheet.
	elem addChild: child.
	child addChild: childchild1.
	child addChild: childchild2.
	space deferAndSettle: [
		space root addChild: elem ].

	styleSheet
		select:
			(#child asStampSelector withParent:
				 ((#( #elem #red ) asStampSelector
					   withChild: #childchild1 asStampSelector
					   atDepth: 2) withChild: #childchild2 asStampSelector atDepth: 2))
		style: [ :sr |
			sr
				when: ToInstallSkinEvent
				write: (styleSheet property: #background)
				with: [ :e | Color red ] ].
	styleSheet script
		select: (#child asStampSelector withParent:
				 ((#( #elem #blue ) asStampSelector
					   withChild: #childchild1 asStampSelector
					   atDepth: 2) withChild: #childchild2 asStampSelector atDepth: 2))
		style: [ :sr |
			sr
				when: ToInstallSkinEvent
				write: (styleSheet property: #background)
				with: [ :e | Color blue ] ].

	writers := theme applicableListenersFor: child.
	self assert: writers size equals: 1.

	skin := ToStyleSheetSkin new.
	skin skinEventListeners: writers.
	space deferAndSettle: [
		child defaultSkin: skin.
		child skinManager installNewSkinIn: child ].
	self assert: child background paint isColorPaint.
	self assert: child background paint color equals: Color red.

	space deferAndSettle: [
		elem addAllStamps: #( #elem #blue ).
		elem removeStamp: #red ].
	writers := theme applicableListenersFor: child.
	self assert: writers size equals: 1.

	skin := ToStyleSheetSkin new.
	skin skinEventListeners: writers.
	space deferAndSettle: [
		child defaultSkin: skin.
		child skinManager installNewSkinIn: child ].
	self assert: child background paint isColorPaint.
	self assert: child background paint color equals: Color blue
]
