"
I test the colors, contrasts and heading sizes of `ToLightWhiteTheme` and `ToDarkTheme`.
What all the colored themes share, buttons included, is tested by my superclass, whose helpers I use. It also runs on these two themes.
"
Class {
	#name : #ToLightWhiteAndDarkThemeTest,
	#superclass : #ToColoredThemeTest,
	#category : #'Toplo-Theme-Colored-Tests'
}

{ #category : #helpers }
ToLightWhiteAndDarkThemeTest >> assert: aForegroundToken on: aBackgroundToken in: aThemeClass hasContrast: aNumber [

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

{ #category : #tests }
ToLightWhiteAndDarkThemeTest >> testDarkPageAndWidgetsAreNeutralGrays [

	self assert: ToDarkTheme isDark.
	#( #'background-color' #'color-bg-container' ) do: [ :each |
		| color |
		color := self valueOf: each in: ToDarkTheme.
		self assert: color saturation isZero.
		self assert: (self contrastOf: color and: Color black) < 2 ]
]

{ #category : #tests }
ToLightWhiteAndDarkThemeTest >> testHeadingsHaveTheSizesOfTheOtherColoredThemes [

	self themes do: [ :theme |
		#( #'font-size-H1' #'font-size-H2' #'font-size-H3' #'font-size-H4' #'font-size-H5' ) do: [ :size |
			self assert: (self valueOf: size in: theme) equals: (self valueOf: size in: ToBluishTheme) ] ]
]

{ #category : #tests }
ToLightWhiteAndDarkThemeTest >> testLightWhiteIsCrisp [

	self assert: (self valueOf: #'background-color' in: ToLightWhiteTheme) equals: Color white.
	self assert: (self valueOf: #'color-text' in: ToLightWhiteTheme) equals: Color black.
	self
		assert: #'border-paint'
		on: #'background-color'
		in: ToLightWhiteTheme
		hasContrast: 7
]

{ #category : #tests }
ToLightWhiteAndDarkThemeTest >> testSelectedItemsAreReadable [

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
ToLightWhiteAndDarkThemeTest >> testSwitchHandleIsVisible [

	self themes do: [ :theme |
		#( #'switch-checked-background' #'switch-unchecked-background' ) do: [ :background |
			self
				assert: #'switch-handle-enabled-background'
				on: background
				in: theme
				hasContrast: 3 ] ]
]

{ #category : #tests }
ToLightWhiteAndDarkThemeTest >> testTextIsReadableOnThePageWidgetsAndHeaders [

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
ToLightWhiteAndDarkThemeTest >> themes [

	^ {
		  ToLightWhiteTheme.
		  ToDarkTheme }
]
