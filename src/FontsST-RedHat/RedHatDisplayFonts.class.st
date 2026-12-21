"
I am Red Hat Display, for display text, window titles or the UI, paired with Red Hat Mono for code (see `FontsFamilySet`):

```smalltalk
RedHatDisplayFonts useAsDefault.            ""UI in Red Hat Display, code in Red Hat Mono""
RedHatDisplayFonts useAsWindowTitleFont.    ""window titles in Red Hat Display 11 pt""
RedHatDisplayFonts font: 14.                ""LogicalFont of Red Hat Display 14 pt""
FontsFamilySet restorePharoDefaults.
```

My faces are static instances of `RedHatDisplay[wght].ttf`, `RedHatDisplay-Italic[wght].ttf`, `RedHatMono[wght].ttf` and `RedHatMono-Italic[wght].ttf` from google/fonts at wght 400 and 700, keeping their full native glyph coverage. Licensed under the SIL Open Font License 1.1 with no Reserved Font Name; `tools/redhat/build.py` builds the TTF files and `tools/embed.py` my faces from them.
"
Class {
	#name : 'RedHatDisplayFonts',
	#superclass : 'FontsFamilySet',
	#category : 'FontsST-RedHat-RedHatDisplay',
	#package : 'FontsST-RedHat',
	#tag : 'RedHatDisplay'
}

{ #category : 'accessing' }
RedHatDisplayFonts class >> codeFamilyName [

	^ 'Red Hat Mono'
]

{ #category : 'accessing' }
RedHatDisplayFonts class >> faces [

	^ {
		  RedHatDisplayRegular.
		  RedHatDisplayBold.
		  RedHatDisplayItalic.
		  RedHatDisplayBoldItalic.
		  RedHatMonoRegular.
		  RedHatMonoBold.
		  RedHatMonoItalic.
		  RedHatMonoBoldItalic }
]

{ #category : 'accessing' }
RedHatDisplayFonts class >> license [

	^ 'SIL Open Font License 1.1 (Red Hat Display and Red Hat Mono, with no Reserved Font Name)'
]

{ #category : 'accessing' }
RedHatDisplayFonts class >> sampleCharacters [
	"Native Latin, accented Latin, punctuation, currency and symbol characters of Red Hat (from code points, so that the source is ASCII)"

	^ RedHatTextFonts sampleCharacters
]

{ #category : 'accessing' }
RedHatDisplayFonts class >> uiFamilyName [

	^ 'Red Hat Display'
]

{ #category : 'defaults' }
RedHatDisplayFonts class >> useAsWindowTitleFont [
	"Set StandardFonts windowTitleFont to Red Hat Display at the stock size (11 points), keeping the other standard fonts as they are"

	self useAsWindowTitleFont: 11
]

{ #category : 'defaults' }
RedHatDisplayFonts class >> useAsWindowTitleFont: aNumber [
	"Set StandardFonts windowTitleFont to Red Hat Display at aNumber points, keeping the other standard fonts as they are"

	self install ifFalse: [
		^ self error: 'FreeType is not available, or has not the family ' , self uiFamilyName printString ].
	StandardFonts windowTitleFont: (LogicalFont familyName: self uiFamilyName pointSize: aNumber)
]
