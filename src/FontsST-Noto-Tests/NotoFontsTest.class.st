"
I test `FontsST-Noto` (`NotoFonts`, `NotoSansFonts`, `NotoSerifFonts`, `NotoSansMonoFonts`, `NotoSansDisplayFonts`, `NotoSansSymbolsFonts`) and the 18 embedded static Noto faces: the embedded files, the families and styles in the FreeType font provider, the direct font accessors, setting and restoring standard fonts, monospace widths of Noto Sans Mono, and native glyph rendering. I put the standard fonts back after each test. Without FreeType, the tests that need it skip.
"
Class {
	#name : 'NotoFontsTest',
	#superclass : 'TestCase',
	#instVars : [
		'standardFonts'
	],
	#category : 'FontsST-Noto-Tests',
	#package : 'FontsST-Noto-Tests'
}

{ #category : 'helpers' }
NotoFontsTest >> fontFamily: aString weight: weight slant: slant [
	"The FreeTypeFont that draws the family at 24 points"

	^ (LogicalFont
		   familyName: aString
		   pointSize: 24
		   stretchValue: LogicalFont stretchRegular
		   weightValue: weight
		   slantValue: slant) realFont
]

{ #category : 'helpers' }
NotoFontsTest >> formOf: aString font: aFont [
	"aString drawn in black on white"

	| form |
	form := Form extent: 96 @ 64 depth: 32.
	form fillWhite.
	form getCanvas drawString: aString at: 8 @ 8 font: aFont color: Color black.
	^ form
]

{ #category : 'helpers' }
NotoFontsTest >> missingCharacter [
	"A character of the private use area, which no face of the Noto set has"

	^ Character value: 16rE100
]

{ #category : 'running' }
NotoFontsTest >> defaultTimeLimit [
	"Pure-Smalltalk GZip decompression and SHA256 over the 18 Noto faces can exceed the 10 s default watchdog"

	^ 60 seconds
]

{ #category : 'running' }
NotoFontsTest >> setUp [

	super setUp.
	standardFonts := FontsFamilySet standardPointSizes collect: [ :each |
		                 each key -> (StandardFonts perform: each key allButLast asSymbol) ]
]

{ #category : 'helpers' }
NotoFontsTest >> skipWithoutFreeType [

	NotoSansFonts isFreeTypeAvailable ifFalse: [ self skip: 'FreeType is not available' ]
]

{ #category : 'running' }
NotoFontsTest >> tearDown [

	standardFonts do: [ :each | StandardFonts perform: each key with: each value ].
	super tearDown
]

{ #category : 'tests' }
NotoFontsTest >> testAllSets [

	NotoFonts sets do: [ :each |
		self assert: (FontsFamilySet allSets includes: each).
		self assert: (FontsFamilySet named: each uiFamilyName) equals: each ].
	self assert: NotoFonts familyNames equals: #( 'Noto Sans' 'Noto Serif' 'Noto Sans Mono' 'Noto Sans Display' 'Noto Sans Symbols' ).
	self assert: NotoSansFonts familyNames equals: #( 'Noto Sans' 'Noto Sans Mono' ).
	self assert: NotoSerifFonts familyNames equals: #( 'Noto Serif' 'Noto Sans Mono' ).
	self assert: NotoSansMonoFonts familyNames equals: #( 'Noto Sans Mono' ).
	self assert: NotoSansDisplayFonts familyNames equals: #( 'Noto Sans Display' 'Noto Sans Mono' ).
	self assert: NotoSansSymbolsFonts familyNames equals: #( 'Noto Sans Symbols' 'Noto Sans Mono' )
]

{ #category : 'tests' }
NotoFontsTest >> testEmbeddedFiles [
	"Each of the 18 faces decompresses into its file, whose size and SHA256 it knows"

	self assert: NotoFonts faces size equals: 18.
	NotoFonts faces do: [ :each |
		self assert: (each inheritsFrom: FontsEmbeddedFace).
		self assert: (each inheritsFrom: EmbeddedFreeTypeFontDescription).
		self deny: each isAbstract.
		self assert: each canBeInstalled.
		self assert: each isIntact.
		self assert: each fontContents size equals: each fontSize.
		self assert: (each originalFileName endsWith: '.ttf') ]
]

{ #category : 'tests' }
NotoFontsTest >> testFaces [
	"Every weight and slant of each family resolves to its real embedded face, not simulated"

	self skipWithoutFreeType.
	NotoFonts install.
	#( 'Noto Sans' 'Noto Serif' 'Noto Sans Mono' 'Noto Sans Display' ) do: [ :name |
		{
			{ LogicalFont weightRegular. 0. 'Regular' }.
			{ LogicalFont weightBold. 0. 'Bold' }.
			{ LogicalFont weightRegular. LogicalFont slantItalic. 'Italic' }.
			{ LogicalFont weightBold. LogicalFont slantItalic. 'Bold Italic' } } do: [ :each |
			| font |
			font := self fontFamily: name weight: each first slant: each second.
			self assert: (font isKindOf: FreeTypeFont).
			self assert: font familyName equals: name.
			self assert: font face styleName equals: each third.
			self deny: font isSimulatedStyle ] ].
	{
		{ LogicalFont weightRegular. 0. 'Regular' }.
		{ LogicalFont weightBold. 0. 'Bold' } } do: [ :each |
		| font |
		font := self fontFamily: 'Noto Sans Symbols' weight: each first slant: each second.
		self assert: (font isKindOf: FreeTypeFont).
		self assert: font familyName equals: 'Noto Sans Symbols'.
		self assert: font face styleName equals: each third.
		self deny: font isSimulatedStyle ]
]

{ #category : 'tests' }
NotoFontsTest >> testFamiliesAndStyles [
	"All five families, with their real non-simulated styles"

	self skipWithoutFreeType.
	self assert: NotoFonts install.
	self assert: NotoFonts isInstalled.
	#( 'Noto Sans' 'Noto Serif' 'Noto Sans Mono' 'Noto Sans Display' ) do: [ :name |
		| family styles |
		family := FreeTypeFontProvider current families at: name.
		styles := (family members reject: [ :each | each isSimulatedStyle ]) collect: [ :each | each styleName ].
		self assert: styles asSet equals: #( 'Regular' 'Bold' 'Italic' 'Bold Italic' ) asSet ].
	self
		assert: (((FreeTypeFontProvider current families at: 'Noto Sans Symbols') members
				  reject: [ :each | each isSimulatedStyle ]) collect: [ :each | each styleName ]) asSet
		equals: #( 'Regular' 'Bold' ) asSet
]

{ #category : 'tests' }
NotoFontsTest >> testFontAccessors [
	"The facade loading messages answer LogicalFonts backed by the embedded FreeType faces"

	self skipWithoutFreeType.
	{
		{ NotoFonts notoSans. 'Noto Sans'. 10. 'Regular' }.
		{ NotoFonts notoSans: 12. 'Noto Sans'. 12. 'Regular' }.
		{ NotoFonts notoSerif: 12. 'Noto Serif'. 12. 'Regular' }.
		{ NotoFonts notoSansMono: 10. 'Noto Sans Mono'. 10. 'Regular' }.
		{ NotoFonts notoSansDisplay: 14. 'Noto Sans Display'. 14. 'Regular' }.
		{ NotoFonts notoSansSymbols: 12. 'Noto Sans Symbols'. 12. 'Regular' }.
		{ NotoSansFonts boldFont: 12. 'Noto Sans'. 12. 'Bold' }.
		{ NotoSerifFonts italicFont: 12. 'Noto Serif'. 12. 'Italic' }.
		{ NotoSansDisplayFonts boldItalicFont: 14. 'Noto Sans Display'. 14. 'Bold Italic' }.
		{ NotoSansSymbolsFonts boldFont: 12. 'Noto Sans Symbols'. 12. 'Bold' }.
		{ NotoSansFonts codeFont: 10. 'Noto Sans Mono'. 10. 'Regular' } } do: [ :spec |
		| font |
		font := spec first.
		self assert: font familyName equals: spec second.
		self assert: font pointSize equals: spec third.
		self assert: (font realFont isKindOf: FreeTypeFont).
		self assert: font realFont familyName equals: spec second.
		self assert: font realFont face styleName equals: spec fourth.
		self deny: font realFont isSimulatedStyle ]
]

{ #category : 'tests' }
NotoFontsTest >> testGlyphsOfTheSampleCharacters [
	"Every face draws its family's native sample characters (not as the missing-glyph box or blank)"

	self skipWithoutFreeType.
	NotoFonts install.
	{
		{ NotoSansFonts. #( #( 400 0 ) #( 700 0 ) #( 400 1 ) #( 700 1 ) ) }.
		{ NotoSerifFonts. #( #( 400 0 ) #( 700 0 ) #( 400 1 ) #( 700 1 ) ) }.
		{ NotoSansMonoFonts. #( #( 400 0 ) #( 700 0 ) #( 400 1 ) #( 700 1 ) ) }.
		{ NotoSansDisplayFonts. #( #( 400 0 ) #( 700 0 ) #( 400 1 ) #( 700 1 ) ) }.
		{ NotoSansSymbolsFonts. #( #( 400 0 ) #( 700 0 ) ) } } do: [ :pair |
		| set name |
		set := pair first.
		name := set uiFamilyName.
		pair second do: [ :style |
			| font missing |
			font := self
				        fontFamily: name
				        weight: style first
				        slant: (style second = 1 ifTrue: [ LogicalFont slantItalic ] ifFalse: [ 0 ]).
			missing := (self formOf: (String with: self missingCharacter) font: font) bits.
			self
				assert: (font face ffiGetCharIndex: self missingCharacter asInteger) = 0
				description: [ font printString , ' has a glyph for U+E100' ].
			set sampleCharacters do: [ :character |
				| bits where |
				where := [ font printString , ' (' , name , ' ' , style printString , ') U+'
				         , (character asInteger printStringBase: 16) ].
				self
					deny: (font face ffiGetCharIndex: character asInteger) = 0
					description: [ where value , ': no glyph' ].
				bits := (self formOf: (String with: character) font: font) bits.
				self deny: bits = missing description: [ where value , ': drawn as the missing glyph' ].
				self
					assert: (bits anySatisfy: [ :pixel | (pixel bitAnd: 16rFFFFFF) ~= 16rFFFFFF ])
					description: [ where value , ': drawn blank' ] ] ] ]
]

{ #category : 'tests' }
NotoFontsTest >> testInstallSharesTheBytes [
	"The FreeType font provider holds the bytes of each face, not a copy of them"

	self skipWithoutFreeType.
	NotoFonts install.
	NotoFonts faces do: [ :each |
		self deny: each embeddedFileInfos isEmpty.
		each embeddedFileInfos do: [ :info | self assert: info fileContents identicalTo: each fontContents ] ]
]

{ #category : 'tests' }
NotoFontsTest >> testInstallSurvivesAnUpdate [
	"Each startup of the image puts the embedded faces in again, keeping all five families"

	self skipWithoutFreeType.
	FreeTypeFontProvider current updateEmbeddedFreeTypeFonts.
	self assert: NotoFonts isInstalled.
	self assert: (NotoFonts faces allSatisfy: [ :each | EmbeddedFreeTypeFontDescription allSubclasses includes: each ])
]

{ #category : 'tests' }
NotoFontsTest >> testKeptFacesOutliveTheirFonts [
	"The race that FontsEmbeddedFace keeps its FreeType face against (see GoogleSansFontsTest)"

	| done faces |
	self skipWithoutFreeType.
	NotoFonts install.
	faces := Dictionary new.
	done := Semaphore new.
	NotoFonts faces do: [ :each | self assert: each freeTypeFace notNil ].
	LogicalFont allInstancesDo: [ :each | each clearRealFont ].
	[
	Smalltalk garbageCollect.
	NotoFonts faces do: [ :each |
		faces at: each put: ((FreeTypeFace fromBytes: each fontContents index: 0)
				 validate;
				 yourself) ].
	[
	(Delay forMilliseconds: 100) wait.
	done signal ] forkAt: Processor userSchedulingPriority ] forkAt: Processor timingPriority - 1.
	done wait.
	faces keysAndValuesDo: [ :class :face |
		self assert: face identicalTo: class freeTypeFace.
		self
			deny: (face ffiGetCharIndex: 16r41) = 0
			description: [ class name , ': no glyph for U+0041 once the finalizers have run' ] ]
]

{ #category : 'tests' }
NotoFontsTest >> testMonoFontIsMonospaced [
	"Every ASCII character across Regular, Bold, Italic and Bold Italic of Noto Sans Mono has one width"

	self skipWithoutFreeType.
	NotoSansMonoFonts install.
	#( #( 400 0 ) #( 700 0 ) #( 400 1 ) #( 700 1 ) ) do: [ :style |
		| font width |
		font := self
			        fontFamily: 'Noto Sans Mono'
			        weight: style first
			        slant: (style second = 1 ifTrue: [ LogicalFont slantItalic ] ifFalse: [ 0 ]).
		width := font widthOf: $M.
		self assert: width > 0.
		'il.W_019()[]{}+-=<>' do: [ :each |
			self assert: (font widthOf: each) equals: width ] ]
]

{ #category : 'tests' }
NotoFontsTest >> testUseAsDefaultAndSpecificRoles [

	self skipWithoutFreeType.
	NotoFonts useAsDefault.
	self assert: NotoSansFonts isDefault.
	self assert: FontsFamilySet inUse equals: NotoSansFonts.
	self assert: StandardFonts defaultFont familyName equals: 'Noto Sans'.
	self assert: StandardFonts codeFont familyName equals: 'Noto Sans Mono'.

	NotoFonts useSerifAsDefault.
	self assert: NotoSerifFonts isDefault.
	self assert: FontsFamilySet inUse equals: NotoSerifFonts.
	self assert: StandardFonts defaultFont familyName equals: 'Noto Serif'.
	self assert: StandardFonts codeFont familyName equals: 'Noto Sans Mono'.

	NotoFonts useDisplayAsDefault.
	self assert: NotoSansDisplayFonts isDefault.
	self assert: FontsFamilySet inUse equals: NotoSansDisplayFonts.
	self assert: StandardFonts defaultFont familyName equals: 'Noto Sans Display'.

	FontsFamilySet restorePharoDefaults.
	self assert: FontsFamilySet inUse isNil.
	NotoSansMonoFonts useAsCodeFont.
	self assert: StandardFonts codeFont familyName equals: 'Noto Sans Mono'.
	self assert: StandardFonts defaultFont familyName equals: 'Source Sans Pro'.

	NotoSansDisplayFonts useAsWindowTitleFont.
	self assert: StandardFonts windowTitleFont familyName equals: 'Noto Sans Display'.
	self assert: StandardFonts windowTitleFont pointSize equals: 11
]
