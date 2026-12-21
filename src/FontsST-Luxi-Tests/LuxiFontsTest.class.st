"
I test `FontsST-Luxi` (`LuxiFonts`, `LuxiSansFonts`, `LuxiSerifFonts`, `LuxiMonoFonts`) and the 12 unmodified embedded static Luxi faces: the embedded files and their exact upstream filenames, sizes and SHA256 digests, the three families and their non-simulated styles (`Regular`, `Bold`, `Oblique`, `Bold Oblique`) in the FreeType font provider, the direct font accessors, setting and restoring standard fonts, monospace widths of Luxi Mono, and native Latin glyph rendering. I put the standard fonts back after each test. Without FreeType, the tests that need it skip.
"
Class {
	#name : 'LuxiFontsTest',
	#superclass : 'TestCase',
	#instVars : [
		'standardFonts'
	],
	#category : 'FontsST-Luxi-Tests',
	#package : 'FontsST-Luxi-Tests'
}

{ #category : 'running' }
LuxiFontsTest >> defaultTimeLimit [

	^ 60 seconds
]

{ #category : 'helpers' }
LuxiFontsTest >> fontFamily: aString weight: weight slant: slant [
	"The FreeTypeFont that draws the family at 24 points"

	^ (LogicalFont
		   familyName: aString
		   pointSize: 24
		   stretchValue: LogicalFont stretchRegular
		   weightValue: weight
		   slantValue: slant) realFont
]

{ #category : 'helpers' }
LuxiFontsTest >> formOf: aString font: aFont [
	"aString drawn in black on white"

	| form |
	form := Form extent: 96 @ 64 depth: 32.
	form fillWhite.
	form getCanvas drawString: aString at: 8 @ 8 font: aFont color: Color black.
	^ form
]

{ #category : 'helpers' }
LuxiFontsTest >> missingCharacter [
	"A character of the private use area, which no face of the Luxi set has"

	^ Character value: 16rE100
]

{ #category : 'running' }
LuxiFontsTest >> setUp [

	super setUp.
	standardFonts := FontsFamilySet standardPointSizes collect: [ :each |
		                 each key -> (StandardFonts perform: each key allButLast asSymbol) ]
]

{ #category : 'helpers' }
LuxiFontsTest >> skipWithoutFreeType [

	LuxiSansFonts isFreeTypeAvailable ifFalse: [ self skip: 'FreeType is not available' ]
]

{ #category : 'running' }
LuxiFontsTest >> tearDown [

	standardFonts do: [ :each | StandardFonts perform: each key with: each value ].
	super tearDown
]

{ #category : 'tests' }
LuxiFontsTest >> testAllSets [

	LuxiFonts sets do: [ :each |
		self assert: (FontsFamilySet allSets includes: each).
		self assert: (FontsFamilySet named: each uiFamilyName) equals: each ].
	self assert: LuxiFonts familyNames equals: #( 'Luxi Sans' 'Luxi Serif' 'Luxi Mono' ).
	self assert: LuxiSansFonts familyNames equals: #( 'Luxi Sans' 'Luxi Mono' ).
	self assert: LuxiSerifFonts familyNames equals: #( 'Luxi Serif' 'Luxi Mono' ).
	self assert: LuxiMonoFonts familyNames equals: #( 'Luxi Mono' ).
	self assert: LuxiFonts isFreeTypeAvailable equals: LuxiSansFonts isFreeTypeAvailable.
	self assert: (LuxiFonts license includesSubstring: 'COPYRIGHT-Luxi.txt')
]

{ #category : 'tests' }
LuxiFontsTest >> testEmbeddedFiles [
	"Each of the 12 unmodified Luxi faces decompresses into its exact upstream Bigelow & Holmes / URW++ file (pinned filename, size and SHA256)"

	| expectedUpstream |
	expectedUpstream := {
		                    { LuxiSansRegular. 'luxisr.ttf'. 67548. '19f7bd6b9f7a400f4c7c1f1e8a817533df16f352d42050a0dbb4553f435df707' }.
		                    { LuxiSansBold. 'luxisb.ttf'. 69972. 'bd4d2920512c61d4b8b9333b38baeee42bf4b4676d8ce4f139236413c2c5f043' }.
		                    { LuxiSansOblique. 'luxisri.ttf'. 66372. '459152bfb3bb3ceb6d9f4ee7c49ddf9c44b628648115489c330a8cd1aa93237e' }.
		                    { LuxiSansBoldOblique. 'luxisbi.ttf'. 65568. '11a0092305fb3468cb9ef5cdb292d7262fd58f3d58eff279a8b1a88efc007120' }.
		                    { LuxiSerifRegular. 'luxirr.ttf'. 88732. 'd574b4a5e60d6a4f2f7a4c7bf72ed7b8c8a2e0b9c7479a5423d8908a0dda2dc9' }.
		                    { LuxiSerifBold. 'luxirb.ttf'. 87160. '5afe61a3be695d8c82070ca8cc1bf3d28d7246636d81b773278e7ef6144d1b98' }.
		                    { LuxiSerifOblique. 'luxirri.ttf'. 86396. '3fbbcb7685aee5e69310edb9dfbc4d33cf4b26ffaddc1f968d13980a3c1d3204' }.
		                    { LuxiSerifBoldOblique. 'luxirbi.ttf'. 85756. '329a56e0282752a9ebde62774fea1622b9b4e8ab86c4aa880dd12bbe8caa3879' }.
		                    { LuxiMonoRegular. 'luximr.ttf'. 71784. 'c01beb574c20a697cff608597083b3c7770d70a08714dee913f2c294aba70d80' }.
		                    { LuxiMonoBold. 'luximb.ttf'. 74076. 'aadb5b1810dad31243e774e0c5a461d1fad9c31a347179dbcf8d5a78ab69816c' }.
		                    { LuxiMonoOblique. 'luximri.ttf'. 69496. '1d2695df98700781cba3e5f548855772f6b348364bd4093b1064997cbae39196' }.
		                    { LuxiMonoBoldOblique. 'luximbi.ttf'. 69872. 'd387aecb781f31d63a5a1f49978479d8c717c709015ccf622367191cf80db793' } }.
	self assert: LuxiFonts faces equals: (expectedUpstream collect: [ :spec | spec first ]).
	expectedUpstream do: [ :spec |
		| each |
		each := spec first.
		self assert: (each inheritsFrom: FontsEmbeddedFace).
		self assert: (each inheritsFrom: EmbeddedFreeTypeFontDescription).
		self deny: each isAbstract.
		self assert: each canBeInstalled.
		self assert: each originalFileName equals: spec second.
		self assert: each fontSize equals: spec third.
		self assert: each fontSha256 equals: spec fourth.
		self assert: each isIntact.
		self assert: each fontContents size equals: spec third ]
]

{ #category : 'tests' }
LuxiFontsTest >> testFaces [
	"Every weight and slant (both italic and oblique requests) of each Luxi family resolves to its real embedded face, not simulated"

	self skipWithoutFreeType.
	LuxiFonts install.
	#( 'Luxi Sans' 'Luxi Serif' 'Luxi Mono' ) do: [ :name |
		{
			{ LogicalFont weightRegular. 0. 'Regular' }.
			{ LogicalFont weightBold. 0. 'Bold' }.
			{ LogicalFont weightRegular. LogicalFont slantItalic. 'Oblique' }.
			{ LogicalFont weightRegular. LogicalFont slantOblique. 'Oblique' }.
			{ LogicalFont weightBold. LogicalFont slantItalic. 'Bold Oblique' }.
			{ LogicalFont weightBold. LogicalFont slantOblique. 'Bold Oblique' } } do: [ :each |
			| font |
			font := self fontFamily: name weight: each first slant: each second.
			self assert: (font isKindOf: FreeTypeFont).
			self assert: font familyName equals: name.
			self assert: font face styleName equals: each third.
			self deny: font isSimulatedStyle ] ]
]

{ #category : 'tests' }
LuxiFontsTest >> testFamiliesAndStyles [
	"All three Luxi families, with their four real non-simulated styles"

	self skipWithoutFreeType.
	self assert: LuxiFonts install.
	self assert: LuxiFonts isInstalled.
	#( 'Luxi Sans' 'Luxi Serif' 'Luxi Mono' ) do: [ :name |
		| family styles |
		family := FreeTypeFontProvider current families at: name.
		styles := (family members reject: [ :each | each isSimulatedStyle ]) collect: [ :each | each styleName ].
		self assert: styles asSet equals: #( 'Regular' 'Bold' 'Oblique' 'Bold Oblique' ) asSet ]
]

{ #category : 'tests' }
LuxiFontsTest >> testFontAccessors [
	"The facade loading messages answer LogicalFonts backed by the embedded FreeType faces"

	self skipWithoutFreeType.
	{
		{ LuxiFonts luxiSans. 'Luxi Sans'. 10. 'Regular' }.
		{ LuxiFonts luxiSans: 12. 'Luxi Sans'. 12. 'Regular' }.
		{ LuxiFonts luxiSerif. 'Luxi Serif'. 10. 'Regular' }.
		{ LuxiFonts luxiSerif: 12. 'Luxi Serif'. 12. 'Regular' }.
		{ LuxiFonts luxiMono. 'Luxi Mono'. 10. 'Regular' }.
		{ LuxiFonts luxiMono: 10. 'Luxi Mono'. 10. 'Regular' }.
		{ LuxiSansFonts boldFont: 12. 'Luxi Sans'. 12. 'Bold' }.
		{ LuxiSansFonts italicFont: 12. 'Luxi Sans'. 12. 'Oblique' }.
		{ LuxiSerifFonts italicFont: 12. 'Luxi Serif'. 12. 'Oblique' }.
		{ LuxiSerifFonts boldItalicFont: 14. 'Luxi Serif'. 14. 'Bold Oblique' }.
		{ LuxiSansFonts codeFont: 10. 'Luxi Mono'. 10. 'Regular' } } do: [ :spec |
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
LuxiFontsTest >> testGlyphsOfTheSampleCharacters [
	"Every face draws its family's native sample characters (not as the missing-glyph box or blank)"

	self skipWithoutFreeType.
	LuxiFonts install.
	LuxiFonts sets do: [ :set |
		| name |
		name := set uiFamilyName.
		#( #( 400 0 ) #( 700 0 ) #( 400 1 ) #( 700 1 ) ) do: [ :style |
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
LuxiFontsTest >> testInstallSharesTheBytes [
	"The FreeType font provider and kept FreeTypeFace hold the bytes of each face, not a copy of them"

	self skipWithoutFreeType.
	LuxiFonts install.
	LuxiFonts faces do: [ :each |
		self deny: each embeddedFileInfos isEmpty.
		each embeddedFileInfos do: [ :info | self assert: info fileContents identicalTo: each fontContents ].
		self
			assert: ((each freeTypeFace instVarNamed: #fileContentsExternalMemory) instVarNamed: #bytes)
			identicalTo: each fontContents ]
]

{ #category : 'tests' }
LuxiFontsTest >> testInstallSurvivesAnUpdate [
	"Each startup of the image puts the embedded faces in again, keeping all three Luxi families"

	self skipWithoutFreeType.
	FreeTypeFontProvider current updateEmbeddedFreeTypeFonts.
	self assert: LuxiFonts isInstalled.
	self assert: (LuxiFonts faces allSatisfy: [ :each | EmbeddedFreeTypeFontDescription allSubclasses includes: each ])
]

{ #category : 'tests' }
LuxiFontsTest >> testKeptFacesOutliveTheirFonts [
	"The race that FontsEmbeddedFace keeps its FreeType face against (see GoogleSansFontsTest)"

	| done faces |
	self skipWithoutFreeType.
	LuxiFonts install.
	faces := Dictionary new.
	done := Semaphore new.
	LuxiFonts faces do: [ :each | self assert: each freeTypeFace notNil ].
	LogicalFont allInstancesDo: [ :each | each clearRealFont ].
	[
	Smalltalk garbageCollect.
	LuxiFonts faces do: [ :each |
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
LuxiFontsTest >> testMonoFontIsMonospaced [
	"Every printable ASCII character and native sample character across Regular, Bold, Oblique and Bold Oblique of Luxi Mono has one width"

	| ascii |
	self skipWithoutFreeType.
	LuxiMonoFonts install.
	ascii := ((32 to: 126) collect: [ :cp | Character value: cp ]) as: String.
	#( #( 400 0 ) #( 700 0 ) #( 400 1 ) #( 700 1 ) ) do: [ :style |
		| font width |
		font := self
			        fontFamily: 'Luxi Mono'
			        weight: style first
			        slant: (style second = 1 ifTrue: [ LogicalFont slantItalic ] ifFalse: [ 0 ]).
		width := font widthOf: $M.
		self assert: width > 0.
		(ascii , LuxiMonoFonts sampleCharacters) do: [ :each |
			self assert: (font widthOf: each) equals: width ] ]
]

{ #category : 'tests' }
LuxiFontsTest >> testUseAsDefaultAndSpecificRoles [

	self skipWithoutFreeType.
	LuxiFonts useAsDefault.
	self assert: LuxiFonts isDefault.
	self assert: LuxiSansFonts isDefault.
	self assert: FontsFamilySet inUse equals: LuxiSansFonts.
	self assert: StandardFonts defaultFont familyName equals: 'Luxi Sans'.
	self assert: StandardFonts codeFont familyName equals: 'Luxi Mono'.

	LuxiFonts useSerifAsDefault.
	self deny: LuxiFonts isDefault.
	self assert: LuxiSerifFonts isDefault.
	self assert: FontsFamilySet inUse equals: LuxiSerifFonts.
	self assert: StandardFonts defaultFont familyName equals: 'Luxi Serif'.
	self assert: StandardFonts codeFont familyName equals: 'Luxi Mono'.

	FontsFamilySet restorePharoDefaults.
	self deny: LuxiFonts isDefault.
	self assert: FontsFamilySet inUse isNil.
	LuxiMonoFonts useAsCodeFont: 12.
	self assert: StandardFonts codeFont familyName equals: 'Luxi Mono'.
	self assert: StandardFonts codeFont pointSize equals: 12.
	self assert: StandardFonts defaultFont familyName equals: 'Source Sans Pro'.

	LuxiSansFonts useAsUIFont.
	self assert: StandardFonts defaultFont familyName equals: 'Luxi Sans'.
	self assert: StandardFonts codeFont familyName equals: 'Luxi Mono'.
	self assert: StandardFonts codeFont pointSize equals: 12.

	FontsFamilySet restorePharoDefaults.
	LuxiSansFonts useAsWindowTitleFont.
	self assert: StandardFonts windowTitleFont familyName equals: 'Luxi Sans'.
	self assert: StandardFonts windowTitleFont pointSize equals: 11
]
