"
I am a test bed to create and evaluate the skins of Toplo widgets. I show the widgets of a `ToWidgetSpecimenCatalog`, with one page per family of widgets: a list on the left selects the page shown on the right. My toolbar changes the theme, reloads it and disables all the widgets.

## Examples

```
ToWidgetGallery exampleDefault
```

## Design Rationale

- I install the theme in the whole space, not only in me, because popups, menus and tooltips are opened outside of me. Two themes cannot be compared in the same space: open two galleries.
- I show the class names of the themes, because several themes have the same label.
- The pages are selected in a list rather than in a tab pane, because the arrow keys change the selected item of a list but not the selected tab. The list takes the focus when I am opened and after a change of theme, so that the arrows work without a click.

## Usage

1. `ToWidgetGallery class>>openOnTheme:` opens me on a theme, including one that cannot be a default theme. I can also be added to any element.
2. While working on a theme, change its tokens, rules or skins, then press `Reload theme`: `reloadTheme` installs a new instance of the theme.
3. The up and down arrows change the page, and `showPage:` shows a page by its name.

## Implementation Notes

- A page is built when it is shown for the first time, and then kept until the theme changes: an element out of the space does not get the skins of the new theme, so `reloadTheme` forgets the hidden pages.
- After changing a specimen method, open a new gallery or reload the theme from another page.
- When the space is open, change me from its process, for example with `deferAndSettle:`.
"
Class {
	#name : #ToWidgetGallery,
	#superclass : #ToElement,
	#instVars : [
		'catalog',
		'themeClass',
		'disabledCheckbox',
		'widgetsByPage',
		'themeSelect',
		'pageList',
		'pageBody',
		'pages'
	],
	#category : #'Toplo-Examples-SandBox'
}

