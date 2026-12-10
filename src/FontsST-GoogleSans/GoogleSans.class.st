"
I am Google Sans, for the UI, paired with Google Sans Code for code (see `FontsFamilySet`):

```smalltalk
GoogleSans useAsDefault.
GoogleSans font: 12.
GoogleSans boldFont: 12.
FontsFamilySet restorePharoDefaults.
```

My faces are static instances of `GoogleSans[GRAD,opsz,wght].ttf` and `GoogleSans-Italic[GRAD,opsz,wght].ttf` from google/fonts at opsz 18, GRAD 0 and wght 400 / 700, keeping their full native glyph coverage (Latin, Greek, Cyrillic, Arabic, Hebrew, Devanagari, Thai, arrows, mathematical operators, check marks...), paired with Google Sans Code. Licensed under the SIL Open Font License 1.1 with no Reserved Font Name; `tools/google-sans/build.py` builds the TTF files and `tools/embed.py` my faces from them.
"
Class {
	#name : 'GoogleSans',
	#superclass : 'FontsFamilySet',
	#category : 'FontsST-GoogleSans-GoogleSans',
	#package : 'FontsST-GoogleSans',
	#tag : 'GoogleSans'
}

{ #category : 'accessing' }
GoogleSans class >> codeFamilyName [

	^ 'Google Sans Code'
]

{ #category : 'accessing' }
GoogleSans class >> faces [

	^ {
		  GoogleSansRegular.
		  GoogleSansBold.
		  GoogleSansItalic.
		  GoogleSansBoldItalic.
		  GoogleSansCodeRegular.
		  GoogleSansCodeBold.
		  GoogleSansCodeItalic.
		  GoogleSansCodeBoldItalic }
]

{ #category : 'accessing' }
GoogleSans class >> license [

	^ 'SIL Open Font License 1.1 (Google Sans and Google Sans Code, with no Reserved Font Name)'
]

{ #category : 'accessing' }
GoogleSans class >> sampleCharacters [
	"Native characters of Google Sans across Latin, Greek, Cyrillic, arrows, math and symbols (from code points, so that the source is ASCII)"

	^ (#( 16r41 16r48 16r3BB 16r3B1 16r3A9 16r416 16r436 16r42F 16r44F 16r2192 16r2190 16r2191 16r2193 16r2264 16r2265 16r2260 16r221E 16r2211 16r221A 16rB1 16rD7 16rF7 16r2022 16r2026 16r2713 16r20AC 16rA3 16rA5 )
		   collect: [ :each | Character value: each ]) as: String
]

{ #category : 'accessing' }
GoogleSans class >> uiFamilyName [

	^ 'Google Sans'
]
