"
I check the sample instances of the package `Toplo-Examples`. The subclasses of `ToExamplesSmokeTest` run its examples.
"
Class {
	#name : #ToExamplesSampleInstanceSmokeTest,
	#superclass : #SmokeSampleInstanceMethodsReturnInstanceTest,
	#category : #'Toplo-Examples'
}

{ #category : #accessing }
ToExamplesSampleInstanceSmokeTest class >> packageNamesToCheck [

	^ #( 'Toplo-Examples' )
]
