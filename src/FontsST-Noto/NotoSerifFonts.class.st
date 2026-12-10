"
I am Noto Serif, for the UI, and Noto Sans Mono, for code (see `FontsFamilySet`):

```smalltalk
NotoSerifFonts useAsDefault.
NotoSerifFonts font: 12.
FontsFamilySet restorePharoDefaults.
```

My faces are static instances of the variable fonts of google/fonts (`NotoSerif[wdth,wght].ttf`, `NotoSerif-Italic[wdth,wght].ttf` and `NotoSansMono[wdth,wght].ttf`), at wdth 100 and wght 400 / 700, keeping their full native glyph coverage; Noto Sans Mono Italic and Bold Italic are slanted by 10 degrees for an oblique italic. All sources are licensed under the SIL Open Font License 1.1 with no Reserved Font Name; `tools/noto/build.py` builds the TTF files and `tools/embed.py` my faces from them.
"
Class {
	#name : 'NotoSerifFonts',
	#superclass : 'FontsFamilySet',
	#category : 'FontsST-Noto-NotoSerif',
	#package : 'FontsST-Noto',
	#tag : 'NotoSerif'
}

{ #category : 'accessing' }
NotoSerifFonts class >> codeFamilyName [

	^ 'Noto Sans Mono'
]

{ #category : 'accessing' }
NotoSerifFonts class >> faces [

	^ {
		  NotoSerifRegular.
		  NotoSerifBold.
		  NotoSerifItalic.
		  NotoSerifBoldItalic.
		  NotoSansMonoRegular.
		  NotoSansMonoBold.
		  NotoSansMonoItalic.
		  NotoSansMonoBoldItalic }
]

{ #category : 'accessing' }
NotoSerifFonts class >> license [

	^ 'SIL Open Font License 1.1 (Noto Serif and Noto Sans Mono, with no Reserved Font Name)'
]

{ #category : 'accessing' }
NotoSerifFonts class >> sampleCharacters [
	"Native characters across Latin, Greek, Cyrillic, punctuation and symbols (from code points, so that the source is ASCII)"

	^ (#( 16r41 16r48 16r3BB 16r3B1 16r3A9 16r416 16r436 16r42F 16r44F 16rB1 16rD7 16rF7 16r2022 16r2026 16r2014 16r20AC 16rA3 16rA5 16rA9 16rAE 16r2122 )
		   collect: [ :each | Character value: each ]) as: String
]

{ #category : 'accessing' }
NotoSerifFonts class >> uiFamilyName [

	^ 'Noto Serif'
]
