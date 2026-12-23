Class {
	#name : #ToWidgetSpecimenCatalogTest,
	#superclass : #TestCase,
	#category : #'Toplo-Examples-SandBox'
}

{ #category : #tests }
ToWidgetSpecimenCatalogTest >> testLabelsAreUniqueInAPage [

	| catalog |
	catalog := ToWidgetSpecimenCatalog new.
	catalog pageNames do: [ :page |
		| labels |
		labels := (catalog specimensOfPage: page) collect: [ :each | each label ].
		self assert: labels asSet size equals: labels size ]
]

{ #category : #tests }
ToWidgetSpecimenCatalogTest >> testNewElementAnswersANewWidgetEachTime [

	ToWidgetSpecimenCatalog new specimens do: [ :each |
		self assert: (each newElement isKindOf: BlElement).
		self deny: each newElement identicalTo: each newElement ]
]

{ #category : #tests }
ToWidgetSpecimenCatalogTest >> testPagesPartitionTheSpecimens [

	| catalog |
	catalog := ToWidgetSpecimenCatalog new.
	self assert: (catalog pageNames includes: 'button').
	self deny: (catalog pageNames includes: 'private').
	self
		assert: (catalog pageNames inject: 0 into: [ :sum :each | sum + (catalog specimensOfPage: each) size ])
		equals: catalog specimens size
]

{ #category : #tests }
ToWidgetSpecimenCatalogTest >> testPanesOfTheDividerExampleHaveABorderAndAPadding [

	| previousTheme space pane sides |
	previousTheme := Toplo lastInstalledTheme.
	space := BlSpace new.
	space host: BlHeadlessHost default.
	pane := ToWidgetSpecimenCatalog new paneWithDivider.
	[
		space show.
		space deferAndSettle: [
			space toTheme: ToRawTheme new.
			space root addChild: pane ].
		sides := pane children asArray select: [ :each | each isKindOf: ToPane ].
		self assert: sides size equals: 2.
		sides do: [ :each |
			self assert: each border width > 0.
			self assert: each padding left > 0 ] ] ensure: [
			space close.
			Toplo lastInstalledTheme: previousTheme ]
]

{ #category : #tests }
ToWidgetSpecimenCatalogTest >> testSpecimenPageIsTheMethodProtocol [

	| specimen |
	specimen := ToWidgetSpecimenCatalog new specimens detect: [ :each | each selector = #buttonPrimary ].
	self assert: specimen pageName equals: 'button'.
	self assert: specimen label equals: 'Primary'
]
