"
I am a dark theme with iris tints. I started from Mocha, the darkest flavor of Catppuccin, and still use its palette. See `ToCatppuccinTheme`.

Unlike the other flavors, I only use three colors besides the neutral ones:
- mauve, the main one, for the headings, the selected and checked elements, and, muted, for the headers of the accordions and tables and the selections without the focus,
- a muted blue, the secondary one, for the buttons and title bars, and a lighter one for the links,
- peach, the accent, for the scrollbar thumbs and the links under the mouse.

The errors, successes and warnings keep their red, green and yellow, because these colors have a meaning.

## Examples

```
ToBlackIrisTheme exampleHeadings
```
"
Class {
	#name : #ToBlackIrisTheme,
	#superclass : #ToCatppuccinTheme,
	#category : #'Toplo-Theme-Catppuccin'
}

{ #category : #'private - tokens' }
ToBlackIrisTheme class >> flavorTokens [
	"Besides the neutral colors, I only use three ones: mauve for the headings, headers and selections, blue for the buttons, title bars
	and links, and peach for the scrollbar thumbs and links under the mouse."

	| blue peach headings |
	blue := self colorNamed: #blue.
	peach := self colorNamed: #peach.
	headings := #( #'color-heading-H1' #'color-heading-H2' #'color-heading-H3' #'color-heading-H4' #'color-heading-H5' ) collect: [
		            :each | each -> self accentColor ].
	^ headings , {
		  (#'color-bg-header' -> self mutedMainColor).
		  (#'color-list-primary-selection-unfocused' -> self mutedMainColor).
		  (#'color-primary-selection-unfocused' -> self mutedMainColor).
		  (#'border-color-primary-selection' -> self selectionBorderColor).
		  (#'focus-border-paint' -> self selectionBorderColor).
		  (#'color-border-circular-menu' -> (self colorNamed: #overlay0)).
		  (#'color-bg-button' -> self secondaryColor).
		  (#'color-bg-window-title' -> self secondaryColor).
		  (#'segmented-background' -> self secondaryColor).
		  (#'color-scrollbar-thumb-hover' -> peach).
		  (#'color-link' -> blue).
		  (#'color-link-hover' -> peach).
		  (#'color-link-active' -> peach) }
]

{ #category : #accessing }
ToBlackIrisTheme class >> label [

	^ 'Black Iris'
]

{ #category : #palette }
ToBlackIrisTheme class >> mutedMainColor [
	"The fill of the headers and of the selections without the focus: dark enough for the light text."

	^ self accentColor alphaMixed: 0.3 with: (self colorNamed: #base)
]

{ #category : #palette }
ToBlackIrisTheme class >> palette [

	^ #( rosewater 'f5e0dc' flamingo 'f2cdcd' pink 'f5c2e7' mauve 'cba6f7' red 'f38ba8' maroon 'eba0ac' peach 'fab387' yellow 'f9e2af'
	     green 'a6e3a1' teal '94e2d5' sky '89dceb' sapphire '74c7ec' blue '89b4fa' lavender 'b4befe' text 'cdd6f4' subtext1 'bac2de'
	     subtext0 'a6adc8' overlay2 '9399b2' overlay1 '7f849c' overlay0 '6c7086' surface2 '585b70' surface1 '45475a' surface0
	     '313244' base '1e1e2e' mantle '181825' crust '11111b' )
]

{ #category : #palette }
ToBlackIrisTheme class >> secondaryColor [
	"The fill of the buttons and title bars: a blue dark enough for the light text."

	^ (self colorNamed: #blue) alphaMixed: 0.3 with: (self colorNamed: #base)
]

{ #category : #palette }
ToBlackIrisTheme class >> selectionBorderColor [
	"A lighter shade of the main color. The labels of the tags use it too, over the muted color."

	^ self accentColor alphaMixed: 0.5 with: Color white
]
