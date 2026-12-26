"
I am the abstract smoke test of the class-side `<script>` and `<example>` methods of a Toplo package. Subclass me in the test package and override `packageNamesToCheck` on the class side.

These methods open a space and return at once, so most errors (skins, layout, drawing) come later. This is why I wait for the new spaces to settle before closing them.
I run each method on the hosts chosen in the Bloc settings for the parameterized tests, by default the headless one only. I restore the preferred host and the theme, which are changed by showing a space.

The sample instances open nothing: their tests are direct subclasses of `SmokeSampleInstanceMethodsReturnInstanceTest`. The examples of `Toplo-Examples` are run by `ToExamplesSmokeTest`.
"
Class {
	#name : #ToScriptSmokeTest,
	#superclass : #SmokeScriptMethodsShouldNotBreakTest,
	#instVars : [
		'host',
		'initialSpaces',
		'previousPreferredHost',
		'previousTheme'
	],
	#category : #'Toplo-Tests'
}

{ #category : #private }
ToScriptSmokeTest class >> isAbstract [

	^ self == ToScriptSmokeTest
]

{ #category : #'building suites' }
ToScriptSmokeTest class >> testParameters [
	"Run each method on each host. Without methods the matrix stays empty, so the single test made for it fails."

	^ super testParameters * (ParametrizedTestMatrix new
		   forSelector: #host addOptions: BlParameterizedHostTest availableHosts;
		   yourself)
]

{ #category : #private }
ToScriptSmokeTest >> closeNewSpaces [
	"A space can still be waiting to be opened when its method failed."

	self settleHost.
	self newSpaces do: [ :each | each close ].
	self settleHost
]

{ #category : #accessing }
ToScriptSmokeTest >> host [

	^ host
]

{ #category : #accessing }
ToScriptSmokeTest >> host: aHost [

	host := aHost
]

{ #category : #private }
ToScriptSmokeTest >> maximumWait [
	"An error in the process of the host stops it, so nothing settles any more: never wait forever.
	It is shorter than the time limit of a test, to leave the time to clean up."

	^ 3 seconds
]

{ #category : #private }
ToScriptSmokeTest >> newSpaces [

	^ host spaces copy reject: [ :each | initialSpaces includes: each ]
]

{ #category : #running }
ToScriptSmokeTest >> runMethod [

	| result |
	result := super runMethod.
	self settleNewSpaces.
	^ result
]

{ #category : #running }
ToScriptSmokeTest >> setUp [

	super setUp.
	previousTheme := Toplo lastInstalledTheme.
	previousPreferredHost := BlHostRegistry default preferredHost.
	BlHostRegistry default preferredHost: host.
	initialSpaces := host spaces copy
]

{ #category : #private }
ToScriptSmokeTest >> settleHost [
	"The host opens and closes the spaces in its own process."

	| deadline |
	host isRunning ifFalse: [ ^ self ].
	deadline := DateAndTime now + self maximumWait.
	host
		waitUntil: [ host isSettled ]
		timeOutIf: [ DateAndTime now > deadline ]
		onCompletion: [ ]
		onTimeout: [ ]
]

{ #category : #private }
ToScriptSmokeTest >> settleNewSpaces [

	self settleHost.
	self newSpaces do: [ :each |
		self assert: (each settleForMilliseconds: self maximumWait asMilliSeconds) description: 'The space does not settle' ]
]

{ #category : #running }
ToScriptSmokeTest >> tearDown [
	"When setUp failed because there is nothing to check, there is nothing to restore."

	previousPreferredHost ifNotNil: [
		BlHostRegistry default preferredHost: previousPreferredHost.
		self closeNewSpaces.
		Toplo lastInstalledTheme: previousTheme ].
	super tearDown
]
