"
I am Noto Sans, for the UI, and Noto Sans Mono, for code (see `FontsFamilySet`):

```smalltalk
NotoSansFonts useAsDefault.
NotoSansFonts font: 12.
FontsFamilySet restorePharoDefaults.
```

My faces are static instances of the variable fonts of google/fonts (`NotoSans[wdth,wght].ttf`, `NotoSans-Italic[wdth,wght].ttf` and `NotoSansMono[wdth,wght].ttf`), at wdth 100 and wght 400 / 700, keeping their full native glyph coverage (Latin, Greek, Cyrillic, punctuation, currency...); Noto Sans Mono Italic and Bold Italic are slanted by 10 degrees for an oblique italic. All sources are licensed under the SIL Open Font License 1.1 with no Reserved Font Name; `tools/noto/build.py` builds the TTF files and `tools/embed.py` my faces from them.
"
Class {
	#name : 'NotoSansFonts',
	#superclass : 'FontsFamilySet',
	#category : 'FontsST-Noto-NotoSans',
	#package : 'FontsST-Noto',
	#tag : 'NotoSans'
}

{ #category : 'accessing' }
NotoSansFonts class >> codeFamilyName [

	^ 'Noto Sans Mono'
]

{ #category : 'accessing' }
NotoSansFonts class >> faces [

	^ {
		  NotoSansRegular.
		  NotoSansBold.
		  NotoSansItalic.
		  NotoSansBoldItalic.
		  NotoSansMonoRegular.
		  NotoSansMonoBold.
		  NotoSansMonoItalic.
		  NotoSansMonoBoldItalic }
]

{ #category : 'accessing' }
NotoSansFonts class >> license [

	^ 'SIL Open Font License 1.1 (Noto Sans and Noto Sans Mono, with no Reserved Font Name)'
]

{ #category : 'accessing' }
NotoSansFonts class >> sampleCharacters [
	"Native characters across Latin, Greek, Cyrillic, punctuation and symbols (from code points, so that the source is ASCII)"

	^ (#( 16r41 16r48 16r3BB 16r3B1 16r3A9 16r416 16r436 16r42F 16r44F 16rB1 16rD7 16rF7 16r2022 16r2026 16r2014 16r20AC 16rA3 16rA5 16rA9 16rAE 16r2122 )
		   collect: [ :each | Character value: each ]) as: String
]

{ #category : 'accessing' }
NotoSansFonts class >> uiFamilyName [

	^ 'Noto Sans'
]
