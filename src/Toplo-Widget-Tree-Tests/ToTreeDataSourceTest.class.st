"
I test the paths that a ToTreeDataSource computes for its rows.

A data item of my tree is an array: its children are its elements. A number has no child.
"
Class {
	#name : #ToTreeDataSourceTest,
	#superclass : #TestCase,
	#instVars : [
		'tree'
	],
	#category : #'Toplo-Widget-Tree-Tests-Core'
}

{ #category : #helpers }
ToTreeDataSourceTest >> assertPathOfEachRowLeadsToTheRow [

	tree dataSource withIndexDo: [ :wrapper :index |
		self assert: (tree dataSource itemsAtPath: (tree dataSource pathOfIndex: index)) last identicalTo: wrapper ]
]

{ #category : #running }
ToTreeDataSourceTest >> setUp [

	super setUp.
	tree := ToTreeElement new.
	tree childrenGetter: [ :dataItem |
		dataItem isArray
			ifTrue: [ dataItem ]
			ifFalse: [ #(  ) ] ]
]

{ #category : #'tests - accessing' }
ToTreeDataSourceTest >> testPathOfIndexBelowExpandedSiblings [

	tree dataAccessor addAll: #( #( #( 1 2 3 ) #( 4 5 6 ) 7 ) 8 ).
	tree dataSource first expand.
	tree dataSource third expand.
	tree dataSource second expand.

	self
		assert: ((1 to: tree dataSource size) collect: [ :index | (tree dataSource pathOfIndex: index) asArray ])
		equals: #( #( 1 ) #( 1 1 ) #( 1 1 1 ) #( 1 1 2 ) #( 1 1 3 ) #( 1 2 ) #( 1 2 1 ) #( 1 2 2 ) #( 1 2 3 ) #( 1 3 ) #( 2 ) ).
	self assertPathOfEachRowLeadsToTheRow
]

{ #category : #'tests - accessing' }
ToTreeDataSourceTest >> testPathOfIndexWhenAllIsExpanded [

	tree dataAccessor addAll: #( 1 #( #( 2 #( 3 #( 4 ) 5 ) ) #(  ) 6 ) #( #( 7 ) 8 ) 9 ).
	tree dataSource roots reverseDo: [ :root | root expandAll ].

	self assert: tree dataSource size equals: 16.
	self assertPathOfEachRowLeadsToTheRow
]

{ #category : #'tests - accessing' }
ToTreeDataSourceTest >> testPathOfIndexWithEqualItems [

	tree dataAccessor addAll: #( #( #( 1 1 ) #( 1 1 ) ) #( #( 1 1 ) #( 1 1 ) ) ).
	tree dataSource roots reverseDo: [ :root | root expandAll ].

	self assert: (tree dataSource pathOfIndex: tree dataSource size) asArray equals: #( 2 2 2 ).
	self assertPathOfEachRowLeadsToTheRow
]

{ #category : #'tests - sorting' }
ToTreeDataSourceTest >> testSortKeepsTheDescendantsBelowTheirRoot [

	| dataItems |
	dataItems := #( #( 1 #( 9 8 ) ) #( 5 6 7 ) #( 3 ) ).
	tree dataAccessor addAll: dataItems.
	tree dataSource first expand.
	tree dataSource third expand.
	tree dataSource sort: [ :array1 :array2 | array1 size > array2 size ].
	self assert: (tree dataSource asArray collect: [ :wrapper | wrapper dataItem ]) equals: #( #( 5 6 7 ) #( 1 #( 9 8 ) ) 1 #( 9 8 ) 9 8 #( 3 ) ).
	self assertPathOfEachRowLeadsToTheRow
]
