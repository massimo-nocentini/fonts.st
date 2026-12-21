"
I am Red Hat Mono, a monospaced family for code (or the whole UI) (see `FontsFamilySet`):

```smalltalk
RedHatMonoFonts useAsCodeFont.      ""set StandardFonts codeFont to Red Hat Mono 10 pt""
RedHatMonoFonts useAsCodeFont: 12.  ""set StandardFonts codeFont to Red Hat Mono 12 pt""
RedHatMonoFonts font: 10.           ""LogicalFont of Red Hat Mono 10 pt""
RedHatMonoFonts useAsDefault.       ""all standard fonts in Red Hat Mono""
```

My faces are static instances of `RedHatMono[wght].ttf` and `RedHatMono-Italic[wght].ttf` from google/fonts at wght 400 and 700, keeping their full native glyph coverage. Licensed under the SIL Open Font License 1.1 with no Reserved Font Name; `tools/redhat/build.py` builds the TTF files and `tools/embed.py` my faces from them.
"
Class {
	#name : 'RedHatMonoFonts',
	#superclass : 'FontsFamilySet',
	#category : 'FontsST-RedHat-RedHatMono',
	#package : 'FontsST-RedHat',
	#tag : 'RedHatMono'
}

{ #category : 'accessing' }
RedHatMonoFonts class >> codeFamilyName [

	^ 'Red Hat Mono'
]

{ #category : 'accessing' }
RedHatMonoFonts class >> faces [

	^ {
		  RedHatMonoRegular.
		  RedHatMonoBold.
		  RedHatMonoItalic.
		  RedHatMonoBoldItalic }
]

{ #category : 'accessing' }
RedHatMonoFonts class >> familyNames [

	^ { self uiFamilyName }
]

{ #category : 'accessing' }
RedHatMonoFonts class >> license [

	^ 'SIL Open Font License 1.1 (Red Hat Mono, with no Reserved Font Name)'
]

{ #category : 'accessing' }
RedHatMonoFonts class >> sampleCharacters [
	"Native Latin, accented Latin, punctuation, currency and symbol characters of Red Hat (from code points, so that the source is ASCII)"

	^ RedHatTextFonts sampleCharacters
]

{ #category : 'accessing' }
RedHatMonoFonts class >> uiFamilyName [

	^ 'Red Hat Mono'
]

{ #category : 'defaults' }
RedHatMonoFonts class >> useAsCodeFont [
	"Set StandardFonts codeFont to Red Hat Mono at the stock size (10 points), keeping the other standard fonts as they are"

	self useAsCodeFont: 10
]

{ #category : 'defaults' }
RedHatMonoFonts class >> useAsCodeFont: aNumber [
	"Set StandardFonts codeFont to Red Hat Mono at aNumber points, keeping the other standard fonts as they are"

	self install ifFalse: [
		^ self error: 'FreeType is not available, or has not the family ' , self codeFamilyName printString ].
	StandardFonts codeFont: (LogicalFont familyName: self codeFamilyName pointSize: aNumber)
]
