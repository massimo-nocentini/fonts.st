"
I test `FontsST-RedHat` (`RedHatFonts`, `RedHatTextFonts`, `RedHatDisplayFonts`, `RedHatMonoFonts`) and the 12 embedded static Red Hat faces: the embedded files, the families and styles in the FreeType font provider, the direct font accessors, setting and restoring standard fonts, monospace widths of Red Hat Mono, and native glyph rendering. I put the standard fonts back after each test. Without FreeType, the tests that need it skip.
"
Class {
	#name : 'RedHatFontsTest',
	#superclass : 'TestCase',
	#instVars : [
		'standardFonts'
	],
	#category : 'FontsST-RedHat-Tests',
	#package : 'FontsST-RedHat-Tests'
}

{ #category : 'running' }
RedHatFontsTest >> defaultTimeLimit [

	^ 60 seconds
]

{ #category : 'helpers' }
RedHatFontsTest >> fontFamily: aString weight: weight slant: slant [
	"The FreeTypeFont that draws the family at 24 points"

	^ (LogicalFont
		   familyName: aString
		   pointSize: 24
		   stretchValue: LogicalFont stretchRegular
		   weightValue: weight
		   slantValue: slant) realFont
]

{ #category : 'helpers' }
RedHatFontsTest >> formOf: aString font: aFont [
	"aString drawn in black on white"

	| form |
	form := Form extent: 96 @ 64 depth: 32.
	form fillWhite.
	form getCanvas drawString: aString at: 8 @ 8 font: aFont color: Color black.
	^ form
]

{ #category : 'helpers' }
RedHatFontsTest >> missingCharacter [
	"A character of the private use area, which no face of the Red Hat set has"

	^ Character value: 16rE100
]

{ #category : 'running' }
RedHatFontsTest >> setUp [

	super setUp.
	standardFonts := FontsFamilySet standardPointSizes collect: [ :each |
		                 each key -> (StandardFonts perform: each key allButLast asSymbol) ]
]

{ #category : 'helpers' }
RedHatFontsTest >> skipWithoutFreeType [

	RedHatTextFonts isFreeTypeAvailable ifFalse: [ self skip: 'FreeType is not available' ]
]

{ #category : 'running' }
RedHatFontsTest >> tearDown [

	standardFonts do: [ :each | StandardFonts perform: each key with: each value ].
	super tearDown
]

{ #category : 'tests' }
RedHatFontsTest >> testAllSets [

	RedHatFonts sets do: [ :each |
		self assert: (FontsFamilySet allSets includes: each).
		self assert: (FontsFamilySet named: each uiFamilyName) equals: each ].
	self assert: RedHatFonts familyNames equals: #( 'Red Hat Text' 'Red Hat Display' 'Red Hat Mono' ).
	self assert: RedHatTextFonts familyNames equals: #( 'Red Hat Text' 'Red Hat Mono' ).
	self assert: RedHatDisplayFonts familyNames equals: #( 'Red Hat Display' 'Red Hat Mono' ).
	self assert: RedHatMonoFonts familyNames equals: #( 'Red Hat Mono' ).
	self assert: RedHatFonts isFreeTypeAvailable equals: RedHatTextFonts isFreeTypeAvailable
]

{ #category : 'tests' }
RedHatFontsTest >> testEmbeddedFiles [
	"Each of the 12 Red Hat faces decompresses into its file, whose size and SHA256 it knows"

	self assert: RedHatFonts faces size equals: 12.
	RedHatFonts faces do: [ :each |
		self assert: (each inheritsFrom: FontsEmbeddedFace).
		self assert: (each inheritsFrom: EmbeddedFreeTypeFontDescription).
		self deny: each isAbstract.
		self assert: each canBeInstalled.
		self assert: each isIntact.
		self assert: each fontContents size equals: each fontSize.
		self assert: (each originalFileName endsWith: '.ttf') ]
]

{ #category : 'tests' }
RedHatFontsTest >> testFaces [
	"Every weight and slant of each Red Hat family resolves to its real embedded face, not simulated"

	self skipWithoutFreeType.
	RedHatFonts install.
	#( 'Red Hat Text' 'Red Hat Display' 'Red Hat Mono' ) do: [ :name |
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
			self deny: font isSimulatedStyle ] ]
]

{ #category : 'tests' }
RedHatFontsTest >> testFamiliesAndStyles [
	"All three Red Hat families, with their four real non-simulated styles"

	self skipWithoutFreeType.
	self assert: RedHatFonts install.
	self assert: RedHatFonts isInstalled.
	#( 'Red Hat Text' 'Red Hat Display' 'Red Hat Mono' ) do: [ :name |
		| family styles |
		family := FreeTypeFontProvider current families at: name.
		styles := (family members reject: [ :each | each isSimulatedStyle ]) collect: [ :each | each styleName ].
		self assert: styles asSet equals: #( 'Regular' 'Bold' 'Italic' 'Bold Italic' ) asSet ]
]

{ #category : 'tests' }
RedHatFontsTest >> testFontAccessors [
	"The facade loading messages answer LogicalFonts backed by the embedded FreeType faces"

	self skipWithoutFreeType.
	{
		{ RedHatFonts redHatText. 'Red Hat Text'. 10. 'Regular' }.
		{ RedHatFonts redHatText: 12. 'Red Hat Text'. 12. 'Regular' }.
		{ RedHatFonts redHatDisplay. 'Red Hat Display'. 11. 'Regular' }.
		{ RedHatFonts redHatDisplay: 14. 'Red Hat Display'. 14. 'Regular' }.
		{ RedHatFonts redHatMono. 'Red Hat Mono'. 10. 'Regular' }.
		{ RedHatFonts redHatMono: 10. 'Red Hat Mono'. 10. 'Regular' }.
		{ RedHatTextFonts boldFont: 12. 'Red Hat Text'. 12. 'Bold' }.
		{ RedHatTextFonts italicFont: 12. 'Red Hat Text'. 12. 'Italic' }.
		{ RedHatDisplayFonts boldItalicFont: 14. 'Red Hat Display'. 14. 'Bold Italic' }.
		{ RedHatTextFonts codeFont: 10. 'Red Hat Mono'. 10. 'Regular' } } do: [ :spec |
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
RedHatFontsTest >> testGlyphsOfTheSampleCharacters [
	"Every face draws its family's native sample characters (not as the missing-glyph box or blank)"

	self skipWithoutFreeType.
	RedHatFonts install.
	RedHatFonts sets do: [ :set |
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
RedHatFontsTest >> testInstallSharesTheBytes [
	"The FreeType font provider and kept FreeTypeFace hold the bytes of each face, not a copy of them"

	self skipWithoutFreeType.
	RedHatFonts install.
	RedHatFonts faces do: [ :each |
		self deny: each embeddedFileInfos isEmpty.
		each embeddedFileInfos do: [ :info | self assert: info fileContents identicalTo: each fontContents ].
		self
			assert: ((each freeTypeFace instVarNamed: #fileContentsExternalMemory) instVarNamed: #bytes)
			identicalTo: each fontContents ]
]

{ #category : 'tests' }
RedHatFontsTest >> testInstallSurvivesAnUpdate [
	"Each startup of the image puts the embedded faces in again, keeping all three Red Hat families"

	self skipWithoutFreeType.
	FreeTypeFontProvider current updateEmbeddedFreeTypeFonts.
	self assert: RedHatFonts isInstalled.
	self assert: (RedHatFonts faces allSatisfy: [ :each | EmbeddedFreeTypeFontDescription allSubclasses includes: each ])
]

{ #category : 'tests' }
RedHatFontsTest >> testKeptFacesOutliveTheirFonts [
	"The race that FontsEmbeddedFace keeps its FreeType face against (see GoogleSansFontsTest)"

	| done faces |
	self skipWithoutFreeType.
	RedHatFonts install.
	faces := Dictionary new.
	done := Semaphore new.
	RedHatFonts faces do: [ :each | self assert: each freeTypeFace notNil ].
	LogicalFont allInstancesDo: [ :each | each clearRealFont ].
	[
	Smalltalk garbageCollect.
	RedHatFonts faces do: [ :each |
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
RedHatFontsTest >> testMonoFontIsMonospaced [
	"Every printable ASCII character and native sample character across Regular, Bold, Italic and Bold Italic of Red Hat Mono has one width"

	| ascii |
	self skipWithoutFreeType.
	RedHatMonoFonts install.
	ascii := ((32 to: 126) collect: [ :cp | Character value: cp ]) as: String.
	#( #( 400 0 ) #( 700 0 ) #( 400 1 ) #( 700 1 ) ) do: [ :style |
		| font width |
		font := self
			        fontFamily: 'Red Hat Mono'
			        weight: style first
			        slant: (style second = 1 ifTrue: [ LogicalFont slantItalic ] ifFalse: [ 0 ]).
		width := font widthOf: $M.
		self assert: width > 0.
		(ascii , RedHatMonoFonts sampleCharacters) do: [ :each |
			self assert: (font widthOf: each) equals: width ] ]
]

{ #category : 'tests' }
RedHatFontsTest >> testUseAsDefaultAndSpecificRoles [

	self skipWithoutFreeType.
	RedHatFonts useAsDefault.
	self assert: RedHatFonts isDefault.
	self assert: RedHatTextFonts isDefault.
	self assert: FontsFamilySet inUse equals: RedHatTextFonts.
	self assert: StandardFonts defaultFont familyName equals: 'Red Hat Text'.
	self assert: StandardFonts codeFont familyName equals: 'Red Hat Mono'.

	RedHatFonts useDisplayAsDefault.
	self deny: RedHatFonts isDefault.
	self assert: RedHatDisplayFonts isDefault.
	self assert: FontsFamilySet inUse equals: RedHatDisplayFonts.
	self assert: StandardFonts defaultFont familyName equals: 'Red Hat Display'.
	self assert: StandardFonts codeFont familyName equals: 'Red Hat Mono'.

	FontsFamilySet restorePharoDefaults.
	self deny: RedHatFonts isDefault.
	self assert: FontsFamilySet inUse isNil.
	RedHatMonoFonts useAsCodeFont.
	self assert: StandardFonts codeFont familyName equals: 'Red Hat Mono'.
	self assert: StandardFonts defaultFont familyName equals: 'Source Sans Pro'.

	RedHatDisplayFonts useAsWindowTitleFont.
	self assert: StandardFonts windowTitleFont familyName equals: 'Red Hat Display'.
	self assert: StandardFonts windowTitleFont pointSize equals: 11
]
