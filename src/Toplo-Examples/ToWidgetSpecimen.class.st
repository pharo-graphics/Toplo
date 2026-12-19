"
I represent one variant of a widget shown in a `ToWidgetGallery`, for example the primary button: a label, the page it belongs to, and the method of a `ToWidgetSpecimenCatalog` that builds it.

## Examples

```
ToWidgetSpecimen instanceDefault
```

## Design Rationale

- I keep the selector of the building method rather than a widget, because an element has only one parent: each gallery needs its own widget.

## Usage

1. `ToWidgetSpecimenCatalog>>specimens` creates me from a method with a `<specimen:>` pragma.
2. `ToWidgetGallery` asks me for a widget with `newElement` when it builds my page, and shows my label next to it.
"
Class {
	#name : #ToWidgetSpecimen,
	#superclass : #Object,
	#instVars : [
		'catalog',
		'selector',
		'label',
		'pageName'
	],
	#category : #'Toplo-Examples-SandBox'
}

{ #category : #instances }
ToWidgetSpecimen class >> instanceDefault [

	<sampleInstance>
	^ self new
		  catalog: ToWidgetSpecimenCatalog new;
		  selector: #buttonPrimary;
		  label: 'Primary';
		  pageName: 'button';
		  yourself
]

{ #category : #accessing }
ToWidgetSpecimen >> catalog: aCatalog [

	catalog := aCatalog
]

{ #category : #accessing }
ToWidgetSpecimen >> label [

	^ label
]

{ #category : #accessing }
ToWidgetSpecimen >> label: aString [

	label := aString
]

{ #category : #'instance creation' }
ToWidgetSpecimen >> newElement [
	"Answer a new widget at each call: an element has only one parent."

	^ catalog perform: selector
]

{ #category : #accessing }
ToWidgetSpecimen >> pageName [

	^ pageName
]

{ #category : #accessing }
ToWidgetSpecimen >> pageName: aString [

	pageName := aString
]

{ #category : #printing }
ToWidgetSpecimen >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPutAll: ' (';
		print: pageName;
		nextPutAll: ' / ';
		print: label;
		nextPut: $)
]

{ #category : #accessing }
ToWidgetSpecimen >> selector [

	^ selector
]

{ #category : #accessing }
ToWidgetSpecimen >> selector: aSymbol [

	selector := aSymbol
]
