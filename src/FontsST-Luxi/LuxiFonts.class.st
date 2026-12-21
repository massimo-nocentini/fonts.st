"
I am the umbrella facade for the three Luxi families embedded in `FontsST-Luxi`: Luxi Sans, Luxi Serif and Luxi Mono (each in its own package tag, with its `FontsFamilySet` subclass).

```smalltalk
LuxiFonts install.                  ""install all three Luxi families into FreeType""
LuxiFonts useAsDefault.             ""UI in Luxi Sans, code in Luxi Mono""
LuxiFonts useSerifAsDefault.        ""UI in Luxi Serif, code in Luxi Mono""

""Direct LogicalFont access (installs into FreeType if needed):""
LuxiFonts luxiSans.                 ""10 pt""
LuxiFonts luxiSans: 12.
LuxiFonts luxiSerif: 12.
LuxiFonts luxiMono: 10.

FontsFamilySet restorePharoDefaults.
```

All 12 faces (`luxis{r,b,ri,bi}.ttf`, `luxir{r,b,ri,bi}.ttf`, `luxim{r,b,ri,bi}.ttf`, Version 1.2) are staged byte-for-byte unmodified from Bigelow & Holmes Inc. and URW++ GmbH under the license in `COPYRIGHT-Luxi.txt`, which forbids modification of the font files.
"
Class {
	#name : 'LuxiFonts',
	#superclass : 'Object',
	#category : 'FontsST-Luxi',
	#package : 'FontsST-Luxi'
}

{ #category : 'accessing' }
LuxiFonts class >> faces [
	"All 12 unmodified embedded Luxi faces across the three families"

	^ {
		  LuxiSansRegular.
		  LuxiSansBold.
		  LuxiSansOblique.
		  LuxiSansBoldOblique.
		  LuxiSerifRegular.
		  LuxiSerifBold.
		  LuxiSerifOblique.
		  LuxiSerifBoldOblique.
		  LuxiMonoRegular.
		  LuxiMonoBold.
		  LuxiMonoOblique.
		  LuxiMonoBoldOblique }
]

{ #category : 'accessing' }
LuxiFonts class >> familyNames [

	^ #( 'Luxi Sans' 'Luxi Serif' 'Luxi Mono' )
]

{ #category : 'installing' }
LuxiFonts class >> install [
	"Install all three Luxi families into the FreeType font provider in one pass and answer whether all of them are there"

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
LuxiFonts class >> isDefault [
	"Whether Luxi Sans (UI) and Luxi Mono (code) are the standard fonts"

	^ LuxiSansFonts isDefault
]

{ #category : 'testing' }
LuxiFonts class >> isFreeTypeAvailable [
	"Whether FreeType draws the fonts of the image"

	^ LuxiSansFonts isFreeTypeAvailable
]

{ #category : 'testing' }
LuxiFonts class >> isInstalled [
	"Whether the FreeType font provider has all three Luxi families"

	^ self sets allSatisfy: [ :each | each isInstalled ]
]

{ #category : 'accessing' }
LuxiFonts class >> license [

	^ 'Bigelow & Holmes Inc. and URW++ GmbH license (Luxi Sans, Luxi Serif and Luxi Mono, unmodified static TTFs; see COPYRIGHT-Luxi.txt)'
]

{ #category : 'fonts' }
LuxiFonts class >> luxiMono [

	^ self luxiMono: 10
]

{ #category : 'fonts' }
LuxiFonts class >> luxiMono: aNumber [

	^ LuxiMonoFonts font: aNumber
]

{ #category : 'fonts' }
LuxiFonts class >> luxiSans [

	^ self luxiSans: 10
]

{ #category : 'fonts' }
LuxiFonts class >> luxiSans: aNumber [

	^ LuxiSansFonts font: aNumber
]

{ #category : 'fonts' }
LuxiFonts class >> luxiSerif [

	^ self luxiSerif: 10
]

{ #category : 'fonts' }
LuxiFonts class >> luxiSerif: aNumber [

	^ LuxiSerifFonts font: aNumber
]

{ #category : 'accessing' }
LuxiFonts class >> sets [
	"The three FontsFamilySet subclasses of FontsST-Luxi"

	^ {
		  LuxiSansFonts.
		  LuxiSerifFonts.
		  LuxiMonoFonts }
]

{ #category : 'defaults' }
LuxiFonts class >> useAsDefault [
	"Make Luxi Sans the UI font and Luxi Mono the code font"

	LuxiSansFonts useAsDefault
]

{ #category : 'defaults' }
LuxiFonts class >> useSerifAsDefault [
	"Make Luxi Serif the UI font and Luxi Mono the code font"

	LuxiSerifFonts useAsDefault
]
