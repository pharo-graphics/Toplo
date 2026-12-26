"
I am the abstract float: an element attached to another one by being added to its elements, and detached by being removed from its parent. I ask for a new configuration when my resizers change. See `ToAnchoredElement` for the placement and the offset.

## Examples

```
ToFloatElement exampleFloat
```

## Design Rationale

- I am attached when I have a parent, so I keep no reference to the element. This is also why detaching me when I am not attached does nothing.

## Usage

`ToFloatElement` is my general subclass.
"
Class {
	#name : #ToBaseFloatElement,
	#superclass : #ToAnchoredElement,
	#category : #'Toplo-Widget-Float'
}

{ #category : #testing }
ToBaseFloatElement class >> isAbstract [

	^ self == ToBaseFloatElement
]

{ #category : #accessing }
ToBaseFloatElement >> builder: aValuable [

	aValuable value: self 
]

{ #category : #'attaching  / detaching' }
ToBaseFloatElement >> detachFromElement [

	self removeFromParent
]

{ #category : #initialization }
ToBaseFloatElement >> initialize [ 

	super initialize.
	self
		addEventHandlerOn: BlLayoutResizerChangedEvent
		do: [ :event | self requestConfiguration ]
]

{ #category : #'attaching  / detaching' }
ToBaseFloatElement >> isAttached [

	^ self hasParent
]

{ #category : #initialization }
ToBaseFloatElement >> newInnerElement [ 

	^ ToElement new
]
