"
I am Arimo, for the UI, and Cousine, for code (see `FontsFamilySet`):

```smalltalk
ArimoFonts useAsDefault.
ArimoFonts useAsUIFont.
ArimoFonts font: 12.
FontsFamilySet restorePharoDefaults.
```

My Arimo faces are static instances of the variable fonts of google/fonts (`Arimo[wght].ttf` and `Arimo-Italic[wght].ttf`) at wght 400 and 700, paired with the four unmodified static TTF faces of Cousine (`ofl/cousine/`), keeping their full native pan-script glyph coverage (Latin, Greek, Cyrillic, Hebrew, Vietnamese, arrows, mathematical operators, currency...). All sources are licensed under the SIL Open Font License 1.1 with no Reserved Font Name; `tools/croscore/build.py` builds and stages the TTF files and `tools/embed.py` writes my faces from them.
"
Class {
	#name : 'ArimoFonts',
	#superclass : 'FontsFamilySet',
	#category : 'FontsST-Croscore-Arimo',
	#package : 'FontsST-Croscore',
	#tag : 'Arimo'
}

{ #category : 'accessing' }
ArimoFonts class >> codeFamilyName [

	^ 'Cousine'
]

{ #category : 'accessing' }
ArimoFonts class >> faces [

	^ {
		  ArimoRegular.
		  ArimoBold.
		  ArimoItalic.
		  ArimoBoldItalic.
		  CousineRegular.
		  CousineBold.
		  CousineItalic.
		  CousineBoldItalic }
]

{ #category : 'accessing' }
ArimoFonts class >> license [

	^ 'SIL Open Font License 1.1 (Arimo and Cousine, with no Reserved Font Name)'
]

{ #category : 'accessing' }
ArimoFonts class >> sampleCharacters [
	"Native characters across Latin, Greek, Cyrillic, arrows, math, punctuation and currency (from code points, so that the source is ASCII)"

	^ (#( 16r41 16r48 16r3BB 16r3B1 16r3A9 16r416 16r436 16r42F 16r44F 16r2192 16r2190 16r2191 16r2193 16r2264 16r2265 16r2260 16r221E 16r2211 16r221A 16rB1 16rD7 16rF7 16r2022 16r2026 16r2014 16r20AC 16rA3 16rA5 16rA9 16rAE 16r2122 )
		   collect: [ :each | Character value: each ]) as: String
]

{ #category : 'accessing' }
ArimoFonts class >> uiFamilyName [

	^ 'Arimo'
]

{ #category : 'defaults' }
ArimoFonts class >> useAsUIFont [
	"Set all UI standard fonts to Arimo at stock sizes, keeping StandardFonts codeFont as it is"

	self install ifFalse: [
		^ self error: 'FreeType is not available, or has not the family ' , self uiFamilyName printString ].
	self standardPointSizes do: [ :each |
		each key = #codeFont: ifFalse: [
			StandardFonts
				perform: each key
				with: (LogicalFont familyName: self uiFamilyName pointSize: each value) ] ]
]
