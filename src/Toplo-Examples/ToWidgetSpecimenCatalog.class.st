"
I define the widgets shown in a `ToWidgetGallery`. Each method with a `<specimen:>` pragma answers a new widget: the argument of the pragma is its label, and the protocol of the method is the page where it is shown.

## Examples

```
ToWidgetSpecimenCatalog instanceDefault
```

## Design Rationale

- Adding a widget to the test bed is writing one method: there is no list to maintain.
- The specimens are enabled: the gallery disables them all at once.

## Usage

1. `ToWidgetGallery>>initialize` creates me.
2. The gallery asks me for `pageNames`, then for `specimensOfPage:` when it builds a page.

To show other widgets, subclass me, add methods with a `<specimen:>` pragma, and give an instance to `ToWidgetGallery>>catalog:`. The inherited specimens are kept.
"
Class {
	#name : #ToWidgetSpecimenCatalog,
	#superclass : #Object,
	#category : #'Toplo-Examples-SandBox'
}

{ #category : #instances }
ToWidgetSpecimenCatalog class >> instanceDefault [

	<sampleInstance>
	^ self new
]

{ #category : #accordion }
ToWidgetSpecimenCatalog >> accordionBorderless [

	<specimen: 'Borderless'>
	^ self newAccordion
		  addStamp: #borderless;
		  yourself
]

{ #category : #accordion }
ToWidgetSpecimenCatalog >> accordionCollapsed [

	<specimen: 'Collapsed'>
	^ self newAccordion
]

{ #category : #accordion }
ToWidgetSpecimenCatalog >> accordionExpanded [

	<specimen: 'Expanded'>
	^ self newAccordion
		  expand;
		  yourself
]

{ #category : #accordion }
ToWidgetSpecimenCatalog >> accordionGhost [

	<specimen: 'Ghost'>
	^ self newAccordion
		  addStamp: #ghost;
		  yourself
]

{ #category : #private }
ToWidgetSpecimenCatalog >> addSampleItemsTo: aMenu [
	"One item of each kind, so that opening the menu shows all their skins."

	aMenu addItem: (ToMenuItem new
		 labelText: 'With icon';
		 icon: self newIcon;
		 yourself).
	aMenu addItem: (ToMenuItem new
		 labelText: 'Disabled';
		 disable;
		 yourself).
	aMenu addSeparator.
	aMenu addItem: (ToCheckMenuItem new
		 labelText: 'Check';
		 checked: true;
		 yourself).
	aMenu addItem: (ToRadioMenuItem new labelText: 'Radio').
	aMenu addItem: (ToMenu new
		 labelText: 'Submenu';
		 builder: [ :m | m addItem: (ToMenuItem new labelText: 'Nested') ];
		 yourself)
]

{ #category : #album }
ToWidgetSpecimenCatalog >> albumEditable [

	<specimen: 'Editable text'>
	^ self newAlbum
]

{ #category : #album }
ToWidgetSpecimenCatalog >> albumWithRowNumbers [

	<specimen: 'With row numbers'>
	^ self newAlbum
		  withRowNumbers;
		  yourself
]

{ #category : #badge }
ToWidgetSpecimenCatalog >> badgeLabelled [

	<specimen: 'Labelled badge'>
	^ self newButtonWithBadge: (ToLabelledBadge new
		   labelText: 'new';
		   yourself)
]

{ #category : #badge }
ToWidgetSpecimenCatalog >> badgeNumerical [

	<specimen: 'Numerical badge'>
	^ self newButtonWithBadge: (ToNumericalBadge new
		   incrementBy: 5;
		   yourself)
]

{ #category : #button }
ToWidgetSpecimenCatalog >> buttonDanger [

	<specimen: 'Danger'>
	^ self newButtonWithStamps: #( #danger )
]

{ #category : #button }
ToWidgetSpecimenCatalog >> buttonDashed [

	<specimen: 'Dashed'>
	^ self newButtonWithStamps: #( #dashed )
]

{ #category : #button }
ToWidgetSpecimenCatalog >> buttonDefault [

	<specimen: 'Default'>
	^ self newButtonWithStamps: #(  )
]

{ #category : #button }
ToWidgetSpecimenCatalog >> buttonIconOnly [

	<specimen: 'Icon only'>
	^ ToButton new
		  icon: self newIcon;
		  yourself
]

{ #category : #button }
ToWidgetSpecimenCatalog >> buttonLink [

	<specimen: 'Link'>
	^ self newButtonWithStamps: #( #link )
]

{ #category : #button }
ToWidgetSpecimenCatalog >> buttonPrimary [

	<specimen: 'Primary'>
	^ self newButtonWithStamps: #( #primary )
]

{ #category : #button }
ToWidgetSpecimenCatalog >> buttonPrimaryDanger [

	<specimen: 'Primary, danger'>
	^ self newButtonWithStamps: #( #primary #danger )
]

{ #category : #button }
ToWidgetSpecimenCatalog >> buttonText [

	<specimen: 'Text'>
	^ self newButtonWithStamps: #( #text )
]

{ #category : #button }
ToWidgetSpecimenCatalog >> buttonWithIcon [

	<specimen: 'Icon and label'>
	^ ToButton new
		  labelText: 'Delete';
		  icon: self newIcon;
		  yourself
]

{ #category : #checkables }
ToWidgetSpecimenCatalog >> checkboxChecked [

	<specimen: 'Checkbox, checked'>
	^ ToCheckbox new
		  labelText: 'Checkbox';
		  checked: true;
		  yourself
]

{ #category : #checkables }
ToWidgetSpecimenCatalog >> checkboxIndeterminate [

	<specimen: 'Checkbox, indeterminate'>
	^ ToCheckbox new
		  labelText: 'Checkbox';
		  allowIndeterminate: true;
		  checked: #indeterminate;
		  yourself
]

{ #category : #checkables }
ToWidgetSpecimenCatalog >> checkboxUnchecked [

	<specimen: 'Checkbox'>
	^ ToCheckbox new labelText: 'Checkbox'
]

{ #category : #'circular menu' }
ToWidgetSpecimenCatalog >> circularMenu [

	<specimen: 'Circular menu'>
	| menu |
	menu := ToCircularMenuList new.
	#( 'Cut' 'Copy' 'Paste' ) do: [ :each | menu addItem: (ToMenuItem new labelText: each) ].
	menu extent: 200 @ 200.
	^ menu
]

{ #category : #'context menu' }
ToWidgetSpecimenCatalog >> contextMenu [

	<specimen: 'Right click me'>
	^ ToButton new
		  labelText: 'Right click me';
		  contextMenuBuilder: [ :menu :request | self addSampleItemsTo: menu ];
		  yourself
]

{ #category : #diff }
ToWidgetSpecimenCatalog >> diff [

	<specimen: 'Diff'>
	| diff |
	diff := ToDiffElement new.
	diff from: (String cr join: #( 'hello world' 'same line' )) to: (String cr join: #( 'hello moon' 'same line' )).
	diff hMatchParent.
	diff height: 100.
	^ diff
]

{ #category : #empty }
ToWidgetSpecimenCatalog >> emptyBox [

	<specimen: 'Empty box'>
	^ ToEmpty box fitContent
]

{ #category : #empty }
ToWidgetSpecimenCatalog >> emptyWaiting [

	<specimen: 'Waiting'>
	^ ToEmpty waiting fitContent
]

{ #category : #image }
ToWidgetSpecimenCatalog >> iconSvg [

	<specimen: 'Icon'>
	^ (ToIcon innerImage: (ToMaterialDesignIconProvider innerImageNamed: 'outlined_delete'))
		  extent: 32 @ 32;
		  yourself
]

{ #category : #image }
ToWidgetSpecimenCatalog >> imageSvg [

	<specimen: 'SVG image'>
	^ self newIcon
]

{ #category : #window }
ToWidgetSpecimenCatalog >> innerWindow [
	"The container gives the window a place to be moved and resized."

	<specimen: 'Inner window'>
	| window |
	window := ToInnerWindow new.
	window title: 'Inner window'.
	window extent: 300 @ 150.
	window position: 10 @ 10.
	window pane addChild: (ToLabel text: 'Contents').
	^ ToElement new
		  layout: BlBasicLayout new;
		  extent: 400 @ 250;
		  addChild: window;
		  yourself
]

{ #category : #label }
ToWidgetSpecimenCatalog >> labelDanger [

	<specimen: 'Label, danger'>
	^ self newLabelWithStamp: #danger
]

{ #category : #label }
ToWidgetSpecimenCatalog >> labelHeading1 [

	<specimen: 'Heading H1'>
	^ self newLabelWithStamp: #H1
]

{ #category : #label }
ToWidgetSpecimenCatalog >> labelHeading2 [

	<specimen: 'Heading H2'>
	^ self newLabelWithStamp: #H2
]

{ #category : #label }
ToWidgetSpecimenCatalog >> labelHeading3 [

	<specimen: 'Heading H3'>
	^ self newLabelWithStamp: #H3
]

{ #category : #label }
ToWidgetSpecimenCatalog >> labelHeading4 [

	<specimen: 'Heading H4'>
	^ self newLabelWithStamp: #H4
]

{ #category : #label }
ToWidgetSpecimenCatalog >> labelHeading5 [

	<specimen: 'Heading H5'>
	^ self newLabelWithStamp: #H5
]

{ #category : #label }
ToWidgetSpecimenCatalog >> labelPlain [

	<specimen: 'Label'>
	^ ToLabel text: 'Hello world'
]

{ #category : #label }
ToWidgetSpecimenCatalog >> labelSecondary [

	<specimen: 'Label, secondary'>
	^ self newLabelWithStamp: #secondary
]

{ #category : #label }
ToWidgetSpecimenCatalog >> labelSelectable [

	<specimen: 'Selectable label'>
	^ ToSelectableLabel new
		  text: 'Select me';
		  yourself
]

{ #category : #label }
ToWidgetSpecimenCatalog >> labelSuccess [

	<specimen: 'Label, success'>
	^ self newLabelWithStamp: #success
]

{ #category : #label }
ToWidgetSpecimenCatalog >> labelWarning [

	<specimen: 'Label, warning'>
	^ self newLabelWithStamp: #warning
]

{ #category : #'labeled icon' }
ToWidgetSpecimenCatalog >> labeledIcon [

	<specimen: 'Labeled icon'>
	^ ToLabeledIcon new
		  label: (ToLabel text: 'Labeled icon');
		  icon: self newIcon;
		  yourself
]

{ #category : #list }
ToWidgetSpecimenCatalog >> listCheckable [

	<specimen: 'Checkable list'>
	| list |
	list := ToCheckableListElement new.
	self sampleNames do: [ :each | list addItem: (ToCheckbox new labelText: each) ].
	list hMatchParent.
	list height: 130.
	^ list
]

{ #category : #list }
ToWidgetSpecimenCatalog >> listSingleSelection [

	<specimen: 'List'>
	^ self newListFrom: ToListElement new
]

{ #category : #menu }
ToWidgetSpecimenCatalog >> menuBar [

	<specimen: 'Menu bar'>
	^ ToMenuPane new
		  hMatchParent;
		  addItem: (self newMenuLabelled: 'File');
		  addItem: (self newMenuLabelled: 'Edit');
		  addItem: (ToMenuItem new labelText: 'Help');
		  yourself
]

{ #category : #menu }
ToWidgetSpecimenCatalog >> menuVertical [

	<specimen: 'Vertical menu'>
	^ ToMenuPane new
		  vertical: true;
		  fitContent;
		  addItem: (self newMenuLabelled: 'File');
		  addItem: (self newMenuLabelled: 'Edit');
		  addItem: (ToMenuItem new labelText: 'Help');
		  yourself
]

{ #category : #private }
ToWidgetSpecimenCatalog >> newAccordion [

	^ ToAccordionElement new
		  headerBuilder: [ :header | header addChild: (ToLabel text: 'Header') ];
		  bodyBuilder: [ :body |
			  body
				  addChild: (ToLabel text: 'Body');
				  hMatchParent;
				  height: 60 ];
		  hMatchParent;
		  vFitContent;
		  yourself
]

{ #category : #private }
ToWidgetSpecimenCatalog >> newAlbum [

	^ ToAlbum new
		  text: (String cr join: (self sampleNames collect: [ :each | 'A line about ' , each ])) asRopedText;
		  hMatchParent;
		  height: 120;
		  yourself
]

{ #category : #private }
ToWidgetSpecimenCatalog >> newButtonWithBadge: aBadge [

	| button |
	button := ToButton new labelText: 'Inbox'.
	aBadge attachToElement: button.
	^ button
]

{ #category : #private }
ToWidgetSpecimenCatalog >> newButtonWithStamps: aCollection [

	| button |
	button := ToButton new labelText: 'Button'.
	aCollection do: [ :each | button addStamp: each ].
	^ button
]

{ #category : #private }
ToWidgetSpecimenCatalog >> newCheckableGroupPaneOf: aClass [

	| group pane |
	group := ToCheckableGroup new.
	(self sampleNames first: 3) do: [ :each | group register: (aClass new labelText: each) ].
	group registeredCheckables first checked: true.
	pane := ToPane horizontal fitContent.
	pane layout cellSpacing: 8.
	pane addChildren: group registeredCheckables.
	^ pane
]

{ #category : #private }
ToWidgetSpecimenCatalog >> newColumns [

	^ {
		  (ToTableColumn new
			   title: 'Name';
			   key: 'name';
			   dataIndex: [ :item | item ];
			   minWidth: 50;
			   yourself).
		  (ToTableColumn new
			   title: 'Size';
			   key: 'size';
			   dataIndex: [ :item | item size ];
			   minWidth: 50;
			   yourself) }
]

{ #category : #private }
ToWidgetSpecimenCatalog >> newIcon [

	^ (ToImage inner: (ToMaterialDesignIconProvider innerImageNamed: 'outlined_delete'))
		  extent: 18 @ 18;
		  yourself
]

{ #category : #private }
ToWidgetSpecimenCatalog >> newLabelWithStamp: aSymbol [

	^ (ToLabel text: 'Hello world')
		  addStamp: aSymbol;
		  yourself
]

{ #category : #private }
ToWidgetSpecimenCatalog >> newListFrom: aList [

	aList nodeBuilder: [ :node :item :holder | node addChild: (ToLabel text: item asString) ].
	aList dataAccessor addAll: self sampleNames.
	aList selecter selectIndex: 2.
	aList hMatchParent.
	aList height: 130.
	^ aList
]

{ #category : #private }
ToWidgetSpecimenCatalog >> newLongList [

	| list |
	list := ToListElement new.
	list nodeBuilder: [ :node :item :holder |
		node fitContent.
		node addChild: (ToLabel text: 'Item ' , item asString) ].
	list dataAccessor addAll: (1 to: 50).
	list useScrollbar: true.
	^ list
]

{ #category : #private }
ToWidgetSpecimenCatalog >> newMenuLabelled: aString [

	| menu |
	menu := ToMenu new labelText: aString.
	menu builder: [ :m | self addSampleItemsTo: m ].
	^ menu
]

{ #category : #private }
ToWidgetSpecimenCatalog >> newSelectFrom: aSelect [

	aSelect placeholderString: 'Select a state'.
	aSelect popupListElement dataAccessor addAll: self sampleNames.
	aSelect width: 300.
	^ aSelect
]

{ #category : #private }
ToWidgetSpecimenCatalog >> newTabPane [

	| pane |
	pane := ToTabPaneElement new
		        vertical: true;
		        yourself.
	pane isFlowable: false.
	pane itemBuilder: [ :button :label |
		button
			labelText: label;
			paneBuilder: [ :body | body addChild: (ToLabel text: 'Body of ' , label) ] ].
	#( 'Daily' 'Weekly' 'Monthly' ) do: [ :each | pane addTabItemData: each ].
	pane items first checked: true.
	pane hMatchParent.
	pane height: 140.
	^ pane
]

{ #category : #private }
ToWidgetSpecimenCatalog >> newVisiblePaneNamed: aString [
	"A pane has the color of the page and no border: I give it the ones of a container, each time a theme is installed."

	| pane |
	pane := ToPane vertical.
	pane matchParent.
	pane padding: (BlInsets all: 8).
	pane addChild: (ToLabel text: aString).
	pane addEventHandlerOn: ToInstallSkinEvent do: [ :event |
		pane background: (pane valueOfTokenNamed: #'color-bg-container').
		pane border: (BlBorder paint: (pane valueOfTokenNamed: #'color-border') width: 1) ].
	^ pane
]

{ #category : #accessing }
ToWidgetSpecimenCatalog >> pageNames [

	^ (self specimens collect: [ :each | each pageName ] as: Set) asArray sorted
]

{ #category : #pane }
ToWidgetSpecimenCatalog >> paneWithDivider [

	<specimen: 'Pane with divider'>
	| pane |
	pane := ToPane horizontal.
	pane hMatchParent.
	pane height: 80.
	#( 'Left' 'Right' ) do: [ :each | pane addChild: (self newVisiblePaneNamed: each) ].
	pane addDividers.
	^ pane
]

{ #category : #progress }
ToWidgetSpecimenCatalog >> progressBar [

	<specimen: 'Progress bar'>
	^ ToProgressBar new
		  extent: 250 @ 24;
		  label: (ToLabel text: '75%');
		  valueInPercentage: 0.75;
		  yourself
]

{ #category : #progress }
ToWidgetSpecimenCatalog >> progressCircle [
	"ToProgressCircle>>resizeProgressBar reads the two progressCircle... tokens, that only ToProgressCircleSkin adds.
	Without them here, the themes using another skin (Bee) raise an error that stops the pulse loop of the host."

	<specimen: 'Progress circle'>
	^ ToProgressCircle new
		  addTokenNamed: #progressCircleRemainingBarBackground withValue: Color veryLightGray;
		  addTokenNamed: #progressCircleProgressBarBackground withValue: ToTheme defaultColorPrimary;
		  extent: 100 @ 100;
		  label: (ToLabel text: '75%');
		  valueInPercentage: 0.75;
		  yourself
]

{ #category : #checkables }
ToWidgetSpecimenCatalog >> radioButtonGroup [

	<specimen: 'Radio buttons'>
	^ self newCheckableGroupPaneOf: ToRadioButton
]

{ #category : #private }
ToWidgetSpecimenCatalog >> sampleNames [

	^ #( 'Alabama' 'Alaska' 'Arizona' 'Arkansas' 'California' 'Colorado' )
]

{ #category : #scrollbar }
ToWidgetSpecimenCatalog >> scrollbarOfHorizontalList [

	<specimen: 'Horizontal list'>
	| list |
	list := self newLongList.
	list beHorizontal.
	list hMatchParent.
	list height: 60.
	^ list
]

{ #category : #scrollbar }
ToWidgetSpecimenCatalog >> scrollbarOfList [

	<specimen: 'List'>
	| list |
	list := self newLongList.
	list hMatchParent.
	list height: 130.
	^ list
]

{ #category : #scrollbar }
ToWidgetSpecimenCatalog >> scrollbarOfTable [

	<specimen: 'Table'>
	| table |
	table := ToTableElement new.
	table columns: self newColumns.
	table dataAccessor addAll: ((1 to: 50) collect: [ :each | 'Row ' , each asString ]).
	table useScrollbar: true.
	table hMatchParent.
	table height: 160.
	^ table
]

{ #category : #scrollbar }
ToWidgetSpecimenCatalog >> scrollbarOfText [

	<specimen: 'Text'>
	^ ToAlbum new
		  text: (String cr join: ((1 to: 50) collect: [ :each | 'Line ' , each asString ])) asRopedText;
		  useScrollbar: true;
		  hMatchParent;
		  height: 120;
		  yourself
]

{ #category : #segmented }
ToWidgetSpecimenCatalog >> segmentedLabels [

	<specimen: 'Segmented'>
	| segmented |
	segmented := ToSegmentedListElement new.
	segmented beHorizontal.
	segmented fitContent.
	#( 'Daily' 'Weekly' 'Monthly' ) do: [ :each | segmented addItem: (ToToggleButton new labelText: each) ].
	segmented selecter selectIndex: 1.
	^ segmented
]

{ #category : #select }
ToWidgetSpecimenCatalog >> selectMultiple [

	<specimen: 'Multiple select'>
	| select |
	select := self newSelectFrom: ToMultiSelectElement new.
	select header nodeBuilder: [ :node :item :holder | item ifNotNil: [ node labelText: item ] ].
	^ select
]

{ #category : #select }
ToWidgetSpecimenCatalog >> selectSingle [

	<specimen: 'Single select'>
	^ self newSelectFrom: ToSingleSelectElement new
]

{ #category : #slider }
ToWidgetSpecimenCatalog >> sliderHorizontal [

	<specimen: 'Horizontal slider'>
	^ ToBasicHorizontalSlider new
]

{ #category : #slider }
ToWidgetSpecimenCatalog >> sliderVertical [

	<specimen: 'Vertical slider'>
	^ ToBasicVerticalSlider new
]

{ #category : #private }
ToWidgetSpecimenCatalog >> specimenForMethod: aMethod [
	"The protocol of the method gives the page of the specimen."

	^ ToWidgetSpecimen new
		  catalog: self;
		  selector: aMethod selector;
		  label: (aMethod pragmaAt: #specimen:) arguments first;
		  pageName: aMethod protocolName asString;
		  yourself
]

{ #category : #accessing }
ToWidgetSpecimenCatalog >> specimens [
	"Answer a specimen for each of my methods (inherited ones included) with a <specimen:> pragma."

	| methods |
	methods := (self class allSelectors collect: [ :each | self class lookupSelector: each ]) select: [ :each |
		           each hasPragmaNamed: #specimen: ].
	^ (methods asArray collect: [ :each | self specimenForMethod: each ]) sorted: [ :a :b |
		  a pageName = b pageName
			  ifTrue: [ a label <= b label ]
			  ifFalse: [ a pageName <= b pageName ] ]
]

{ #category : #accessing }
ToWidgetSpecimenCatalog >> specimensOfPage: aString [

	^ self specimens select: [ :each | each pageName = aString ]
]

{ #category : #'switch button' }
ToWidgetSpecimenCatalog >> switchOff [

	<specimen: 'Off'>
	^ ToSwitchButton new labelText: 'Switch'
]

{ #category : #'switch button' }
ToWidgetSpecimenCatalog >> switchOn [

	<specimen: 'On'>
	^ ToSwitchButton new
		  labelText: 'Switch';
		  checked: true;
		  yourself
]

{ #category : #tabPane }
ToWidgetSpecimenCatalog >> tabPaneLeft [

	<specimen: 'Header on the left'>
	^ self newTabPane
		  horizontal: true;
		  yourself
]

{ #category : #tabPane }
ToWidgetSpecimenCatalog >> tabPaneTop [

	<specimen: 'Header at the top'>
	^ self newTabPane
]

{ #category : #table }
ToWidgetSpecimenCatalog >> table [

	<specimen: 'Table'>
	| table |
	table := ToTableElement new.
	table columns: self newColumns.
	table dataAccessor addAll: self sampleNames.
	table hMatchParent.
	table height: 160.
	^ table
]

{ #category : #tag }
ToWidgetSpecimenCatalog >> tag [

	<specimen: 'Tag'>
	^ ToTagElement new
		  labelText: 'Tag';
		  yourself
]

{ #category : #tag }
ToWidgetSpecimenCatalog >> tagRemovable [

	<specimen: 'Removable tag'>
	^ ToTagElement new
		  labelText: 'Tag';
		  removable: true;
		  yourself
]

{ #category : #'text field' }
ToWidgetSpecimenCatalog >> textField [

	<specimen: 'Text field'>
	^ ToTextField new
		  text: 'Some text' asRopedText;
		  width: 250;
		  yourself
]

{ #category : #'text field' }
ToWidgetSpecimenCatalog >> textFieldPlaceholder [

	<specimen: 'Placeholder'>
	^ ToTextField new
		  placeholderBuilder: [ :placeholder :field | placeholder addChild: (ToLabel text: 'Type here') ];
		  showPlaceholder;
		  width: 250;
		  yourself
]

{ #category : #'toggle button' }
ToWidgetSpecimenCatalog >> toggleButtonGroup [

	<specimen: 'Toggle buttons'>
	^ self newCheckableGroupPaneOf: ToToggleButton
]

{ #category : #tooltip }
ToWidgetSpecimenCatalog >> tooltip [

	<specimen: 'Hover me'>
	^ ToButton new
		  labelText: 'Hover me';
		  tooltipString: 'A tooltip';
		  yourself
]

{ #category : #tree }
ToWidgetSpecimenCatalog >> tree [

	<specimen: 'Tree'>
	| tree |
	tree := ToTreeElement new.
	tree nodeManager childrenGetter: [ :item |
		item = 1
			ifTrue: [ {  } ]
			ifFalse: [ 1 to: item - 1 ] ].
	tree dataAccessor addAll: (1 to: 5).
	tree hMatchParent.
	tree height: 130.
	^ tree
]

{ #category : #table }
ToWidgetSpecimenCatalog >> treeTable [

	<specimen: 'Tree table'>
	| table |
	table := ToTreeTableElement new.
	table nodeManager childrenGetter: [ :item |
		item size > 7
			ifTrue: [ { (item first: 3) } ]
			ifFalse: [ {  } ] ].
	table columns: self newColumns.
	table dataAccessor addAll: self sampleNames.
	table hMatchParent.
	table height: 160.
	^ table
]

{ #category : #triplet }
ToWidgetSpecimenCatalog >> triplet [

	<specimen: 'Triplet'>
	^ ToTripletElement new
		  startElement: self newIcon;
		  middleElement: (ToLabel text: 'Middle');
		  endElement: self newIcon;
		  yourself
]
