"
I am the umbrella facade for the five Noto families embedded in `FontsST-Noto`: Noto Sans, Noto Serif, Noto Sans Mono, Noto Sans Display and Noto Sans Symbols (each in its own package tag, with its `FontsFamilySet` subclass).

```smalltalk
NotoFonts install.                  ""install all five Noto families into FreeType""
NotoFonts useAsDefault.             ""UI in Noto Sans, code in Noto Sans Mono""
NotoFonts useSerifAsDefault.        ""UI in Noto Serif, code in Noto Sans Mono""
NotoFonts useDisplayAsDefault.      ""UI in Noto Sans Display, code in Noto Sans Mono""

""Direct LogicalFont access (installs into FreeType if needed):""
NotoFonts notoSans.                 ""10 pt""
NotoFonts notoSans: 12.
NotoFonts notoSerif: 12.
NotoFonts notoSansMono: 10.
NotoFonts notoSansDisplay: 14.
NotoFonts notoSansSymbols: 12.

FontsFamilySet restorePharoDefaults.
```
"
Class {
	#name : 'NotoFonts',
	#superclass : 'Object',
	#category : 'FontsST-Noto',
	#package : 'FontsST-Noto'
}

{ #category : 'accessing' }
NotoFonts class >> faces [
	"All 18 embedded Noto faces across the five families"

	^ {
		  NotoSansRegular.
		  NotoSansBold.
		  NotoSansItalic.
		  NotoSansBoldItalic.
		  NotoSerifRegular.
		  NotoSerifBold.
		  NotoSerifItalic.
		  NotoSerifBoldItalic.
		  NotoSansMonoRegular.
		  NotoSansMonoBold.
		  NotoSansMonoItalic.
		  NotoSansMonoBoldItalic.
		  NotoSansDisplayRegular.
		  NotoSansDisplayBold.
		  NotoSansDisplayItalic.
		  NotoSansDisplayBoldItalic.
		  NotoSansSymbolsRegular.
		  NotoSansSymbolsBold }
]

{ #category : 'accessing' }
NotoFonts class >> familyNames [

	^ #( 'Noto Sans' 'Noto Serif' 'Noto Sans Mono' 'Noto Sans Display' 'Noto Sans Symbols' )
]

{ #category : 'installing' }
NotoFonts class >> install [
	"Install all five Noto families into the FreeType font provider in one pass and answer whether all of them are there"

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
NotoFonts class >> isDefault [
	"Whether Noto Sans (UI) and Noto Sans Mono (code) are the standard fonts"

	^ NotoSansFonts isDefault
]

{ #category : 'testing' }
NotoFonts class >> isFreeTypeAvailable [
	"Whether FreeType draws the fonts of the image"

	^ NotoSansFonts isFreeTypeAvailable
]

{ #category : 'testing' }
NotoFonts class >> isInstalled [
	"Whether the FreeType font provider has all five Noto families"

	^ self sets allSatisfy: [ :each | each isInstalled ]
]

{ #category : 'accessing' }
NotoFonts class >> license [

	^ 'SIL Open Font License 1.1 (Noto Sans, Noto Serif, Noto Sans Mono, Noto Sans Display and Noto Sans Symbols, with no Reserved Font Name)'
]

{ #category : 'fonts' }
NotoFonts class >> notoSans [

	^ self notoSans: 10
]

{ #category : 'fonts' }
NotoFonts class >> notoSans: aNumber [

	^ NotoSansFonts font: aNumber
]

{ #category : 'fonts' }
NotoFonts class >> notoSansDisplay [

	^ self notoSansDisplay: 11
]

{ #category : 'fonts' }
NotoFonts class >> notoSansDisplay: aNumber [

	^ NotoSansDisplayFonts font: aNumber
]

{ #category : 'fonts' }
NotoFonts class >> notoSansMono [

	^ self notoSansMono: 10
]

{ #category : 'fonts' }
NotoFonts class >> notoSansMono: aNumber [

	^ NotoSansMonoFonts font: aNumber
]

{ #category : 'fonts' }
NotoFonts class >> notoSansSymbols [

	^ self notoSansSymbols: 10
]

{ #category : 'fonts' }
NotoFonts class >> notoSansSymbols: aNumber [

	^ NotoSansSymbolsFonts font: aNumber
]

{ #category : 'fonts' }
NotoFonts class >> notoSerif [

	^ self notoSerif: 10
]

{ #category : 'fonts' }
NotoFonts class >> notoSerif: aNumber [

	^ NotoSerifFonts font: aNumber
]

{ #category : 'accessing' }
NotoFonts class >> sets [
	"The five FontsFamilySet subclasses of FontsST-Noto"

	^ {
		  NotoSansFonts.
		  NotoSerifFonts.
		  NotoSansMonoFonts.
		  NotoSansDisplayFonts.
		  NotoSansSymbolsFonts }
]

{ #category : 'defaults' }
NotoFonts class >> useAsDefault [
	"Make Noto Sans the UI font and Noto Sans Mono the code font"

	NotoSansFonts useAsDefault
]

{ #category : 'defaults' }
NotoFonts class >> useDisplayAsDefault [
	"Make Noto Sans Display the UI font and Noto Sans Mono the code font"

	NotoSansDisplayFonts useAsDefault
]

{ #category : 'defaults' }
NotoFonts class >> useSerifAsDefault [
	"Make Noto Serif the UI font and Noto Sans Mono the code font"

	NotoSerifFonts useAsDefault
]
