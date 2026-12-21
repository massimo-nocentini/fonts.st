"
I am Red Hat Text, for the UI, and Red Hat Mono, for code (see `FontsFamilySet`):

```smalltalk
RedHatTextFonts useAsDefault.
RedHatTextFonts useAsUIFont.
RedHatTextFonts font: 12.
FontsFamilySet restorePharoDefaults.
```

My faces are static instances of the variable fonts of google/fonts (`RedHatText[wght].ttf`, `RedHatText-Italic[wght].ttf`, `RedHatMono[wght].ttf` and `RedHatMono-Italic[wght].ttf`), at wght 400 and 700, keeping their full native Latin, Latin Extended and punctuation/currency glyph coverage. All sources are licensed under the SIL Open Font License 1.1 with no Reserved Font Name; `tools/redhat/build.py` builds the TTF files and `tools/embed.py` my faces from them.
"
Class {
	#name : 'RedHatTextFonts',
	#superclass : 'FontsFamilySet',
	#category : 'FontsST-RedHat-RedHatText',
	#package : 'FontsST-RedHat',
	#tag : 'RedHatText'
}

{ #category : 'accessing' }
RedHatTextFonts class >> codeFamilyName [

	^ 'Red Hat Mono'
]

{ #category : 'accessing' }
RedHatTextFonts class >> faces [

	^ {
		  RedHatTextRegular.
		  RedHatTextBold.
		  RedHatTextItalic.
		  RedHatTextBoldItalic.
		  RedHatMonoRegular.
		  RedHatMonoBold.
		  RedHatMonoItalic.
		  RedHatMonoBoldItalic }
]

{ #category : 'accessing' }
RedHatTextFonts class >> license [

	^ 'SIL Open Font License 1.1 (Red Hat Text and Red Hat Mono, with no Reserved Font Name)'
]

{ #category : 'accessing' }
RedHatTextFonts class >> sampleCharacters [
	"Native Latin, accented Latin, punctuation, currency and symbol characters of Red Hat (from code points, so that the source is ASCII)"

	^ (#( 16r41 16r48 16r61 16r67 16rE9 16rE8 16rE0 16rF9 16rE7 16rF1 16rDF 16rF8 16rE6 16r153 16r142 16r17E 16rB1 16rD7 16rF7 16rB5 16r2260 16r2191 16r2193 16r2022 16r2026 16r2014 16r20AC 16rA3 16rA5 16rA9 16rAE 16r2122 )
		   collect: [ :each | Character value: each ]) as: String
]

{ #category : 'accessing' }
RedHatTextFonts class >> uiFamilyName [

	^ 'Red Hat Text'
]

{ #category : 'defaults' }
RedHatTextFonts class >> useAsUIFont [
	"Set all UI standard fonts to Red Hat Text at stock sizes, keeping StandardFonts codeFont as it is"

	self install ifFalse: [
		^ self error: 'FreeType is not available, or has not the family ' , self uiFamilyName printString ].
	self standardPointSizes do: [ :each |
		each key = #codeFont: ifFalse: [
			StandardFonts
				perform: each key
				with: (LogicalFont familyName: self uiFamilyName pointSize: each value) ] ]
]
