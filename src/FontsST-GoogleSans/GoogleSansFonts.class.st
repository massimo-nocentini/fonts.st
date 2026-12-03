"
I am Google Sans Flex, for the UI, and Google Sans Code, for code, with the glyphs of Noto fonts that they lack (see `FontsFamilySet`):

```smalltalk
GoogleSansFonts useAsDefault.
FontsFamilySet restorePharoDefaults.
```

My faces are static instances of the variable fonts of google/fonts, in Regular, Bold, Italic and Bold Italic: Google Sans Flex at opsz 12, wdth 100, ROND 0, and Google Sans Code; each with the glyphs that it lacks (Greek, Cyrillic, arrows, mathematical operators, technical and geometric symbols, dingbats...) taken from Noto Sans, Noto Sans Mono (for the code font), Noto Sans Symbols, Noto Sans Math and Noto Sans Symbols 2. They are a Modified Version of those fonts under the SIL Open Font License 1.1. Neither Google font declares a Reserved Font Name, so they keep their family names, which identify them; their name table records the modification (the version string says ""with Noto glyphs added (fonts.st)"", the description what was added and from where) with the copyright notices of every source. `tools/google-sans/build.py` builds the 8 files from the fonts of google/fonts at a fixed commit, and `tools/embed.py` my faces from them (see the README of fonts.st, and its OFL.txt).

`sampleCharacters` are characters that the original Google fonts lack and that my faces draw.
"
Class {
	#name : 'GoogleSansFonts',
	#superclass : 'FontsFamilySet',
	#category : 'FontsST-GoogleSans',
	#package : 'FontsST-GoogleSans'
}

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

{ #category : 'accessing' }
GoogleSansFonts class >> license [

	^ 'SIL Open Font License 1.1 (Google Sans Flex, Google Sans Code and Noto fonts, with no Reserved Font Name)'
]

{ #category : 'accessing' }
GoogleSansFonts class >> sampleCharacters [
	"Characters that Google Sans Flex lacks, and Google Sans Code but for the arrows: Greek, Cyrillic, arrows, mathematical operators, punctuation and symbols of Pharo's tools (from code points, so that the source is ASCII)"

	^ (#( 16r3BB 16r3B1 16r3A9 16r416 16r436 16r42F 16r44F 16r2192 16r2190 16r2191 16r2193 16r21D2 16r2200 16r2203 16r2208 16r2264 16r2265 16r2260 16r2261 16r221E 16r2211 16r221A 16r2022 16r2026 16r2713 16r2318 16r21E7 16r2325 16r25B6 16r2605 )
		   collect: [ :each | Character value: each ]) as: String
]

{ #category : 'accessing' }
GoogleSansFonts class >> uiFamilyName [

	^ 'Google Sans Flex'
]
