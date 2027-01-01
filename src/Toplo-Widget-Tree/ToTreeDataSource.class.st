Class {
	#name : #ToTreeDataSource,
	#superclass : #ToListCollectionDataSource,
	#category : #'Toplo-Widget-Tree-Core'
}

{ #category : #accessing }
ToTreeDataSource >> itemsAtPath: aPath [

	| item items |
	(aPath isNil or: [ aPath isEmpty ]) ifTrue: [ ^ #() ].

	items := OrderedCollection new.
	item := self rootAt: aPath first.
	items add: item.
	
	aPath allButFirstDo: [ :childIndex |
		item expand.
		item := item childWrapperAt: childIndex.
		items add: item ].

	^ items
]

{ #category : #sorting }
ToTreeDataSource >> itemsToSort [

	^ self roots asArray
]

{ #category : #accessing }
ToTreeDataSource >> pathOfIndex: index [
	"Answer the index of each node among its siblings, from the root down to the node at index.
	Read the rows upwards, and count only the siblings: the rows below an expanded sibling are not counted."

	| path parentWrapper siblingIndex |
	path := OrderedCollection new.
	parentWrapper := (self at: index) parentWrapper.
	siblingIndex := 1.

	index - 1 to: 1 by: -1 do: [ :i |
		| wrapper |
		wrapper := self at: i.
		wrapper == parentWrapper
			ifTrue: [
				path addFirst: siblingIndex.
				parentWrapper := wrapper parentWrapper.
				siblingIndex := 1 ]
			ifFalse: [ wrapper parentWrapper == parentWrapper ifTrue: [ siblingIndex := siblingIndex + 1 ] ] ].
	path addFirst: siblingIndex.

	^ path
]

{ #category : #sorting }
ToTreeDataSource >> reorder: someRoots [
	"The shown descendants of a root stay below it, in the same order."

	| branches currentBranch |
	branches := IdentityDictionary new.
	self do: [ :wrapper |
		wrapper isRoot ifTrue: [ currentBranch := branches at: wrapper put: OrderedCollection new ].
		currentBranch add: wrapper ].
	super reorder: (someRoots flatCollect: [ :root | branches at: root ])
]

{ #category : #accessing }
ToTreeDataSource >> rootAt: index [

	| rootCount |
	rootCount := 0.
	self do: [ :w |
		w isRoot ifTrue: [
			rootCount := rootCount + 1.
			rootCount = index ifTrue: [ ^ w ] ] ].

	^ self error
]

{ #category : #accessing }
ToTreeDataSource >> roots [

	^ self select: [ :w | w isRoot ]
]

{ #category : #sorting }
ToTreeDataSource >> sort: aSortBlock [
	"Sort the roots. aSortBlock receives the data items of two roots."

	self reorder: (self itemsToSort sort: [ :root1 :root2 | aSortBlock value: root1 dataItem value: root2 dataItem ])
]
