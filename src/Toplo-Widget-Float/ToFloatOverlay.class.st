"
I am the overlay that holds the floats (`ToFloatElement`) of an element. I cover the element, and my anchor layout places the floats.

## Examples

```
ToFloatOverlay instanceDefault
```

## Design Rationale

- The floats need an anchor layout, but the reference element keeps its own layout. This is why they are in me instead of being its direct children.
- My elevation is high, so that the other children of the element do not hide the floats.

## Usage

`ToElementExtension>>floatOverlayIn:` creates me the first time an element receives `floatOverlay`, and keeps me: an element has at most one overlay for its floats. `ToFloatElement>>attachToElement:` adds the floats to me.
"
Class {
	#name : #ToFloatOverlay,
	#superclass : #ToOverlayElement,
	#category : #'Toplo-Widget-Float'
}

{ #category : #instances }
ToFloatOverlay class >> instanceDefault [

	<sampleInstance>
	^ self new
		  attachToParent: (ToElement new
			   extent: 100 @ 100;
			   yourself);
		  yourself
]

{ #category : #initialization }
ToFloatOverlay >> defaultElevation [

	^ BlRelativeElevation elevation: 20
]

{ #category : #initialization }
ToFloatOverlay >> defaultLayout [

	^ BlAnchorLayout new
]

{ #category : #'t - overlay element - geometry' }
ToFloatOverlay >> extentFrom: anExtent [

	^ super extentFrom: anExtent - self padding extent
]

{ #category : #initialization }
ToFloatOverlay >> initialize [ 

	super initialize.
	self layout: self defaultLayout.
	self elevation: self defaultElevation
]

{ #category : #'t - overlay element - geometry' }
ToFloatOverlay >> positionFrom: aPoint [

	^ super positionFrom: aPoint + self padding topLeft
]
