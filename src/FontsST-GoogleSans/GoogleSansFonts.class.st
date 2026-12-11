"
I am Google Sans Flex, for the UI, and Google Sans Code, for code, with the glyphs of Noto fonts that they lack (see `FontsFamilySet`), and the umbrella facade for the three Google Sans families in `FontsST-GoogleSans` (`GoogleSansFlex`, `GoogleSansCode` and `GoogleSans`, each in its own package tag):

```smalltalk
GoogleSansFonts useAsDefault.           ""UI in Google Sans Flex, code in Google Sans Code""
GoogleSansFonts useGoogleSansAsDefault. ""UI in Google Sans, code in Google Sans Code""
GoogleSans useAsDefault.                ""same as above""
GoogleSansCodeFonts useAsCodeFont.      ""code in Google Sans Code (keep current UI font)""
GoogleSansFonts installAll.             ""install all three Google Sans families into FreeType""

""Direct LogicalFont access (installs into FreeType if needed):""
GoogleSansFonts googleSans: 12.
GoogleSansFonts googleSansFlex: 12.
GoogleSansFonts googleSansCode: 10.

FontsFamilySet restorePharoDefaults.
```

My faces are static instances of the variable fonts of google/fonts, in Regular, Bold, Italic and Bold Italic: Google Sans Flex at opsz 12, wdth 100, ROND 0, and Google Sans Code; each with the glyphs that it lacks (Greek, Cyrillic, arrows, mathematical operators, technical and geometric symbols, dingbats...) taken from Noto Sans, Noto Sans Mono (for the code font), Noto Sans Symbols, Noto Sans Math and Noto Sans Symbols 2. They are a Modified Version of those fonts under the SIL Open Font License 1.1. None of the Google fonts declares a Reserved Font Name, so they keep their family names, which identify them; their name table records the modification with the copyright notices of every source. `tools/google-sans/build.py` builds the 12 files from the fonts of google/fonts at a fixed commit, and `tools/embed.py` the faces from them (see the README of fonts.st, and its OFL.txt).

`sampleCharacters` are characters that the original Google Sans Flex and Google Sans Code lack and that my faces draw.
"
Class {
	#name : 'GoogleSansFonts',
	#superclass : 'FontsFamilySet',
	#category : 'FontsST-GoogleSans-GoogleSansFlex',
	#package : 'FontsST-GoogleSans',
	#tag : 'GoogleSansFlex'
}

{ #category : 'accessing' }
GoogleSansFonts class >> allFaces [
	"All 12 embedded Google Sans faces across Google Sans Flex, Google Sans Code and Google Sans"

	^ {
		  GoogleSansFlexRegular.
		  GoogleSansFlexBold.
		  GoogleSansFlexItalic.
		  GoogleSansFlexBoldItalic.
		  GoogleSansCodeRegular.
		  GoogleSansCodeBold.
		  GoogleSansCodeItalic.
		  GoogleSansCodeBoldItalic.
		  GoogleSansRegular.
		  GoogleSansBold.
		  GoogleSansItalic.
		  GoogleSansBoldItalic }
]

{ #category : 'accessing' }
GoogleSansFonts class >> allFamilyNames [

	^ #( 'Google Sans Flex' 'Google Sans Code' 'Google Sans' )
]

{ #category : 'accessing' }
GoogleSansFonts class >> codeFamilyName [

	^ 'Google Sans Code'
]

{ #category : 'accessing' }
GoogleSansFonts class >> faces [

	^ {
		  GoogleSansFlexRegular.
		  GoogleSansFlexBold.
		  GoogleSansFlexItalic.
		  GoogleSansFlexBoldItalic.
		  GoogleSansCodeRegular.
		  GoogleSansCodeBold.
		  GoogleSansCodeItalic.
		  GoogleSansCodeBoldItalic }
]

{ #category : 'fonts' }
GoogleSansFonts class >> googleSans [

	^ self googleSans: 10
]

{ #category : 'fonts' }
GoogleSansFonts class >> googleSans: aNumber [

	^ GoogleSans font: aNumber
]

{ #category : 'fonts' }
GoogleSansFonts class >> googleSansCode [

	^ self googleSansCode: 10
]

{ #category : 'fonts' }
GoogleSansFonts class >> googleSansCode: aNumber [

	^ GoogleSansCodeFonts font: aNumber
]

{ #category : 'fonts' }
GoogleSansFonts class >> googleSansFlex [

	^ self googleSansFlex: 10
]

{ #category : 'fonts' }
GoogleSansFonts class >> googleSansFlex: aNumber [

	^ self font: aNumber
]

{ #category : 'installing' }
GoogleSansFonts class >> installAll [
	"Install all three Google Sans families into the FreeType font provider in one pass and answer whether all of them are there"

	self isFreeTypeAvailable ifFalse: [ ^ false ].
	FreeTypeFontProvider current updateEmbeddedFreeTypeFonts.
	self allFaces do: [ :each | each shareContents ].
	(self allFaces allSatisfy: [ :each | each freeTypeFace notNil ]) ifFalse: [
		Smalltalk garbageCollect.
		Smalltalk garbageCollect.
		self allFaces do: [ :each | each keepFreeTypeFace ] ].
	^ self sets allSatisfy: [ :each | each isInstalled ]
]

{ #category : 'accessing' }
GoogleSansFonts class >> license [

	^ 'SIL Open Font License 1.1 (Google Sans Flex, Google Sans Code, Google Sans and Noto fonts, with no Reserved Font Name)'
]

{ #category : 'accessing' }
GoogleSansFonts class >> sampleCharacters [
	"Characters that Google Sans Flex lacks, and Google Sans Code but for the arrows: Greek, Cyrillic, arrows, mathematical operators, punctuation and symbols of Pharo's tools (from code points, so that the source is ASCII)"

	^ (#( 16r3BB 16r3B1 16r3A9 16r416 16r436 16r42F 16r44F 16r2192 16r2190 16r2191 16r2193 16r21D2 16r2200 16r2203 16r2208 16r2264 16r2265 16r2260 16r2261 16r221E 16r2211 16r221A 16r2022 16r2026 16r2713 16r2318 16r21E7 16r2325 16r25B6 16r2605 )
		   collect: [ :each | Character value: each ]) as: String
]

{ #category : 'accessing' }
GoogleSansFonts class >> sets [
	"The three FontsFamilySet subclasses of FontsST-GoogleSans"

	^ {
		  GoogleSansFonts.
		  GoogleSans.
		  GoogleSansCodeFonts }
]

{ #category : 'accessing' }
GoogleSansFonts class >> uiFamilyName [

	^ 'Google Sans Flex'
]

{ #category : 'defaults' }
GoogleSansFonts class >> useGoogleSansAsDefault [
	"Make Google Sans the UI font and Google Sans Code the code font"

	GoogleSans useAsDefault
]
