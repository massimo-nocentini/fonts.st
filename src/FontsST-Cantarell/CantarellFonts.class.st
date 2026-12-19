"
I am Cantarell, GNOME's humanist sans-serif family for the UI, paired with Pharo's embedded Source Code Pro for code (see `FontsFamilySet`):

```smalltalk
CantarellFonts install.                ""install Cantarell into FreeType""
CantarellFonts useAsDefault.           ""UI in Cantarell, code in Source Code Pro""
CantarellFonts useAsUIFont.            ""UI in Cantarell, keeping the current code font""
CantarellFonts useAsWindowTitleFont.   ""window titles in Cantarell 11 pt""
CantarellFonts cantarell.              ""LogicalFont of Cantarell 10 pt""
CantarellFonts cantarell: 12.          ""LogicalFont of Cantarell 12 pt""
CantarellFonts boldFont: 12.
FontsFamilySet restorePharoDefaults.
```

My four faces (`CantarellRegular`, `CantarellBold`, `CantarellItalic`, `CantarellBoldItalic`) are the unmodified static TTFs of Cantarell Version 1.004 from google/fonts (`ofl/cantarell/`), keeping their full native Latin, Latin Extended and punctuation/currency glyph coverage. Licensed under the SIL Open Font License 1.1 with no Reserved Font Name; `tools/cantarell/build.py` fetches and verifies the TTF files and `tools/embed.py` writes my faces from them.
"
Class {
	#name : 'CantarellFonts',
	#superclass : 'FontsFamilySet',
	#category : 'FontsST-Cantarell',
	#package : 'FontsST-Cantarell'
}

{ #category : 'fonts' }
CantarellFonts class >> cantarell [

	^ self cantarell: 10
]

{ #category : 'fonts' }
CantarellFonts class >> cantarell: aNumber [

	^ self font: aNumber
]

{ #category : 'accessing' }
CantarellFonts class >> codeFamilyName [

	^ 'Source Code Pro'
]

{ #category : 'accessing' }
CantarellFonts class >> faces [

	^ {
		  CantarellRegular.
		  CantarellBold.
		  CantarellItalic.
		  CantarellBoldItalic }
]

{ #category : 'accessing' }
CantarellFonts class >> familyNames [

	^ { self uiFamilyName }
]

{ #category : 'accessing' }
CantarellFonts class >> license [

	^ 'SIL Open Font License 1.1 (Cantarell, with no Reserved Font Name)'
]

{ #category : 'accessing' }
CantarellFonts class >> sampleCharacters [
	"Native Latin, accented Latin, punctuation and currency characters of Cantarell (from code points, so that the source is ASCII)"

	^ (#( 16r41 16r48 16r61 16r67 16rE9 16rE8 16rE0 16rF9 16rE7 16rF1 16rDF 16rB1 16rD7 16rF7 16r2022 16r2026 16r2014 16r20AC 16rA3 16rA5 16rA9 16rAE 16r2122 )
		   collect: [ :each | Character value: each ]) as: String
]

{ #category : 'accessing' }
CantarellFonts class >> uiFamilyName [

	^ 'Cantarell'
]

{ #category : 'defaults' }
CantarellFonts class >> useAsUIFont [
	"Set all UI standard fonts to Cantarell at stock sizes, keeping StandardFonts codeFont as it is"

	self install ifFalse: [
		^ self error: 'FreeType is not available, or has not the family ' , self uiFamilyName printString ].
	self standardPointSizes do: [ :each |
		each key = #codeFont: ifFalse: [
			StandardFonts
				perform: each key
				with: (LogicalFont familyName: self uiFamilyName pointSize: each value) ] ]
]

{ #category : 'defaults' }
CantarellFonts class >> useAsWindowTitleFont [
	"Set StandardFonts windowTitleFont to Cantarell at the stock size (11 points), keeping the other standard fonts as they are"

	self useAsWindowTitleFont: 11
]

{ #category : 'defaults' }
CantarellFonts class >> useAsWindowTitleFont: aNumber [
	"Set StandardFonts windowTitleFont to Cantarell at aNumber points, keeping the other standard fonts as they are"

	self install ifFalse: [
		^ self error: 'FreeType is not available, or has not the family ' , self uiFamilyName printString ].
	StandardFonts windowTitleFont: (LogicalFont familyName: self uiFamilyName pointSize: aNumber)
]
