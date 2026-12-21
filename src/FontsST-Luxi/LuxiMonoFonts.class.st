"
I am Luxi Mono, a monospaced family for code (or the whole UI) (see `FontsFamilySet`):

```smalltalk
LuxiMonoFonts useAsCodeFont.      ""set StandardFonts codeFont to Luxi Mono 10 pt""
LuxiMonoFonts useAsCodeFont: 12.  ""set StandardFonts codeFont to Luxi Mono 12 pt""
LuxiMonoFonts font: 10.           ""LogicalFont of Luxi Mono 10 pt""
LuxiMonoFonts useAsDefault.       ""all standard fonts in Luxi Mono""
```

My faces (`LuxiMonoRegular`, `LuxiMonoBold`, `LuxiMonoOblique`, `LuxiMonoBoldOblique`) are the unmodified static TTFs `luxim{r,b,ri,bi}.ttf` (Version 1.2) by Bigelow & Holmes Inc. and URW++ GmbH, keeping their full native Latin, Latin Extended and punctuation/currency glyph coverage. Distributed byte-for-byte unmodified under the license in `COPYRIGHT-Luxi.txt`; `tools/luxi/build.py` fetches and verifies the TTF files and `tools/embed.py` writes my faces from them.
"
Class {
	#name : 'LuxiMonoFonts',
	#superclass : 'FontsFamilySet',
	#category : 'FontsST-Luxi-LuxiMono',
	#package : 'FontsST-Luxi',
	#tag : 'LuxiMono'
}

{ #category : 'accessing' }
LuxiMonoFonts class >> codeFamilyName [

	^ 'Luxi Mono'
]

{ #category : 'accessing' }
LuxiMonoFonts class >> faces [

	^ {
		  LuxiMonoRegular.
		  LuxiMonoBold.
		  LuxiMonoOblique.
		  LuxiMonoBoldOblique }
]

{ #category : 'accessing' }
LuxiMonoFonts class >> familyNames [

	^ { self uiFamilyName }
]

{ #category : 'accessing' }
LuxiMonoFonts class >> license [

	^ 'Bigelow & Holmes Inc. and URW++ GmbH license (Luxi Mono, unmodified static TTFs; see COPYRIGHT-Luxi.txt)'
]

{ #category : 'accessing' }
LuxiMonoFonts class >> sampleCharacters [
	"Native Latin, accented Latin, punctuation and currency characters of Luxi (from code points, so that the source is ASCII)"

	^ LuxiSansFonts sampleCharacters
]

{ #category : 'accessing' }
LuxiMonoFonts class >> uiFamilyName [

	^ 'Luxi Mono'
]

{ #category : 'defaults' }
LuxiMonoFonts class >> useAsCodeFont [
	"Set StandardFonts codeFont to Luxi Mono at the stock size (10 points), keeping the other standard fonts as they are"

	self useAsCodeFont: 10
]

{ #category : 'defaults' }
LuxiMonoFonts class >> useAsCodeFont: aNumber [
	"Set StandardFonts codeFont to Luxi Mono at aNumber points, keeping the other standard fonts as they are"

	self install ifFalse: [
		^ self error: 'FreeType is not available, or has not the family ' , self codeFamilyName printString ].
	StandardFonts codeFont: (LogicalFont familyName: self codeFamilyName pointSize: aNumber)
]