{ #category : #examples }
ToWidgetGallery class >> exampleDefault [
	"All the widgets, with the current default theme."

	<example>
	^ self instanceDefault openInSpace
]

{ #category : #instances }
ToWidgetGallery class >> instanceDefault [

	<sampleInstance>
	^ self new
]

{ #category : #'instance creation' }
ToWidgetGallery class >> openOnTheme: aThemeClass [
	"Open a gallery on a theme, including one that cannot be a default theme."

	| gallery space |
	gallery := self new.
	gallery themeClass: aThemeClass.
	space := BlSpace new.
	space title: 'Widget gallery'.
	space extent: 1000 @ 750.
	space root addChild: gallery.
	space show.
	^ gallery
]

{ #category : #accessing }
ToWidgetGallery >> availableThemeClasses [
	"The themes that can be default ones, plus mine when it was set by hand."

	| themes |
	themes := ToTheme allSubclasses select: [ :each | each canBeDefault ].
	themeClass ifNotNil: [ (themes includes: themeClass) ifFalse: [ themes := themes copyWith: themeClass ] ].
	^ themes asArray sorted: [ :a :b | a name <= b name ]
]

{ #category : #'private - building' }
ToWidgetGallery >> buildContents [

	self removeChildren.
	pages := Dictionary new.
	widgetsByPage := Dictionary new.
	self addChild: self newToolbar.
	self addChild: (ToPane horizontal
		 matchParent;
		 addChild: self newPageList;
		 addChild: (pageBody := ToPane vertical matchParent);
		 yourself).
	self showPage: catalog pageNames first
]

{ #category : #accessing }
ToWidgetGallery >> catalog [

	^ catalog
]

{ #category : #accessing }
ToWidgetGallery >> catalog: aCatalog [
	"Show the specimens of aCatalog instead of the current ones."

	catalog := aCatalog.
	self buildContents
]

{ #category : #accessing }
ToWidgetGallery >> disabledCheckbox [

	^ disabledCheckbox
]

{ #category : #private }
ToWidgetGallery >> displaySelectedPage [

	self selectedPageName ifNotNil: [ :pageName |
		| page |
		page := pages at: pageName ifAbsentPut: [ self newPageNamed: pageName ].
		page parent == pageBody ifFalse: [
			pageBody removeChildren.
			pageBody addChild: page ] ]
]

{ #category : #private }
ToWidgetGallery >> forgetHiddenPages [

	(pages keys reject: [ :each | (pages at: each) parent == pageBody ]) do: [ :each |
		pages removeKey: each.
		widgetsByPage removeKey: each ]
]

{ #category : #initialization }
ToWidgetGallery >> initialize [

	super initialize.
	catalog := ToWidgetSpecimenCatalog new.
	self layout: BlLinearLayout vertical.
	self matchParent.
	self addEventHandlerOn: BlElementAddedToSceneGraphEvent do: [ :event |
		themeClass ifNotNil: [ self reloadTheme ].
		pageList requestFocus ].
	self buildContents
]

{ #category : #'private - building' }
ToWidgetGallery >> newPageList [

	pageList := ToListElement new.
	pageList primarySelectionMode beSingleSelection.
	pageList useScrollbar: true.
	pageList width: 160.
	pageList vMatchParent.
	pageList nodeBuilder: [ :node :pageName :holder | node addChild: (ToLabel text: pageName) ].
	pageList dataAccessor addAll: catalog pageNames.
	pageList addEventHandlerOn: ToListPrimarySelectionChangedEvent do: [ :event | self displaySelectedPage ].
	^ pageList
]

{ #category : #'private - building' }
ToWidgetGallery >> newPageNamed: aString [

	| rows specimens widgets |
	specimens := catalog specimensOfPage: aString.
	widgets := specimens collect: [ :each | each newElement ].
	widgetsByPage at: aString put: widgets.
	disabledCheckbox isChecked ifTrue: [ widgets do: [ :each | each disabled: true ] ].
	rows := ToPane vertical.
	rows hMatchParent.
	rows vFitContent.
	rows padding: (BlInsets all: 16).
	rows layout cellSpacing: 20.
	specimens with: widgets do: [ :specimen :widget | rows addChild: (self newRowFor: specimen showing: widget) ].
	^ ToScrollableElement new
		  matchParent;
		  addChild: rows;
		  yourself
]

{ #category : #'private - building' }
ToWidgetGallery >> newRowFor: aSpecimen showing: anElement [

	| row label |
	label := ToLabel text: aSpecimen label.
	label width: 180.
	row := ToPane horizontal.
	row hMatchParent.
	row vFitContent.
	row layout cellSpacing: 12.
	row addChild: label.
	row addChild: anElement.
	^ row
]

{ #category : #'private - building' }
ToWidgetGallery >> newThemeSelect [

	themeSelect := ToSingleSelectElement new.
	themeSelect placeholderString: 'Select a theme'.
	themeSelect width: 250.
	themeSelect dataViewBuilder: [ :view :aClass | view addChild: (ToLabel text: aClass name) ].
	themeSelect popupListElement nodeBuilder: [ :node :aClass :holder | node addChild: (ToLabel text: aClass name) ].
	themeSelect popupListElement useScrollbar: true.
	themeSelect popupListElement dataAccessor addAll: self availableThemeClasses.
	themeSelect
		addEventHandlerOn: ToSelectChangedEvent
		do: [ :event | event selectedData ifNotNil: [ :selected | self themeClass: selected ] ].
	^ themeSelect
]

{ #category : #'private - building' }
ToWidgetGallery >> newToolbar [

	| toolbar |
	toolbar := ToPane horizontal.
	toolbar hMatchParent.
	toolbar vFitContent.
	toolbar padding: (BlInsets all: 8).
	toolbar layout cellSpacing: 12.
	toolbar layout alignCenterLeft.
	toolbar
		addEventHandlerOn: ToInstallSkinEvent
		do: [ :event | toolbar background: (toolbar valueOfTokenNamed: #'color-bg-container') ].
	disabledCheckbox := ToCheckbox new labelText: 'Disabled'.
	disabledCheckbox checkAction: [ :event | self widgetsDisabled: event target isChecked ].
	toolbar addChild: self newThemeSelect.
	toolbar addChild: (ToButton new
		 labelText: 'Reload theme';
		 clickAction: [ self reloadTheme ];
		 yourself).
	toolbar addChild: disabledCheckbox.
	^ toolbar
]

{ #category : #accessing }
ToWidgetGallery >> pageList [

	^ pageList
]

{ #category : #actions }
ToWidgetGallery >> reloadTheme [
	"Install a new instance of the theme, so that the changes made to its tokens, rules and skins are taken into account.
	The theme is installed in the whole space because popups, menus and tooltips are opened outside of me."

	self space ifNotNil: [ :aSpace |
		self forgetHiddenPages.
		aSpace toTheme: (themeClass ifNil: [ aSpace toTheme class ]) new.
		pageList requestFocus ]
]

{ #category : #accessing }
ToWidgetGallery >> selectedPageName [
	"Answer nil when no page is selected."

	^ pageList selecter selectedIndexes ifEmpty: [ nil ] ifNotEmpty: [ :indexes | catalog pageNames at: indexes first ]
]

{ #category : #actions }
ToWidgetGallery >> showPage: aString [

	pageList selecter selectOnlyIndex: (catalog pageNames indexOf: aString)
]

{ #category : #accessing }
ToWidgetGallery >> themeClass [

	^ themeClass
]

{ #category : #accessing }
ToWidgetGallery >> themeClass: aClass [

	themeClass := aClass.
	self reloadTheme
]

{ #category : #accessing }
ToWidgetGallery >> themeSelect [

	^ themeSelect
]

{ #category : #actions }
ToWidgetGallery >> widgetsDisabled: aBoolean [

	widgetsByPage valuesDo: [ :widgets | widgets do: [ :each | each disabled: aBoolean ] ]
]

{ #category : #accessing }
ToWidgetGallery >> widgetsOfPage: aString [
	"The widgets of a page are built when the page is shown for the first time."

	^ widgetsByPage at: aString ifAbsent: [ #(  ) ]
]
