"
I am Luxi Serif, for the UI, and Luxi Mono, for code (see `FontsFamilySet`):

```smalltalk
LuxiSerifFonts useAsDefault.
LuxiSerifFonts font: 12.
FontsFamilySet restorePharoDefaults.
```

My faces (`LuxiSerifRegular`, `LuxiSerifBold`, `LuxiSerifOblique`, `LuxiSerifBoldOblique` and the four `LuxiMono*` faces) are the unmodified static TTFs `luxir{r,b,ri,bi}.ttf` and `luxim{r,b,ri,bi}.ttf` (Version 1.2) by Bigelow & Holmes Inc. and URW++ GmbH, keeping their full native Latin, Latin Extended and punctuation/currency glyph coverage. Distributed byte-for-byte unmodified under the license in `COPYRIGHT-Luxi.txt`; `tools/luxi/build.py` fetches and verifies the TTF files and `tools/embed.py` writes my faces from them.
"
Class {
	#name : 'LuxiSerifFonts',
	#superclass : 'FontsFamilySet',
	#category : 'FontsST-Luxi-LuxiSerif',
	#package : 'FontsST-Luxi',
	#tag : 'LuxiSerif'
}

{ #category : 'accessing' }
LuxiSerifFonts class >> codeFamilyName [

	^ 'Luxi Mono'
]

{ #category : 'accessing' }
LuxiSerifFonts class >> faces [

	^ {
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
LuxiSerifFonts class >> license [

	^ 'Bigelow & Holmes Inc. and URW++ GmbH license (Luxi Serif and Luxi Mono, unmodified static TTFs; see COPYRIGHT-Luxi.txt)'
]

{ #category : 'accessing' }
LuxiSerifFonts class >> sampleCharacters [
	"Native Latin, accented Latin, punctuation and currency characters of Luxi (from code points, so that the source is ASCII)"

	^ LuxiSansFonts sampleCharacters
]

{ #category : 'accessing' }
LuxiSerifFonts class >> uiFamilyName [

	^ 'Luxi Serif'
]
