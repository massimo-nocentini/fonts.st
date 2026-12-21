"
I am Luxi Sans, for the UI, and Luxi Mono, for code (see `FontsFamilySet`):

```smalltalk
LuxiSansFonts useAsDefault.
LuxiSansFonts useAsUIFont.
LuxiSansFonts useAsWindowTitleFont.
LuxiSansFonts font: 12.
FontsFamilySet restorePharoDefaults.
```

My faces (`LuxiSansRegular`, `LuxiSansBold`, `LuxiSansOblique`, `LuxiSansBoldOblique` and the four `LuxiMono*` faces) are the unmodified static TTFs `luxis{r,b,ri,bi}.ttf` and `luxim{r,b,ri,bi}.ttf` (Version 1.2) by Bigelow & Holmes Inc. and URW++ GmbH, keeping their full native Latin, Latin Extended and punctuation/currency glyph coverage. Distributed byte-for-byte unmodified under the license in `COPYRIGHT-Luxi.txt`; `tools/luxi/build.py` fetches and verifies the TTF files and `tools/embed.py` writes my faces from them.
"
Class {
	#name : 'LuxiSansFonts',
	#superclass : 'FontsFamilySet',
	#category : 'FontsST-Luxi-LuxiSans',
	#package : 'FontsST-Luxi',
	#tag : 'LuxiSans'
}

{ #category : 'accessing' }
LuxiSansFonts class >> codeFamilyName [

	^ 'Luxi Mono'
]

{ #category : 'accessing' }
LuxiSansFonts class >> faces [

	^ {
		  LuxiSansRegular.
		  LuxiSansBold.
		  LuxiSansOblique.
		  LuxiSansBoldOblique.
		  LuxiMonoRegular.
		  LuxiMonoBold.
		  LuxiMonoOblique.
		  LuxiMonoBoldOblique }
]

{ #category : 'accessing' }
LuxiSansFonts class >> license [

	^ 'Bigelow & Holmes Inc. and URW++ GmbH license (Luxi Sans and Luxi Mono, unmodified static TTFs; see COPYRIGHT-Luxi.txt)'
]

{ #category : 'accessing' }
LuxiSansFonts class >> sampleCharacters [
	"Native Latin, accented Latin, punctuation and currency characters of Luxi (from code points, so that the source is ASCII)"

	^ (#( 16r41 16r48 16r61 16r67 16rE9 16rE8 16rE0 16rF9 16rE7 16rF1 16rDF 16rF8 16rE6 16r153 16r142 16r17E 16rB1 16rD7 16rF7 16rB5 16r2022 16r2026 16r2014 16r20AC 16rA3 16rA5 16rA9 16rAE 16r2122 )
		   collect: [ :each | Character value: each ]) as: String
]

{ #category : 'accessing' }
LuxiSansFonts class >> uiFamilyName [

	^ 'Luxi Sans'
]

{ #category : 'defaults' }
LuxiSansFonts class >> useAsUIFont [
	"Set all UI standard fonts to Luxi Sans at stock sizes, keeping StandardFonts codeFont as it is"

	self install ifFalse: [
		^ self error: 'FreeType is not available, or has not the family ' , self uiFamilyName printString ].
	self standardPointSizes do: [ :each |
		each key = #codeFont: ifFalse: [
			StandardFonts
				perform: each key
				with: (LogicalFont familyName: self uiFamilyName pointSize: each value) ] ]
]

{ #category : 'defaults' }
LuxiSansFonts class >> useAsWindowTitleFont [
	"Set StandardFonts windowTitleFont to Luxi Sans at the stock size (11 points), keeping the other standard fonts as they are"

	self useAsWindowTitleFont: 11
]

{ #category : 'defaults' }
LuxiSansFonts class >> useAsWindowTitleFont: aNumber [
	"Set StandardFonts windowTitleFont to Luxi Sans at aNumber points, keeping the other standard fonts as they are"

	self install ifFalse: [
		^ self error: 'FreeType is not available, or has not the family ' , self uiFamilyName printString ].
	StandardFonts windowTitleFont: (LogicalFont familyName: self uiFamilyName pointSize: aNumber)
]
