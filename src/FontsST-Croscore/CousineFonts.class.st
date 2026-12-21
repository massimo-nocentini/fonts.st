"
I am Cousine, a monospaced family for code (or the whole UI) (see `FontsFamilySet`):

```smalltalk
CousineFonts useAsCodeFont.      ""set StandardFonts codeFont to Cousine 10 pt""
CousineFonts useAsCodeFont: 12.  ""set StandardFonts codeFont to Cousine 12 pt""
CousineFonts font: 10.           ""LogicalFont of Cousine 10 pt""
CousineFonts useAsDefault.       ""all standard fonts in Cousine""
```

My faces (`CousineRegular`, `CousineBold`, `CousineItalic`, `CousineBoldItalic`) are the unmodified static TTFs of Cousine (`ofl/cousine/`, Version 1.241) from google/fonts, keeping their full native pan-script glyph coverage (Latin, Greek, Cyrillic, Hebrew, Vietnamese, arrows, mathematical operators, currency...). Licensed under the SIL Open Font License 1.1 with no Reserved Font Name; `tools/croscore/build.py` stages the TTF files and `tools/embed.py` writes my faces from them.
"
Class {
	#name : 'CousineFonts',
	#superclass : 'FontsFamilySet',
	#category : 'FontsST-Croscore-Cousine',
	#package : 'FontsST-Croscore',
	#tag : 'Cousine'
}

{ #category : 'accessing' }
CousineFonts class >> codeFamilyName [

	^ 'Cousine'
]

{ #category : 'accessing' }
CousineFonts class >> faces [

	^ {
		  CousineRegular.
		  CousineBold.
		  CousineItalic.
		  CousineBoldItalic }
]

{ #category : 'accessing' }
CousineFonts class >> familyNames [

	^ { self uiFamilyName }
]

{ #category : 'accessing' }
CousineFonts class >> license [

	^ 'SIL Open Font License 1.1 (Cousine, with no Reserved Font Name)'
]

{ #category : 'accessing' }
CousineFonts class >> sampleCharacters [
	"Native characters across Latin, Greek, Cyrillic, arrows, math, punctuation and currency (from code points, so that the source is ASCII)"

	^ ArimoFonts sampleCharacters
]

{ #category : 'accessing' }
CousineFonts class >> uiFamilyName [

	^ 'Cousine'
]

{ #category : 'defaults' }
CousineFonts class >> useAsCodeFont [
	"Set StandardFonts codeFont to Cousine at the stock size (10 points), keeping the other standard fonts as they are"

	self useAsCodeFont: 10
]

{ #category : 'defaults' }
CousineFonts class >> useAsCodeFont: aNumber [
	"Set StandardFonts codeFont to Cousine at aNumber points, keeping the other standard fonts as they are"

	self install ifFalse: [
		^ self error: 'FreeType is not available, or has not the family ' , self codeFamilyName printString ].
	StandardFonts codeFont: (LogicalFont familyName: self codeFamilyName pointSize: aNumber)
]
