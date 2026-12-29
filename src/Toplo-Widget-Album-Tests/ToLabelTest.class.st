"
A ToLabelTest is a test class for testing the behavior of ToLabel
"
Class {
	#name : #ToLabelTest,
	#superclass : #ToParameterizedHostTest,
	#category : #'Toplo-Widget-Album-Tests-Label'
}

{ #category : #helpers }
ToLabelTest >> assert: aText wrappedIn: aWidth looksLike: aTextWithLineEnds [
	"A label that wraps looks like a label whose text has a line end wherever a line is cut."

	| wrappingLabel expectedLabel |
	wrappingLabel := ToLabel text: aText.
	wrappingLabel
		wrap: true;
		width: aWidth.
	expectedLabel := ToLabel text: aTextWithLineEnds.
	expectedLabel
		beMultiLine;
		width: aWidth.
	space deferAndSettle: [
		space root
			addChild: wrappingLabel;
			addChild: expectedLabel ].

	self assert: wrappingLabel height equals: expectedLabel height.
	self assert: wrappingLabel exportAsForm bits equals: expectedLabel exportAsForm bits
]

{ #category : #helpers }
ToLabelTest >> shownTextOf: aLabel [
	"A label of one line that is ellipsized draws another text than its own"

	^ aLabel innerElement paragraph text
]

{ #category : #tests }
ToLabelTest >> testBeMonoline [

	| label |
	label := ToLabel new.
	label text: 'A'.
	" monoline by default "
	self assert: (label innerElement isKindOf: ToLabelMonoLineInnerElement).
	label beMultiLine.
	self assert: (label innerElement isKindOf: ToLabelMultiLineInnerElement).
	label beMonoLine.
	self assert: (label innerElement isKindOf: ToLabelMonoLineInnerElement)
]

{ #category : #tests }
ToLabelTest >> testBeMultiline [

	| label |
	label := ToLabel new.
	label text: 'A'.
	label beMultiLine.
	self assert: (label innerElement isKindOf: ToLabelMultiLineInnerElement)
]

{ #category : #tests }
ToLabelTest >> testEllipsisLooksLikeTheLastCharacterShown [

	| text label |
	text := 'Italic then underlined' asRopedText.
	(text from: 1 to: 6) italic.
	(text from: 7 to: text size) underline.
	label := (ToLabel text: text)
		         ellipsized: true;
		         yourself.
	space deferAndSettle: [ space root addChild: label ].

	#( 1 30 100 ) do: [ :width |
		| shownText lastCharacterIndex |
		space deferAndSettle: [ label width: width ].
		shownText := self shownTextOf: label.
		lastCharacterIndex := shownText size - 3 max: 1.
		shownText size - 2 to: shownText size do: [ :index | self assert: (shownText attributesAt: index) equals: (label text attributesAt: lastCharacterIndex) ] ]
]

{ #category : #tests }
ToLabelTest >> testEllipsizedFitsContentWithinItsParent [

	| label parent |
	label := ToLabel text: 'A long label that cannot fit on one line in a narrow space'.
	label
		hMatchParent;
		ellipsized: true;
		hFitContent.
	parent := ToElement new
		          width: 150;
		          addChild: label;
		          yourself.
	space deferAndSettle: [ space root addChild: parent ].
	self assert: label width <= 150.
	self assert: ((self shownTextOf: label) asString endsWith: '...').

	space deferAndSettle: [ label ellipsized: false ].
	self assert: label width > 150
]

{ #category : #tests }
ToLabelTest >> testEllipsizedInNarrowSpace [

	| label |
	label := ToLabel text: 'A long label that cannot fit on one line in a narrow space'.
	label
		hMatchParent;
		ellipsized: true.
	space deferAndSettle: [
		space extent: 150 @ 300.
		space root addChild: label ].
	self assert: ((self shownTextOf: label) asString endsWith: '...').
	self assert: (label text asString beginsWith: ((self shownTextOf: label) asString allButLast: 3)).

	space deferAndSettle: [ space extent: 700 @ 300 ].
	self assert: (self shownTextOf: label) asString equals: label text asString.

	space deferAndSettle: [ space extent: 150 @ 300 ].
	self assert: ((self shownTextOf: label) asString endsWith: '...').

	space deferAndSettle: [ label ellipsized: false ].
	self assert: (self shownTextOf: label) asString equals: label text asString
]

{ #category : #tests }
ToLabelTest >> testEllipsizedInTheMaximumWidth [

	| label |
	label := ToLabel text: 'A long label'.
	label
		ellipsized: true;
		maxWidth: (self widthOf: 'A long').
	space deferAndSettle: [ space root addChild: label ].
	self assert: ((self shownTextOf: label) asString endsWith: '...')
]

{ #category : #tests }
ToLabelTest >> testEllipsizedKeepsMonoLineWhenDisabled [

	| label |
	label := ToLabel text: 'Some text'.
	label beMultiLine.
	label ellipsized: false.
	self assert: label isMultiLine.

	label ellipsized: true.
	self assert: label isMonoLine.
	self assert: label isEllipsized.

	label ellipsized: false.
	self assert: label isMonoLine.
	self deny: label isEllipsized
]

{ #category : #tests }
ToLabelTest >> testEllipsizedPreservedOnTextChange [

	| label |
	label := (ToLabel text: 'Short')
		         width: 100;
		         ellipsized: true;
		         yourself.
	space deferAndSettle: [ space root addChild: label ].
	self assert: (self shownTextOf: label) asString equals: 'Short'.

	space deferAndSettle: [ label text: 'A text that is too long' ].
	self assert: ((self shownTextOf: label) asString endsWith: '...')
]

{ #category : #tests }
ToLabelTest >> testEllipsizedShowsAsMuchTextAsFits [

	| text label labelWithOneMoreCharacter |
	text := 'A long label that cannot fit on one line in a narrow space'.
	label := (ToLabel text: text)
		         width: 150;
		         ellipsized: true;
		         yourself.
	space deferAndSettle: [ space root addChild: label ].
	self assert: label innerElement width <= 150.

	labelWithOneMoreCharacter := ToLabel text: (text first: (self shownTextOf: label) size - 2) , '...'.
	space deferAndSettle: [ space root addChild: labelWithOneMoreCharacter ].
	self assert: labelWithOneMoreCharacter width > 150
]

{ #category : #tests }
ToLabelTest >> testEllipsizedShowsWholeTextInItsExactWidth [
	"The insets give rounding errors: 58.0 + 6.6 - 6.6 is less than 58.0."

	| label |
	label := (ToLabel text: 'Some text')
		         padding: (BlInsets all: 3.3);
		         ellipsized: true;
		         yourself.
	space deferAndSettle: [ space root addChild: label ].

	space deferAndSettle: [ label width: label width ].
	self assert: (self shownTextOf: label) asString equals: 'Some text'
]

{ #category : #tests }
ToLabelTest >> testEllipsizedStartingWithATabStaysInItsWidth [

	| label |
	label := (ToLabel text: String tab , 'Some text')
		         width: 5;
		         ellipsized: true;
		         yourself.
	space deferAndSettle: [ space root addChild: label ].

	self assert: label innerElement width <= 5
]

{ #category : #tests }
ToLabelTest >> testEllipsizedTextWithSeveralLooks [
	"The last letter of the first part goes beyond the width of this part, so Bloc can find no room for the second part and not measure it."

	| text label |
	text := 'Stuff with a second part' asRopedText.
	(text from: 1 to: 5) italic.
	label := (ToLabel text: text)
		         ellipsized: true;
		         yourself.
	space deferAndSettle: [ space root addChild: label ].

	25 to: 35 do: [ :width |
		| labelWithShownText |
		space deferAndSettle: [ label width: width ].
		labelWithShownText := ToLabel text: (self shownTextOf: label) copy.
		space deferAndSettle: [ space root addChild: labelWithShownText ].
		self assert: label innerElement width equals: labelWithShownText width ]
]

{ #category : #tests }
ToLabelTest >> testEllipsizedTextWithWideCharacters [
	"Bloc cannot measure some of the texts that mix strings with and without wide characters."

	| text label labelWithShownText |
	text := ('Latin ' , (String with: (Character value: 16r4E2D) with: (Character value: 16r6587)) , ' and Latin again') asRopedText.
	(text from: 1 to: 6) foreground: Color red.
	(text from: 7 to: text size) foreground: Color blue.
	label := (ToLabel text: text)
		         width: 100;
		         ellipsized: true;
		         yourself.
	space deferAndSettle: [ space root addChild: label ].
	self assert: ((self shownTextOf: label) asString endsWith: '...').

	labelWithShownText := ToLabel text: (self shownTextOf: label) asString.
	space deferAndSettle: [ space root addChild: labelWithShownText ].
	self assert: label innerElement width equals: labelWithShownText width
]

{ #category : #tests }
ToLabelTest >> testEllipsizedWithoutRoomShowsTheDotsAlone [

	| label height |
	label := (ToLabel text: 'Some text')
		         ellipsized: true;
		         yourself.
	space deferAndSettle: [ space root addChild: label ].
	height := label height.

	space deferAndSettle: [ label width: 0 ].
	self assert: (self shownTextOf: label) asString equals: '...'.
	self assert: label height equals: height
]

{ #category : #tests }
ToLabelTest >> testFitContentLimitedPreservedWithoutEllipsisNorWrap [

	| label |
	label := ToLabel text: 'Some text'.
	label hFitContentLimited.
	label
		ellipsized: false;
		wrap: false.
	self assert: label isHFitContentLimited
]

{ #category : #tests }
ToLabelTest >> testKeepTheColorsOfTheText [
	"The skin only colors the characters that do not have a color of their own"

	| label text |
	text := 'red text' asRopedText.
	text attribute: (BlTextForegroundAttribute paint: Color red) from: 1 to: 3.
	label := ToLabel text: text.
	space deferAndSettle: [ space root addChild: label ].
	self assertCollection: (label text attributesAt: 1) includesAll: { (BlTextForegroundAttribute paint: Color red) }.
	self assertCollection: (label text attributesAt: 5) includesAll: { (BlTextForegroundDefaultAttribute paint: (label valueOfTokenNamed: #'color-text')) }.

	space deferAndSettle: [ label disable ].
	self assertCollection: (label text attributesAt: 1) includesAll: { (BlTextForegroundAttribute paint: Color red) }.
	self assertCollection: (label text attributesAt: 5) includesAll: { (BlTextForegroundDefaultAttribute paint: (label valueOfTokenNamed: #'color-text-disabled')) }
]

{ #category : #tests }
ToLabelTest >> testMonoLineEndsTheLimitOfTheWidth [

	| label |
	label := ToLabel text: 'Some text'.
	label wrap: true.
	label beMonoLine.
	self assert: label isHFitContent.
	self deny: label isHFitContentLimited
]

{ #category : #tests }
ToLabelTest >> testMonoLineShowsTabsAndLineDelimitersAsBlanks [

	| text label labelWithBlanks |
	text := String tab , 'a' , String cr , 'b' , String lf , 'c' , String crlf , 'd'.
	label := ToLabel text: text.
	labelWithBlanks := ToLabel text: ' a b c  d'.
	space deferAndSettle: [
		space root addChildren: {
			label.
			labelWithBlanks } ].

	self assert: label width equals: labelWithBlanks width.
	self assert: (self shownTextOf: label) asString equals: ' a b c  d'.
	self assert: label text asString equals: text
]

{ #category : #tests }
ToLabelTest >> testMultiLineDisablesEllipsis [

	| label |
	label := ToLabel text: 'Some text'.
	label ellipsized: true.
	label beMultiLine.
	self deny: label isEllipsized.
	self deny: label isHFitContentLimited.

	label ellipsized: true.
	label wrap: true.
	self deny: label isEllipsized
]

{ #category : #tests }
ToLabelTest >> testMultiLineTextWithAWordThatBlocCannotMeasure [
	"Bloc cannot measure some of the texts that mix strings with and without wide characters"

	| text label |
	text := 'Hello ab' asRopedText
		        append: (String with: (Character value: 16r20AC)) asRopedText;
		        append: ' world, this is the rest' asRopedText;
		        yourself.
	label := ToLabel text: text.
	label beMultiLine.
	space deferAndSettle: [ space root addChild: label ].
	self assert: label width >= (self widthOf: 'this is the rest').
	label exportAsForm
]

{ #category : #tests }
ToLabelTest >> testSkinUpdatedAfterTextChanged [
	" test if changing the text of a ToLabel do rebuild its skin  "

	| label theme hugeFontSize attributes fontSizeAttr prevAttributes  |
	hugeFontSize := 60.

	" declare a specific style sheet theme with one property to change the defont font size "
	theme := ToStyleSheetTheme new.
	theme styleSheet addWritableProperty:
		(ToPseudoProperty new
			name: #'text-attributes-with-builder';
			writer: [ :e :v | e text attributes: v attributes. e applyStyle ]).

	theme select: #HUGE asStampSelector style: [ :sr |
		sr
			write: (theme property: #'text-attributes-with-builder')
			with: [ :e | 
				e textAttributesBuilder
					defaultFontSize: hugeFontSize;
					yourself ] ].

	" The default stylesheet theme has no rule by default, so the default attributes is not installed"
	label := ToLabel text: 'Hello'.
	space deferAndSettle: [
		space toTheme: theme.
		space root addChild: label ].
	attributes := label text attributesAt: 1.
	self assert: attributes isEmpty.

	"adding a stamp should renew the skin (and then take the stamp into account)"
	space deferAndSettle: [ label addStamp: #HUGE ].
	fontSizeAttr :=
		label text iterator
			detectAttribute: [ :a | a isKindOf: BlFontSizeDefaultAttribute ]
			ifFound: [ :a | a ]
			ifNone: [
				self fail: 'should have a BlFontSizeDefaultAttribute' ].
	self assert: fontSizeAttr size equals: hugeFontSize.

	" changing the text should renew the skin (and then take the stamp into account again)"
	space deferAndSettle: [ label text: 'Goodbye' ].
	prevAttributes := attributes.
	attributes := label text attributesAt: 1.
	self deny: prevAttributes identicalTo: attributes.
	fontSizeAttr :=
		label text iterator
			detectAttribute: [ :a | a isKindOf: BlFontSizeDefaultAttribute ]
			ifFound: [ :a | a ]
			ifNone: [ self fail: 'should have a BlFontSizeDefaultAttribute' ].
	self assert: fontSizeAttr size equals: hugeFontSize
]

{ #category : #tests }
ToLabelTest >> testSkinUsesTheFontNameToken [

	| label |
	label := ToLabel text: 'Code'.
	label addTokenNamed: #'font-name' withValue: AeFontManager defaultCodeFontFamilyName.
	space deferAndSettle: [ space root addChild: label ].

	self assertCollection: (label text attributesAt: 1) includesAll: { (BlFontFamilyDefaultAttribute named: AeFontManager defaultCodeFontFamilyName) }
]

{ #category : #tests }
ToLabelTest >> testText [

	| label |
	label := ToLabel new.
	self assert: label text isEmpty.
	label text: 'A'.
	self assert: (label text isKindOf: BlRopedText).
	self assert: label text asString equals: 'A' 
]

{ #category : #tests }
ToLabelTest >> testTextChangePreserveAttributes2 [
	" test if changing the text of a ToLabel do rebuild its skin  "

	| label hugeFontSize attributes fontSizeAttr prevAttributes |
	self flag: 'To check'.
	hugeFontSize := 60.

	label := ToLabel text: 'Hello'.
	space deferAndSettle: [ space root addChild: label ].
	attributes := label text attributesAt: 1.
	" skin default attributes  "
	self assert: attributes isNotEmpty.

	space deferAndSettle: [ label defaultFontSize: hugeFontSize ].
	fontSizeAttr :=
		label text iterator
			detectAttribute: [ :a | a isKindOf: BlFontSizeDefaultAttribute ]
			ifFound: [ :a | a ]
			ifNone: [ self fail: 'should have a BlFontSizeDefaultAttribute' ].
	" remember that the skin drives the look so the font size is not applied here "
	"self deny: fontSizeAttr size equals: hugeFontSize.
	self
		assert: fontSizeAttr size
		equals: (label valueOfTokenNamed: #'font-size')."

	" changing the text should renew the skin (and then take the stamp into account again)"
	space deferAndSettle: [ label text: 'Goodbye' ].
	self assert: label text asString equals: 'Goodbye'.
	prevAttributes := attributes.
	attributes := label text attributesAt: 1.
	self deny: prevAttributes identicalTo: attributes.
	fontSizeAttr :=
		label text iterator
			detectAttribute: [ :a | a isKindOf: BlFontSizeDefaultAttribute ]
			ifFound: [ :a | a ]
			ifNone: [ self fail: 'should have a BlFontSizeDefaultAttribute' ].
	self
		assert: fontSizeAttr size
		equals: (label valueOfTokenNamed: #'font-size')
]

{ #category : #tests }
ToLabelTest >> testTextSharedWithInnerElement [

	| label inner |
	label := ToLabel new.
	label text: 'A'.
	self assert: label text identicalTo: label innerElement text.
	inner := label innerElement.
	label beMultiLine.
	self deny: inner identicalTo: label innerElement.
	self assert: label text identicalTo: label innerElement text
]

{ #category : #tests }
ToLabelTest >> testWrapBreaksAWordAgainWhenTheWidthChanges [

	| label wholeWidth partWidth singleLineHeight |
	wholeWidth := self widthOf: 'aaaaaaaaaa'.
	partWidth := self widthOf: 'aaaa'.
	label := ToLabel text: 'aaaaaaaaaa'.
	label
		wrap: true;
		width: wholeWidth.
	space deferAndSettle: [ space root addChild: label ].
	singleLineHeight := label height.

	space deferAndSettle: [ label width: partWidth ].
	self assert: label height equals: 3 * singleLineHeight.

	space deferAndSettle: [ label width: wholeWidth ].
	self assert: label height equals: singleLineHeight
]

{ #category : #tests }
ToLabelTest >> testWrapBreaksAWordWhoseFirstPartFillsTheLine [

	| text textWithLineEnds |
	text := 'aaaabbb' asRopedText.
	(text from: 1 to: 4) underline.
	textWithLineEnds := 'aaaa\bbb' withCRs asRopedText.
	(textWithLineEnds from: 1 to: 4) underline.
	self assert: text wrappedIn: (self widthOf: 'aaaa') looksLike: textWithLineEnds
]

{ #category : #tests }
ToLabelTest >> testWrapBreaksAWordWiderThanTheLabel [

	self assert: 'aaaaaaaaaa' wrappedIn: (self widthOf: 'aaaa') looksLike: 'aaaa\aaaa\aa' withCRs
]

{ #category : #tests }
ToLabelTest >> testWrapContinuesAfterTheLastPartOfABrokenWord [

	self assert: 'aaaaaaaaaa b' wrappedIn: (self widthOf: 'aaaa') looksLike: 'aaaa\aaaa\aa b' withCRs
]

{ #category : #tests }
ToLabelTest >> testWrapDoesNotWidenAParentThatFitsItsContent [

	| label neighbour parent |
	label := ToLabel text: 'aa bb cc'.
	label
		wrap: true;
		hMatchParent.
	neighbour := ToLabel text: 'aa bb'.
	neighbour hMatchParent.
	parent := ToElement new.
	parent
		layout: BlLinearLayout vertical;
		addChild: label;
		addChild: neighbour.
	space deferAndSettle: [ space root addChild: parent ].

	self assert: parent width equals: (self widthOf: 'aa bb')
]

{ #category : #tests }
ToLabelTest >> testWrapDuringAChangeOfTheText [
	"A word releases its paragraph before it requests a layout, so another change can lay it out without a paragraph"

	| label word height partWidth |
	partWidth := self widthOf: 'bb'.
	label := ToLabel text: 'aa bb'.
	label wrap: true.
	space deferAndSettle: [ space root addChild: label ].
	height := label height.
	word := (label allChildrenBreadthFirstSelect: [ :element | element isTextElement ]) first.

	word releaseParagraph.
	space deferAndSettle: [ label width: partWidth ].
	self assert: label height equals: 2 * height
]

{ #category : #tests }
ToLabelTest >> testWrapEmptyTextKeepsTheHeightOfALine [

	| label wrappingLabel |
	label := ToLabel text: ''.
	wrappingLabel := ToLabel text: ''.
	wrappingLabel wrap: true.
	space deferAndSettle: [
		space root
			addChild: label;
			addChild: wrappingLabel ].

	self assert: wrappingLabel height equals: label height
]

{ #category : #tests }
ToLabelTest >> testWrapFitsContentWithinItsParent [

	| label |
	label := ToLabel text: 'Some text'.
	label wrap: true.
	self assert: label isHFitContentLimited.

	label
		hMatchParent;
		hFitContent.
	self assert: label isHFitContentLimited.

	label wrap: false.
	self assert: label isHFitContent.
	self deny: label isHFitContentLimited
]

{ #category : #tests }
ToLabelTest >> testWrapGivesABrokenWordTheHeightOfItsRows [
	"Bloc does not draw the elements that are out of sight, so a word that is too low disappears before its last row"

	| label word |
	label := ToLabel text: 'aaaaaaaaaa'.
	label
		wrap: true;
		width: (self widthOf: 'aaaa').
	space deferAndSettle: [ space root addChild: label ].
	word := (label allChildrenBreadthFirstSelect: [ :element | element isTextElement ]) first.
	self assert: word height equals: label height
]

{ #category : #tests }
ToLabelTest >> testWrapInALabelLimitedToTheWidthOfItsParent [

	| label parent singleLineHeight |
	label := ToLabel text: 'aa bb cc'.
	label hFitContentLimited.
	parent := ToElement new.
	parent
		width: (self widthOf: 'aa bb');
		addChild: label.
	space deferAndSettle: [ space root addChild: parent ].
	singleLineHeight := label height.

	space deferAndSettle: [ label wrap: true ].

	self assert: label width equals: parent width.
	self assert: label height equals: 2 * singleLineHeight
]

{ #category : #tests }
ToLabelTest >> testWrapInALabelThatFitsItsContentIsAsWideAsTheText [

	| label |
	label := ToLabel text: 'Some text'.
	label wrap: true.
	space deferAndSettle: [ space root addChild: label ].

	self assert: label width equals: (self widthOf: 'Some text')
]

{ #category : #tests }
ToLabelTest >> testWrapInNarrowSpace [

	| label singleLineHeight |
	label := ToLabel text: 'A long label that cannot fit on one line in a narrow space'.
	label hMatchParent.
	space extent: 150 @ 300.
	space deferAndSettle: [ space root addChild: label ].
	singleLineHeight := label height.

	space deferAndSettle: [ label wrap: true ].
	self assert: label height > singleLineHeight.

	space extent: 700 @ 300.
	space settle.
	self assert: label height equals: singleLineHeight.

	space extent: 150 @ 300.
	space settle.
	self assert: label height > singleLineHeight.

	space deferAndSettle: [ label wrap: false ].
	self assert: label height equals: singleLineHeight
]

{ #category : #tests }
ToLabelTest >> testWrapInTheMaximumWidth [

	| label |
	label := ToLabel text: 'aa bb cc'.
	label
		wrap: true;
		hMatchParent;
		maxWidth: (self widthOf: 'aa bb').
	space deferAndSettle: [ space root addChild: label ].
	self assert: label innerElement width <= label maxWidth.
	self assert: label innerElement height equals: label height
]

{ #category : #tests }
ToLabelTest >> testWrapKeepsAnAccentWithItsLetter [
	"In some file names, an accent is a character of its own that takes no room"

	| letter |
	letter := 'e' , (String with: (Character value: 16r301)).
	self assert: 'aaa' , letter , 'bbb' wrappedIn: (self widthOf: 'aaae') looksLike: 'aaa' , letter , String cr , 'bbb'.
	self assert: letter wrappedIn: 1 looksLike: letter
]

{ #category : #tests }
ToLabelTest >> testWrapKeepsMultiLineWhenDisabled [

	| label |
	label := ToLabel text: 'Some text'.
	label wrap: false.
	self assert: label isMonoLine.
	self deny: label isWrap.

	label wrap: true.
	self assert: label isMultiLine.
	self assert: label isWrap.

	label wrap: false.
	self assert: label isMultiLine.
	self deny: label isWrap.
	self deny: label innerElement constraints horizontal resizer isFitContentLimited
]

{ #category : #tests }
ToLabelTest >> testWrapKeepsTheIndentationOfTheText [

	self assert: 'aa\  bb cc' withCRs wrappedIn: (self widthOf: '  bb') looksLike: 'aa\  bb\cc' withCRs
]

{ #category : #tests }
ToLabelTest >> testWrapKeepsTheLookOfABrokenWord [

	| text textWithLineEnds |
	text := 'aaaaaaaaaa' asRopedText.
	(text from: 3 to: 6)
		underline;
		background: Color yellow.
	textWithLineEnds := 'aaaa\aaaa\aa' withCRs asRopedText.
	(textWithLineEnds from: 3 to: 7)
		underline;
		background: Color yellow.

	self assert: text wrappedIn: (self widthOf: 'aaaa') looksLike: textWithLineEnds
]

{ #category : #tests }
ToLabelTest >> testWrapNeverStartsALineWithTheSpacesWhereItIsCut [

	self assert: 'aa bb    cc' wrappedIn: (self widthOf: 'aa bb') looksLike: 'aa bb\cc' withCRs
]

{ #category : #tests }
ToLabelTest >> testWrapPreservedOnTextChange [

	| label |
	label := ToLabel text: 'First long text that should wrap'.
	label wrap: true.
	self assert: label isWrap.
	self assert: label innerElement constraints horizontal resizer isFitContentLimited.
	self assert: label innerElement children first constraints horizontal resizer isFitContentLimited.

	label text: 'Second long text after splitText'.
	self assert: label isWrap.
	self assert: label innerElement constraints horizontal resizer isFitContentLimited.
	self assert: label innerElement children first constraints horizontal resizer isFitContentLimited
]

{ #category : #tests }
ToLabelTest >> testWrapPutsOneLetterPerLineWhenTheLabelIsNarrowerThanALetter [

	self assert: 'abc' wrappedIn: 1 looksLike: 'a\b\c' withCRs
]

{ #category : #tests }
ToLabelTest >> testWrapShowsTheWholeLastLetterOfALine [
	"An italic letter is drawn over the end of its line."

	| label wrappingLabel |
	label := ToLabel text: 'fff'.
	label
		italic;
		width: 100.
	wrappingLabel := ToLabel text: 'fff'.
	wrappingLabel
		italic;
		wrap: true;
		width: 100.
	space deferAndSettle: [
		space root
			addChild: label;
			addChild: wrappingLabel ].

	self assert: wrappingLabel exportAsForm bits equals: label exportAsForm bits
]

{ #category : #helpers }
ToLabelTest >> widthOf: aString [

	| label |
	label := ToLabel text: aString.
	space deferAndSettle: [ space root addChild: label ].
	^ label width
]
