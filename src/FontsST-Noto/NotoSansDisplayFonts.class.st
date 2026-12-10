"
I am Noto Sans Display, for display text, window titles or the UI, paired with Noto Sans Mono for code (see `FontsFamilySet`):

```smalltalk
NotoSansDisplayFonts useAsDefault.            ""UI in Noto Sans Display, code in Noto Sans Mono""
NotoSansDisplayFonts useAsWindowTitleFont.    ""window titles in Noto Sans Display 11 pt""
NotoSansDisplayFonts font: 14.                ""LogicalFont of Noto Sans Display 14 pt""
FontsFamilySet restorePharoDefaults.
```

My faces are static instances of `NotoSansDisplay[wdth,wght].ttf`, `NotoSansDisplay-Italic[wdth,wght].ttf` and `NotoSansMono[wdth,wght].ttf` from google/fonts at wdth 100 and wght 400 / 700, keeping their full native glyph coverage; Noto Sans Mono Italic and Bold Italic are slanted by 10 degrees for an oblique italic. Licensed under the SIL Open Font License 1.1 with no Reserved Font Name; `tools/noto/build.py` builds the TTF files and `tools/embed.py` my faces from them.
"
Class {
	#name : 'NotoSansDisplayFonts',
	#superclass : 'FontsFamilySet',
	#category : 'FontsST-Noto-NotoSansDisplay',
	#package : 'FontsST-Noto',
	#tag : 'NotoSansDisplay'
}

{ #category : 'accessing' }
NotoSansDisplayFonts class >> codeFamilyName [

	^ 'Noto Sans Mono'
]

{ #category : 'accessing' }
NotoSansDisplayFonts class >> faces [

	^ {
		  NotoSansDisplayRegular.
		  NotoSansDisplayBold.
		  NotoSansDisplayItalic.
		  NotoSansDisplayBoldItalic.
		  NotoSansMonoRegular.
		  NotoSansMonoBold.
		  NotoSansMonoItalic.
		  NotoSansMonoBoldItalic }
]

{ #category : 'accessing' }
NotoSansDisplayFonts class >> license [

	^ 'SIL Open Font License 1.1 (Noto Sans Display and Noto Sans Mono, with no Reserved Font Name)'
]

{ #category : 'accessing' }
NotoSansDisplayFonts class >> sampleCharacters [
	"Native characters across Latin, Greek, Cyrillic, punctuation and symbols (from code points, so that the source is ASCII)"

	^ (#( 16r41 16r48 16r3BB 16r3B1 16r3A9 16r416 16r436 16r42F 16r44F 16rB1 16rD7 16rF7 16r2022 16r2026 16r2014 16r20AC 16rA3 16rA5 16rA9 16rAE 16r2122 )
		   collect: [ :each | Character value: each ]) as: String
]

{ #category : 'accessing' }
NotoSansDisplayFonts class >> uiFamilyName [

	^ 'Noto Sans Display'
]

{ #category : 'defaults' }
NotoSansDisplayFonts class >> useAsWindowTitleFont [
	"Set StandardFonts windowTitleFont to Noto Sans Display at the stock size (11 points), keeping the other standard fonts as they are"

	self useAsWindowTitleFont: 11
]

{ #category : 'defaults' }
NotoSansDisplayFonts class >> useAsWindowTitleFont: aNumber [
	"Set StandardFonts windowTitleFont to Noto Sans Display at aNumber points, keeping the other standard fonts as they are"

	self install ifFalse: [
		^ self error: 'FreeType is not available, or has not the family ' , self uiFamilyName printString ].
	StandardFonts windowTitleFont: (LogicalFont familyName: self uiFamilyName pointSize: aNumber)
]
