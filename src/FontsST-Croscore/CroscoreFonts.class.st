"
I am the umbrella facade for the three Croscore families embedded in `FontsST-Croscore`: Arimo, Tinos and Cousine (each in its own package tag, with its `FontsFamilySet` subclass).

```smalltalk
CroscoreFonts install.                ""install all three Croscore families into FreeType""
CroscoreFonts useAsDefault.           ""UI in Arimo, code in Cousine""
CroscoreFonts useSerifAsDefault.      ""UI in Tinos, code in Cousine""

""Direct LogicalFont access (installs into FreeType if needed):""
CroscoreFonts arimo.                  ""10 pt""
CroscoreFonts arimo: 12.
CroscoreFonts tinos: 12.
CroscoreFonts cousine: 10.

FontsFamilySet restorePharoDefaults.
```
"
Class {
	#name : 'CroscoreFonts',
	#superclass : 'Object',
	#category : 'FontsST-Croscore',
	#package : 'FontsST-Croscore'
}

{ #category : 'fonts' }
CroscoreFonts class >> arimo [

	^ self arimo: 10
]

{ #category : 'fonts' }
CroscoreFonts class >> arimo: aNumber [

	^ ArimoFonts font: aNumber
]

{ #category : 'fonts' }
CroscoreFonts class >> cousine [

	^ self cousine: 10
]

{ #category : 'fonts' }
CroscoreFonts class >> cousine: aNumber [

	^ CousineFonts font: aNumber
]

{ #category : 'accessing' }
CroscoreFonts class >> faces [
	"All 12 embedded Croscore faces across Arimo, Tinos and Cousine"

	^ {
		  ArimoRegular.
		  ArimoBold.
		  ArimoItalic.
		  ArimoBoldItalic.
		  TinosRegular.
		  TinosBold.
		  TinosItalic.
		  TinosBoldItalic.
		  CousineRegular.
		  CousineBold.
		  CousineItalic.
		  CousineBoldItalic }
]

{ #category : 'accessing' }
CroscoreFonts class >> familyNames [

	^ #( 'Arimo' 'Tinos' 'Cousine' )
]

{ #category : 'installing' }
CroscoreFonts class >> install [
	"Install all three Croscore families into the FreeType font provider in one pass and answer whether all of them are there"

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
CroscoreFonts class >> isDefault [
	"Whether Arimo (UI) and Cousine (code) are the standard fonts"

	^ ArimoFonts isDefault
]

{ #category : 'testing' }
CroscoreFonts class >> isFreeTypeAvailable [
	"Whether FreeType draws the fonts of the image"

	^ ArimoFonts isFreeTypeAvailable
]

{ #category : 'testing' }
CroscoreFonts class >> isInstalled [
	"Whether the FreeType font provider has all three Croscore families"

	^ self sets allSatisfy: [ :each | each isInstalled ]
]

{ #category : 'accessing' }
CroscoreFonts class >> license [

	^ 'SIL Open Font License 1.1 (Arimo, Tinos and Cousine, with no Reserved Font Name)'
]

{ #category : 'accessing' }
CroscoreFonts class >> sets [
	"The three FontsFamilySet subclasses of FontsST-Croscore"

	^ {
		  ArimoFonts.
		  TinosFonts.
		  CousineFonts }
]

{ #category : 'fonts' }
CroscoreFonts class >> tinos [

	^ self tinos: 10
]

{ #category : 'fonts' }
CroscoreFonts class >> tinos: aNumber [

	^ TinosFonts font: aNumber
]

{ #category : 'defaults' }
CroscoreFonts class >> useAsDefault [
	"Make Arimo the UI font and Cousine the code font"

	ArimoFonts useAsDefault
]

{ #category : 'defaults' }
CroscoreFonts class >> useSerifAsDefault [
	"Make Tinos the UI font and Cousine the code font"

	TinosFonts useAsDefault
]
