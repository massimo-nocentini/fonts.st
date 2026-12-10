"
I am Noto Sans Symbols, paired with Noto Sans Mono for code (see `FontsFamilySet`):

```smalltalk
NotoSansSymbolsFonts install.     ""install Noto Sans Symbols (Regular and Bold) into FreeType""
NotoSansSymbolsFonts font: 12.    ""LogicalFont of Noto Sans Symbols 12 pt""
NotoSansSymbolsFonts boldFont: 12.
```

My faces are static instances of `NotoSansSymbols[wght].ttf` from google/fonts at wght 400 and 700 (Regular and Bold; Noto Sans Symbols has no italic), keeping its full native symbol and ASCII glyph coverage, paired with Noto Sans Mono. Licensed under the SIL Open Font License 1.1 with no Reserved Font Name; `tools/noto/build.py` builds the TTF files and `tools/embed.py` my faces from them.
"
Class {
	#name : 'NotoSansSymbolsFonts',
	#superclass : 'FontsFamilySet',
	#category : 'FontsST-Noto-NotoSansSymbols',
	#package : 'FontsST-Noto',
	#tag : 'NotoSansSymbols'
}

{ #category : 'accessing' }
NotoSansSymbolsFonts class >> codeFamilyName [

	^ 'Noto Sans Mono'
]

{ #category : 'accessing' }
NotoSansSymbolsFonts class >> faces [

	^ {
		  NotoSansSymbolsRegular.
		  NotoSansSymbolsBold.
		  NotoSansMonoRegular.
		  NotoSansMonoBold.
		  NotoSansMonoItalic.
		  NotoSansMonoBoldItalic }
]

{ #category : 'accessing' }
NotoSansSymbolsFonts class >> license [

	^ 'SIL Open Font License 1.1 (Noto Sans Symbols and Noto Sans Mono, with no Reserved Font Name)'
]

{ #category : 'accessing' }
NotoSansSymbolsFonts class >> sampleCharacters [
	"Native arrows, technical, geometric and musical symbols of Noto Sans Symbols (from code points, so that the source is ASCII)"

	^ (#( 16r2190 16r2191 16r2192 16r2193 16r2194 16r2195 16r2212 16r2300 16r2302 16r2303 16r2304 16r2308 16r2309 16r230A 16r230B 16r2312 16r266A 16r266B )
		   collect: [ :each | Character value: each ]) as: String
]

{ #category : 'accessing' }
NotoSansSymbolsFonts class >> uiFamilyName [

	^ 'Noto Sans Symbols'
]
