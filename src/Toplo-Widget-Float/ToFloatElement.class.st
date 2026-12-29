"
I am a float: a small group of widgets shown over an element, such as the buttons over a list. By default I am inside its bottom right corner, at 10 pixels from its edges.

## Examples

```
ToFloatElement exampleFloat
```

## Design Rationale

- The widgets are in an inner element and not directly in me. I am centered around it, and it fits its content or matches me as I do with my own parent.
- I am a child of the reference element, through its `ToFloatOverlay`. So I move, am shown and am removed with it.

## Usage

1. A client creates me and fills my inner element with `builder:`, or sends `asFloatElement` to the element to show in me.
2. `attachToElement:` adds me to the `floatOverlay` of the reference element, which creates it when it is needed. An element can have several floats.
3. `detachFromElement` removes me from the overlay.

See `ToAnchoredElement` for the placement and the offset.
"
Class {
	#name : #ToFloatElement,
	#superclass : #ToBaseFloatElement,
	#instVars : [
		'innerElement'
	],
	#category : #'Toplo-Widget-Float'
}

{ #category : #examples }
ToFloatElement class >> exampleFloat [
	"A float inside the bottom right corner of an element, its default placement."

	<example>
	| space reference |
	reference := ToElement new.
	reference
		extent: 300 @ 200;
		position: 50 @ 50;
		border: (BlBorder paint: Color gray width: 1).
	self instanceDefault attachToElement: reference.
	space := BlSpace new.
	space extent: 400 @ 300.
	space root addChild: reference.
	space show.
	^ space
]

{ #category : #instances }
ToFloatElement class >> instanceDefault [

	<sampleInstance>
	^ self new
		  builder: [ :inner | inner addChild: (ToLabel text: 'Float') ];
		  yourself
]

{ #category : #configuration }
ToFloatElement >> applyConfiguration [

	super applyConfiguration.
	self isHMatchParent
		ifTrue: [ innerElement hMatchParent ]
		ifFalse: [ innerElement hFitContent ].
	self isVMatchParent
		ifTrue: [ innerElement vMatchParent ]
		ifFalse: [ innerElement vFitContent ]
]

{ #category : #'attaching  / detaching' }
ToFloatElement >> attachToElement: anElement [

	self constraintsDo: [ :c | c ignoreByLayout ].
	anElement floatOverlay addChild: self
]

{ #category : #accessing }
ToFloatElement >> builder: aValuable [

	aValuable value: innerElement 
]

{ #category : #initialization }
ToFloatElement >> defaultOffset [

	^ 10 negated asPoint.

]

{ #category : #initialization }
ToFloatElement >> defaultPlacement [ 

	^ ToAnchoredAtBottomRight new
]

{ #category : #initialization }
ToFloatElement >> initialize [ 

	super 	initialize.
	innerElement := self newInnerElement.
	innerElement constraintsDo: [ :c |
			c frame vertical alignCenter.
			c frame horizontal alignCenter ].
	self addChild: innerElement.

]
