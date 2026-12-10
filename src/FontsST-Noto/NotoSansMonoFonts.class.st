"
I am Noto Sans Mono, a monospaced family for code (or the whole UI) (see `FontsFamilySet`):

```smalltalk
NotoSansMonoFonts useAsCodeFont.      ""set StandardFonts codeFont to Noto Sans Mono 10 pt""
NotoSansMonoFonts useAsCodeFont: 12.  ""set StandardFonts codeFont to Noto Sans Mono 12 pt""
NotoSansMonoFonts font: 10.           ""LogicalFont of Noto Sans Mono 10 pt""
NotoSansMonoFonts useAsDefault.       ""all standard fonts in Noto Sans Mono""
```

My faces are static instances of `NotoSansMono[wdth,wght].ttf` from google/fonts at wdth 100 and wght 400 / 700, keeping their full native glyph coverage (Latin, Greek, Cyrillic, arrows, mathematical operators...), with Italic and Bold Italic slanted by 10 degrees about half the x-height for an oblique italic while preserving the fixed-pitch advances. Licensed under the SIL Open Font License 1.1 with no Reserved Font Name; `tools/noto/build.py` builds the TTF files and `tools/embed.py` my faces from them.
"
Class {
	#name : 'NotoSansMonoFonts',
	#superclass : 'FontsFamilySet',
	#category : 'FontsST-Noto-NotoSansMono',
	#package : 'FontsST-Noto',
	#tag : 'NotoSansMono'
}

{ #category : 'accessing' }
NotoSansMonoFonts class >> codeFamilyName [

	^ 'Noto Sans Mono'
]

{ #category : 'accessing' }
NotoSansMonoFonts class >> faces [

	^ {
		  NotoSansMonoRegular.
		  NotoSansMonoBold.
		  NotoSansMonoItalic.
		  NotoSansMonoBoldItalic }
]

{ #category : 'accessing' }
NotoSansMonoFonts class >> familyNames [

	^ { self uiFamilyName }
]

{ #category : 'accessing' }
NotoSansMonoFonts class >> license [

	^ 'SIL Open Font License 1.1 (Noto Sans Mono, with no Reserved Font Name)'
]

{ #category : 'accessing' }
NotoSansMonoFonts class >> sampleCharacters [
	"Native characters across Latin, Greek, Cyrillic, arrows and mathematical operators (from code points, so that the source is ASCII)"

	^ (#( 16r41 16r48 16r3BB 16r3B1 16r3A9 16r416 16r436 16r42F 16r44F 16r2192 16r2190 16r2191 16r2193 16r2200 16r2203 16r2264 16r2265 16r2260 16rB1 16rD7 16rF7 16r2022 16r2026 )
		   collect: [ :each | Character value: each ]) as: String
]

{ #category : 'accessing' }
NotoSansMonoFonts class >> uiFamilyName [

	^ 'Noto Sans Mono'
]

{ #category : 'defaults' }
NotoSansMonoFonts class >> useAsCodeFont [
	"Set StandardFonts codeFont to Noto Sans Mono at the stock size (10 points), keeping the other standard fonts as they are"

	self useAsCodeFont: 10
]

{ #category : 'defaults' }
NotoSansMonoFonts class >> useAsCodeFont: aNumber [
	"Set StandardFonts codeFont to Noto Sans Mono at aNumber points, keeping the other standard fonts as they are"

	self install ifFalse: [
		^ self error: 'FreeType is not available, or has not the family ' , self codeFamilyName printString ].
	StandardFonts codeFont: (LogicalFont familyName: self codeFamilyName pointSize: aNumber)
]
