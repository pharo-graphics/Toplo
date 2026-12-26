Class {
	#name : #ToWidgetGalleryTest,
	#superclass : #BlSpaceTestCase,
	#instVars : [
		'gallery',
		'previousTheme'
	],
	#category : #'Toplo-Examples-SandBox'
}

{ #category : #running }
ToWidgetGalleryTest >> setUp [

	previousTheme := Toplo lastInstalledTheme.
	super setUp.
	gallery := ToWidgetGallery new.
	space deferAndSettle: [
		space extent: 1000 @ 750.
		space root addChild: gallery ]
]

{ #category : #running }
ToWidgetGalleryTest >> tearDown [

	super tearDown.
	Toplo lastInstalledTheme: previousTheme
]

{ #category : #tests }
ToWidgetGalleryTest >> testAllPagesAreRenderedWithAllThemes [

	self timeLimit: 60 seconds.
	gallery availableThemeClasses do: [ :theme |
		space deferAndSettle: [ gallery themeClass: theme ].
		gallery catalog pageNames do: [ :page |
			space deferAndSettle: [ gallery showPage: page ].
			self denyEmpty: (gallery widgetsOfPage: page).
			(gallery widgetsOfPage: page) do: [ :each | self assert: each isAttachedToSceneGraph ] ] ]
]

{ #category : #tests }
ToWidgetGalleryTest >> testArrowDownOnTheLastPageKeepsAPageSelected [

	space deferAndSettle: [ gallery showPage: gallery catalog pageNames last ].
	gallery pageList eventSimulator keyPress: KeyboardKey down.
	space settle.
	self assert: (gallery catalog pageNames includes: gallery selectedPageName)
]

{ #category : #tests }
ToWidgetGalleryTest >> testArrowKeysChangeThePageWithoutAClick [

	| pageNames |
	pageNames := gallery catalog pageNames.
	self assert: gallery selectedPageName equals: pageNames first.
	gallery pageList eventSimulator keyPress: KeyboardKey down.
	space settle.
	self assert: gallery selectedPageName equals: pageNames second.
	(gallery widgetsOfPage: pageNames second) do: [ :each | self assert: each isAttachedToSceneGraph ].
	gallery pageList eventSimulator keyPress: KeyboardKey up.
	space settle.
	self assert: gallery selectedPageName equals: pageNames first
]

{ #category : #tests }
ToWidgetGalleryTest >> testArrowUpOnTheFirstPageKeepsAPageSelected [

	gallery pageList eventSimulator keyPress: KeyboardKey up.
	space settle.
	self assert: (gallery catalog pageNames includes: gallery selectedPageName)
]

{ #category : #tests }
ToWidgetGalleryTest >> testAvailableThemeClassesIncludeAThemeSetByHand [

	| other |
	other := ToWidgetGallery new.
	self deny: (other availableThemeClasses includes: ToStyleSheetTheme).
	other themeClass: ToStyleSheetTheme.
	self assert: (other availableThemeClasses includes: ToStyleSheetTheme)
]

{ #category : #tests }
ToWidgetGalleryTest >> testDeselectingTheThemeKeepsIt [

	space deferAndSettle: [ gallery themeSelect selecter selectIndex: (gallery availableThemeClasses indexOf: ToBeeDarkTheme) ].
	space deferAndSettle: [ gallery themeSelect selecter deselectAll ].
	self assert: space toTheme class equals: ToBeeDarkTheme
]

{ #category : #tests }
ToWidgetGalleryTest >> testDisabledAppliesToShownAndLaterPages [

	space deferAndSettle: [ gallery showPage: 'button' ].
	gallery disabledCheckbox eventSimulator click.
	space settle.
	(gallery widgetsOfPage: 'button') do: [ :each | self assert: each isDisabled ].
	space deferAndSettle: [ gallery showPage: 'checkables' ].
	(gallery widgetsOfPage: 'checkables') do: [ :each | self assert: each isDisabled ].
	gallery disabledCheckbox eventSimulator click.
	space settle.
	(gallery widgetsOfPage: 'button') do: [ :each | self assert: each isEnabled ]
]

{ #category : #tests }
ToWidgetGalleryTest >> testHiddenPageGetsTheNewTheme [

	| before |
	space deferAndSettle: [ gallery themeClass: ToRawTheme ].
	space deferAndSettle: [ gallery showPage: 'button' ].
	before := (gallery widgetsOfPage: 'button') first.
	space deferAndSettle: [ gallery showPage: 'label' ].
	space deferAndSettle: [ gallery themeClass: ToRawDarkTheme ].
	space deferAndSettle: [ gallery showPage: 'button' ].
	self deny: (gallery widgetsOfPage: 'button') first identicalTo: before
]

{ #category : #tests }
ToWidgetGalleryTest >> testPageListHasTheFocusAfterAChangeOfTheme [

	self assert: gallery pageList isFocused.
	space deferAndSettle: [ gallery themeSelect selecter selectIndex: (gallery availableThemeClasses indexOf: ToBeeDarkTheme) ].
	self assert: gallery pageList isFocused
]

{ #category : #tests }
ToWidgetGalleryTest >> testReloadThemeInstallsANewInstanceOfTheSameTheme [

	| before |
	space deferAndSettle: [ gallery themeClass: ToBeeTheme ].
	before := space toTheme.
	space deferAndSettle: [ gallery reloadTheme ].
	self assert: space toTheme class equals: ToBeeTheme.
	self deny: space toTheme identicalTo: before
]

{ #category : #tests }
ToWidgetGalleryTest >> testSelectingAThemeInTheChooserInstallsIt [

	| themes |
	themes := gallery availableThemeClasses.
	space deferAndSettle: [ gallery themeSelect selecter selectIndex: (themes indexOf: ToBeeDarkTheme) ].
	self assert: space toTheme class equals: ToBeeDarkTheme.
	space deferAndSettle: [ gallery themeSelect selecter selectIndex: (themes indexOf: ToRawDarkTheme) ].
	self assert: space toTheme class equals: ToRawDarkTheme
]

{ #category : #tests }
ToWidgetGalleryTest >> testShowPageBuildsItsWidgets [

	self assertEmpty: (gallery widgetsOfPage: 'button').
	space deferAndSettle: [ gallery showPage: 'button' ].
	self assert: (gallery widgetsOfPage: 'button') size equals: (gallery catalog specimensOfPage: 'button') size.
	(gallery widgetsOfPage: 'button') do: [ :each | self assert: each isAttachedToSceneGraph ]
]

{ #category : #tests }
ToWidgetGalleryTest >> testThemeChooserHasAScrollbar [
	"There are more themes than visible rows, so without a scrollbar the last themes seem to be missing."

	| scrollbars |
	gallery themeSelect eventSimulator click.
	space settle.
	self assert: gallery themeSelect popupListElement isAttachedToSceneGraph.
	scrollbars := OrderedCollection new.
	gallery themeSelect popupListElement allChildrenBreadthFirstDo: [ :each |
		(each isKindOf: ToScrollbarElement) ifTrue: [ scrollbars add: each ] ].
	self assert: (scrollbars anySatisfy: [ :each | each isVisible and: [ each height > 0 ] ])
]

{ #category : #tests }
ToWidgetGalleryTest >> testThemeClassInstallsTheThemeInTheSpace [

	space deferAndSettle: [ gallery themeClass: ToBeeDarkTheme ].
	self assert: space toTheme class equals: ToBeeDarkTheme.
	space deferAndSettle: [ gallery themeClass: ToRawTheme ].
	self assert: space toTheme class equals: ToRawTheme
]

{ #category : #tests }
ToWidgetGalleryTest >> testThemeClassSetBeforeBeingInASpace [

	| other |
	other := ToWidgetGallery new.
	other themeClass: ToBeeDarkTheme.
	space deferAndSettle: [ space root addChild: other ].
	self assert: space toTheme class equals: ToBeeDarkTheme
]
