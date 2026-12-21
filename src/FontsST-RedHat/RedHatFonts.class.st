"
I am the umbrella facade for the three Red Hat families embedded in `FontsST-RedHat`: Red Hat Text, Red Hat Display and Red Hat Mono (each in its own package tag, with its `FontsFamilySet` subclass).

```smalltalk
RedHatFonts install.                  ""install all three Red Hat families into FreeType""
RedHatFonts useAsDefault.             ""UI in Red Hat Text, code in Red Hat Mono""
RedHatFonts useDisplayAsDefault.      ""UI in Red Hat Display, code in Red Hat Mono""

""Direct LogicalFont access (installs into FreeType if needed):""
RedHatFonts redHatText.               ""10 pt""
RedHatFonts redHatText: 12.
RedHatFonts redHatDisplay: 14.
RedHatFonts redHatMono: 10.

FontsFamilySet restorePharoDefaults.
```
"
Class {
	#name : 'RedHatFonts',
	#superclass : 'Object',
	#category : 'FontsST-RedHat',
	#package : 'FontsST-RedHat'
}

{ #category : 'accessing' }
RedHatFonts class >> faces [
	"All 12 embedded Red Hat faces across the three families"

	^ {
		  RedHatTextRegular.
		  RedHatTextBold.
		  RedHatTextItalic.
		  RedHatTextBoldItalic.
		  RedHatDisplayRegular.
		  RedHatDisplayBold.
		  RedHatDisplayItalic.
		  RedHatDisplayBoldItalic.
		  RedHatMonoRegular.
		  RedHatMonoBold.
		  RedHatMonoItalic.
		  RedHatMonoBoldItalic }
]

{ #category : 'accessing' }
RedHatFonts class >> familyNames [

	^ #( 'Red Hat Text' 'Red Hat Display' 'Red Hat Mono' )
]

{ #category : 'installing' }
RedHatFonts class >> install [
	"Install all three Red Hat families into the FreeType font provider in one pass and answer whether all of them are there"

	self isFreeTypeAvailable ifFalse: [ ^ false ].
	FreeTypeFontProvider current updateEmbeddedFreeTypeFonts.
	self faces do: [ :each | each shareContents ].
	(self faces allSatisfy: [ :each | each freeTypeFace notNil ]) ifFalse: [
		Smalltalk garbageCollect.
		Smalltalk garbageCollect.
		self faces do: [ :each | each keepFreeTypeFace ] ].
	^ self isInstalled
]

{ #category : 'testing' }
RedHatFonts class >> isDefault [
	"Whether Red Hat Text (UI) and Red Hat Mono (code) are the standard fonts"

	^ RedHatTextFonts isDefault
]

{ #category : 'testing' }
RedHatFonts class >> isFreeTypeAvailable [
	"Whether FreeType draws the fonts of the image"

	^ RedHatTextFonts isFreeTypeAvailable
]

{ #category : 'testing' }
RedHatFonts class >> isInstalled [
	"Whether the FreeType font provider has all three Red Hat families"

	^ self sets allSatisfy: [ :each | each isInstalled ]
]

{ #category : 'accessing' }
RedHatFonts class >> license [

	^ 'SIL Open Font License 1.1 (Red Hat Text, Red Hat Display and Red Hat Mono, with no Reserved Font Name)'
]

{ #category : 'fonts' }
RedHatFonts class >> redHatDisplay [

	^ self redHatDisplay: 11
]

{ #category : 'fonts' }
RedHatFonts class >> redHatDisplay: aNumber [

	^ RedHatDisplayFonts font: aNumber
]

{ #category : 'fonts' }
RedHatFonts class >> redHatMono [

	^ self redHatMono: 10
]

{ #category : 'fonts' }
RedHatFonts class >> redHatMono: aNumber [

	^ RedHatMonoFonts font: aNumber
]

{ #category : 'fonts' }
RedHatFonts class >> redHatText [

	^ self redHatText: 10
]

{ #category : 'fonts' }
RedHatFonts class >> redHatText: aNumber [

	^ RedHatTextFonts font: aNumber
]

{ #category : 'accessing' }
RedHatFonts class >> sets [
	"The three FontsFamilySet subclasses of FontsST-RedHat"

	^ {
		  RedHatTextFonts.
		  RedHatDisplayFonts.
		  RedHatMonoFonts }
]

{ #category : 'defaults' }
RedHatFonts class >> useAsDefault [
	"Make Red Hat Text the UI font and Red Hat Mono the code font"

	RedHatTextFonts useAsDefault
]

{ #category : 'defaults' }
RedHatFonts class >> useDisplayAsDefault [
	"Make Red Hat Display the UI font and Red Hat Mono the code font"

	RedHatDisplayFonts useAsDefault
]
