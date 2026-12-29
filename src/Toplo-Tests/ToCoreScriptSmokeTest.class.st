"
I run the scripts and examples of the package `Toplo`. I exclude `Toplo class>>resetCanvasScaleFactor`, which changes the settings of the running Pharo.
"
Class {
	#name : #ToCoreScriptSmokeTest,
	#superclass : #ToScriptSmokeTest,
	#category : #'Toplo-Tests'
}

{ #category : #accessing }
ToCoreScriptSmokeTest class >> excludedMethods [

	^ #( 'Toplo class>>#resetCanvasScaleFactor' )
]

{ #category : #accessing }
ToCoreScriptSmokeTest class >> packageNamesToCheck [

	^ #( 'Toplo' )
]
