"
I test the colors, contrasts and heading sizes of `ToLightWhiteTheme` and `ToDarkBlueTheme`.
What all the colored themes share, buttons included, is tested by my superclass, whose helpers I use. It also runs on these two themes.
"
Class {
	#name : #ToLightWhiteAndDarkBlueThemeTest,
	#superclass : #ToColoredThemeTest,
	#category : #'Toplo-Theme-Colored-Tests'
}

{ #category : #helpers }
ToLightWhiteAndDarkBlueThemeTest >> assert: aForegroundToken on: aBackgroundToken in: aThemeClass hasContrast: aNumber [

	| contrast |
	contrast := self
		            contrastOf: (self valueOf: aForegroundToken in: aThemeClass)
		            and: (self valueOf: aBackgroundToken in: aThemeClass).
	self assert: contrast >= aNumber description: [
		'{1}: the contrast of {2} on {3} is {4}' format: {
			aThemeClass label.
			aForegroundToken.
			aBackgroundToken.
			(contrast printShowingDecimalPlaces: 2) } ]
]

{ #category : #helpers }
ToLightWhiteAndDarkBlueThemeTest >> show: anElement in: aThemeClass do: aBlock [
	"Evaluate aBlock with the space showing anElement."

	| previousTheme space |
	previousTheme := Toplo lastInstalledTheme.
	space := BlSpace new.
	space host: BlHeadlessHost default.
	[
		space toTheme: aThemeClass new.
		space root addChild: anElement.
		space show.
		space settle.
		space settle.
		aBlock value: space ] ensure: [
			space close.
			Toplo lastInstalledTheme: previousTheme ]
]

{ #category : #tests }
ToLightWhiteAndDarkBlueThemeTest >> testCircularMenuStandsOutFromThePage [

	self themes do: [ :theme |
		self
			assert: #'color-bg-circular-menu'
			on: #'background-color'
			in: theme
			hasContrast: 1.2.
		self
			assert: #'color-bg-circular-menu-hover'
			on: #'color-bg-circular-menu'
			in: theme
			hasContrast: 1.2.
		self
			assert: #'color-text'
			on: #'color-bg-circular-menu'
			in: theme
			hasContrast: 4.5 ]
]

{ #category : #tests }
ToLightWhiteAndDarkBlueThemeTest >> testDarkHeadersAreDarkBlue [

	#( #'color-bg-header' #'color-bg-button' #'color-bg-window-title' #'segmented-background' #'color-bg-circular-menu'
	   #'color-list-primary-selection-unfocused' ) do: [ :each |
		| color |
		color := self valueOf: each in: ToDarkBlueTheme.
		self assert: (color hue between: 200 and: 220).
		self assert: color saturation > 0.5.
		self assert: (self contrastOf: color and: Color white) > 7 ]
]

{ #category : #tests }
ToLightWhiteAndDarkBlueThemeTest >> testDarkPageAndWidgetsAreNeutralGrays [

	self assert: ToDarkBlueTheme isDark.
	#( #'background-color' #'color-bg-container' ) do: [ :each |
		| color |
		color := self valueOf: each in: ToDarkBlueTheme.
		self assert: color saturation isZero.
		self assert: (self contrastOf: color and: Color black) < 2 ]
]

{ #category : #tests }
ToLightWhiteAndDarkBlueThemeTest >> testHeadingsHaveTheSizesOfTheOtherColoredThemes [

	self themes do: [ :theme |
		#( #'font-size-H1' #'font-size-H2' #'font-size-H3' #'font-size-H4' #'font-size-H5' ) do: [ :size |
			self assert: (self valueOf: size in: theme) equals: (self valueOf: size in: ToBluishTheme) ] ]
]

{ #category : #tests }
ToLightWhiteAndDarkBlueThemeTest >> testLightWhiteIsCrisp [

	self assert: (self valueOf: #'background-color' in: ToLightWhiteTheme) equals: Color white.
	self assert: (self valueOf: #'color-text' in: ToLightWhiteTheme) equals: Color black.
	self
		assert: #'border-paint'
		on: #'background-color'
		in: ToLightWhiteTheme
		hasContrast: 7
]

{ #category : #tests }
ToLightWhiteAndDarkBlueThemeTest >> testProgressGetsTheColorOfTheNextTheme [

	| bar circle |
	bar := ToProgressBar new
		       extent: 250 @ 24;
		       valueInPercentage: 0.75;
		       yourself.
	self show: bar in: ToLightWhiteTheme do: [ :space |
		space deferAndSettle: [ space toTheme: ToRawTheme new ].
		self assert: bar progressBar background paint color equals: (self valueOf: #'color-primary' in: ToRawTheme) ].
	circle := ToProgressCircle new
		          extent: 100 @ 100;
		          valueInPercentage: 0.75;
		          yourself.
	self show: circle in: ToLightWhiteTheme do: [ :space |
		space deferAndSettle: [ space toTheme: ToRawTheme new ].
		self assert: circle progressBar border paint color equals: (self valueOf: #'color-primary' in: ToRawTheme) ]
]

{ #category : #tests }
ToLightWhiteAndDarkBlueThemeTest >> testProgressHasTheColorOfTheCheckboxesInDark [

	| checkboxColor bar circle |
	checkboxColor := self valueOf: #'checkbox-color' in: ToDarkBlueTheme.
	bar := ToProgressBar new
		       extent: 250 @ 24;
		       valueInPercentage: 0.75;
		       yourself.
	self show: bar in: ToDarkBlueTheme do: [ :space | self assert: bar progressBar background paint color equals: checkboxColor ].
	circle := ToProgressCircle new
		          extent: 100 @ 100;
		          valueInPercentage: 0.75;
		          yourself.
	self show: circle in: ToDarkBlueTheme do: [ :space | self assert: circle progressBar border paint color equals: checkboxColor ]
]

{ #category : #tests }
ToLightWhiteAndDarkBlueThemeTest >> testProgressHasTheColorOfTheSelectedItemsInLightWhite [

	| selectionColor bar circle |
	selectionColor := self valueOf: #'color-list-primary-selection-focused' in: ToLightWhiteTheme.
	bar := ToProgressBar new
		       extent: 250 @ 24;
		       valueInPercentage: 0.75;
		       yourself.
	self show: bar in: ToLightWhiteTheme do: [ :space | self assert: bar progressBar background paint color equals: selectionColor ].
	circle := ToProgressCircle new
		          extent: 100 @ 100;
		          valueInPercentage: 0.75;
		          yourself.
	self
		show: circle
		in: ToLightWhiteTheme
		do: [ :space | self assert: circle progressBar border paint color equals: selectionColor ]
]

{ #category : #tests }
ToLightWhiteAndDarkBlueThemeTest >> testSelectedItemsAreReadable [

	self themes do: [ :theme |
		self
			assert: #'selected-focused-foreground'
			on: #'color-list-primary-selection-focused'
			in: theme
			hasContrast: 4.5.
		self
			assert: #'selected-unfocused-foreground'
			on: #'color-list-primary-selection-unfocused'
			in: theme
			hasContrast: 4.5.
		self
			assert: #'color-text-circular-menu-hover'
			on: #'color-bg-circular-menu-hover'
			in: theme
			hasContrast: 4.5 ]
]

{ #category : #tests }
ToLightWhiteAndDarkBlueThemeTest >> testSliderButtonsGetTheirLookBackInTheNextTheme [

	{
		ToBasicHorizontalSlider.
		ToBasicVerticalSlider } do: [ :sliderClass |
			| rawSlider slider lookOfKnob |
			lookOfKnob := [ :aSlider |
				              {
					              aSlider sliderKnob background paint color.
					              aSlider sliderKnob border width } ].
			rawSlider := sliderClass new.
			slider := sliderClass new.
			self show: rawSlider in: ToRawTheme do: [ :rawSpace |
				self show: slider in: ToLightWhiteTheme do: [ :space |
					space deferAndSettle: [ space toTheme: ToRawTheme new ].
					self assert: (lookOfKnob value: slider) equals: (lookOfKnob value: rawSlider) ] ] ]
]

{ #category : #tests }
ToLightWhiteAndDarkBlueThemeTest >> testSliderButtonsHaveTheColorOfTheProgress [

	self themes do: [ :theme |
		{
			ToBasicHorizontalSlider.
			ToBasicVerticalSlider } do: [ :sliderClass |
				| slider |
				slider := sliderClass new.
				self show: slider in: theme do: [ :space |
					self assert: slider sliderKnob background paint color equals: theme progressColor.
					self assert: slider sliderKnob border paint color equals: theme outlineColor ] ] ]
]

{ #category : #tests }
ToLightWhiteAndDarkBlueThemeTest >> testSwitchHandleIsVisible [

	self themes do: [ :theme |
		#( #'switch-checked-background' #'switch-unchecked-background' ) do: [ :background |
			self
				assert: #'switch-handle-enabled-background'
				on: background
				in: theme
				hasContrast: 3 ] ]
]

{ #category : #tests }
ToLightWhiteAndDarkBlueThemeTest >> testTextIsReadableOnThePageWidgetsAndHeaders [

	self themes do: [ :theme |
		#( #'background-color' #'color-bg-container' #'color-bg-header' #'color-bg-text-field' ) do: [ :background |
			#( #'color-text' #'color-text-secondary' #'color-link' #'color-heading-H1' ) do: [ :text |
				self
					assert: text
					on: background
					in: theme
					hasContrast: 4.5 ] ].
		#( #'color-error' #'color-success' #'color-warning' ) do: [ :text |
			self
				assert: text
				on: #'background-color'
				in: theme
				hasContrast: 4.5 ].
		self
			assert: #'text-foreground-in-tooltip'
			on: #'color-bg-tooltip'
			in: theme
			hasContrast: 4.5 ]
]

{ #category : #helpers }
ToLightWhiteAndDarkBlueThemeTest >> themes [

	^ {
		  ToLightWhiteTheme.
		  ToDarkBlueTheme }
]
