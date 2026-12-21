"
I am Tinos, for the UI, and Cousine, for code (see `FontsFamilySet`):

```smalltalk
TinosFonts useAsDefault.
TinosFonts font: 12.
FontsFamilySet restorePharoDefaults.
```

My faces (`TinosRegular`, `TinosBold`, `TinosItalic`, `TinosBoldItalic` and the four `Cousine*` faces) are the unmodified static TTFs of Tinos (`ofl/tinos/`, Version 1.340) and Cousine (`ofl/cousine/`, Version 1.241) from google/fonts, keeping their full native pan-script glyph coverage (Latin, Greek, Cyrillic, Hebrew, Vietnamese, arrows, mathematical operators, currency...). Licensed under the SIL Open Font License 1.1 with no Reserved Font Name; `tools/croscore/build.py` stages the TTF files and `tools/embed.py` writes my faces from them.
"
Class {
	#name : 'TinosFonts',
	#superclass : 'FontsFamilySet',
	#category : 'FontsST-Croscore-Tinos',
	#package : 'FontsST-Croscore',
	#tag : 'Tinos'
}

{ #category : 'accessing' }
TinosFonts class >> codeFamilyName [

	^ 'Cousine'
]

{ #category : 'accessing' }
TinosFonts class >> faces [

	^ {
		  TinosRegular.
		  TinosBold.
		  TinosItalic.
		  TinosBoldItalic.
		  CousineRegular.
		  CousineBold.
		  CousineItalic.
		  CousineBoldItalic }
]

{ #category : 'accessing' }
TinosFonts class >> license [

	^ 'SIL Open Font License 1.1 (Tinos and Cousine, with no Reserved Font Name)'
]

{ #category : 'accessing' }
TinosFonts class >> sampleCharacters [
	"Native characters across Latin, Greek, Cyrillic, arrows, math, punctuation and currency (from code points, so that the source is ASCII)"

	^ ArimoFonts sampleCharacters
]

{ #category : 'accessing' }
TinosFonts class >> uiFamilyName [

	^ 'Tinos'
]
