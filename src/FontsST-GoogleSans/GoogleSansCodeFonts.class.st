"
I am Google Sans Code, a monospaced family for code (or the whole UI) (see `FontsFamilySet`):

```smalltalk
GoogleSansCodeFonts useAsCodeFont.      ""set StandardFonts codeFont to Google Sans Code 10 pt""
GoogleSansCodeFonts useAsCodeFont: 12.  ""set StandardFonts codeFont to Google Sans Code 12 pt""
GoogleSansCodeFonts font: 10.           ""LogicalFont of Google Sans Code 10 pt""
GoogleSansCodeFonts useAsDefault.       ""all standard fonts in Google Sans Code""
```

My faces are static instances of `GoogleSansCode[wght].ttf` and `GoogleSansCode-Italic[wght].ttf` from google/fonts at wght 400 and 700, with the glyphs that they lack taken from Noto Sans Mono, Noto Sans Symbols, Noto Sans Math and Noto Sans Symbols 2 (all one cell wide). Licensed under the SIL Open Font License 1.1 with no Reserved Font Name; `tools/google-sans/build.py` builds the TTF files and `tools/embed.py` my faces from them.
"
Class {
	#name : 'GoogleSansCodeFonts',
	#superclass : 'FontsFamilySet',
	#category : 'FontsST-GoogleSans-GoogleSansCode',
	#package : 'FontsST-GoogleSans',
	#tag : 'GoogleSansCode'
}

{ #category : 'accessing' }
GoogleSansCodeFonts class >> codeFamilyName [

	^ 'Google Sans Code'
]

{ #category : 'accessing' }
GoogleSansCodeFonts class >> faces [

	^ {
		  GoogleSansCodeRegular.
		  GoogleSansCodeBold.
		  GoogleSansCodeItalic.
		  GoogleSansCodeBoldItalic }
]

{ #category : 'accessing' }
GoogleSansCodeFonts class >> familyNames [

	^ { self uiFamilyName }
]

{ #category : 'accessing' }
GoogleSansCodeFonts class >> license [

	^ 'SIL Open Font License 1.1 (Google Sans Code and Noto fonts, with no Reserved Font Name)'
]

{ #category : 'accessing' }
GoogleSansCodeFonts class >> sampleCharacters [

	^ GoogleSansFonts sampleCharacters
]

{ #category : 'accessing' }
GoogleSansCodeFonts class >> uiFamilyName [

	^ 'Google Sans Code'
]

{ #category : 'defaults' }
GoogleSansCodeFonts class >> useAsCodeFont [
	"Set StandardFonts codeFont to Google Sans Code at the stock size (10 points), keeping the other standard fonts as they are"

	self useAsCodeFont: 10
]

{ #category : 'defaults' }
GoogleSansCodeFonts class >> useAsCodeFont: aNumber [
	"Set StandardFonts codeFont to Google Sans Code at aNumber points, keeping the other standard fonts as they are"

	self install ifFalse: [
		^ self error: 'FreeType is not available, or has not the family ' , self codeFamilyName printString ].
	StandardFonts codeFont: (LogicalFont familyName: self codeFamilyName pointSize: aNumber)
]
