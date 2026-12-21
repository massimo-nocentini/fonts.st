"
I test `FontsST-Croscore` (`CroscoreFonts`, `ArimoFonts`, `TinosFonts`, `CousineFonts`) and the 12 embedded static Croscore faces: the embedded files, the families and styles in the FreeType font provider, the direct font accessors, setting and restoring standard fonts, monospace widths of Cousine, and native pan-script glyph rendering. I put the standard fonts back after each test. Without FreeType, the tests that need it skip.
"
Class {
	#name : 'CroscoreFontsTest',
	#superclass : 'TestCase',
	#instVars : [
		'standardFonts'
	],
	#category : 'FontsST-Croscore-Tests',
	#package : 'FontsST-Croscore-Tests'
}

{ #category : 'running' }
CroscoreFontsTest >> defaultTimeLimit [

	^ 60 seconds
]

{ #category : 'helpers' }
CroscoreFontsTest >> fontFamily: aString weight: weight slant: slant [
	"The FreeTypeFont that draws the family at 24 points"

	^ (LogicalFont
		   familyName: aString
		   pointSize: 24
		   stretchValue: LogicalFont stretchRegular
		   weightValue: weight
		   slantValue: slant) realFont
]

{ #category : 'helpers' }
CroscoreFontsTest >> formOf: aString font: aFont [
	"aString drawn in black on white"

	| form |
	form := Form extent: 96 @ 64 depth: 32.
	form fillWhite.
	form getCanvas drawString: aString at: 8 @ 8 font: aFont color: Color black.
	^ form
]

{ #category : 'helpers' }
CroscoreFontsTest >> missingCharacter [
	"A character of the private use area, which no face of the Croscore set has"

	^ Character value: 16rE100
]

{ #category : 'running' }
CroscoreFontsTest >> setUp [

	super setUp.
	standardFonts := FontsFamilySet standardPointSizes collect: [ :each |
		                 each key -> (StandardFonts perform: each key allButLast asSymbol) ]
]

{ #category : 'helpers' }
CroscoreFontsTest >> skipWithoutFreeType [

	ArimoFonts isFreeTypeAvailable ifFalse: [ self skip: 'FreeType is not available' ]
]

{ #category : 'running' }
CroscoreFontsTest >> tearDown [

	standardFonts do: [ :each | StandardFonts perform: each key with: each value ].
	super tearDown
]

{ #category : 'tests' }
CroscoreFontsTest >> testAllSets [

	CroscoreFonts sets do: [ :each |
		self assert: (FontsFamilySet allSets includes: each).
		self assert: (FontsFamilySet named: each uiFamilyName) equals: each ].
	self assert: CroscoreFonts familyNames equals: #( 'Arimo' 'Tinos' 'Cousine' ).
	self assert: ArimoFonts familyNames equals: #( 'Arimo' 'Cousine' ).
	self assert: TinosFonts familyNames equals: #( 'Tinos' 'Cousine' ).
	self assert: CousineFonts familyNames equals: #( 'Cousine' ).
	self assert: CroscoreFonts isFreeTypeAvailable equals: ArimoFonts isFreeTypeAvailable
]

{ #category : 'tests' }
CroscoreFontsTest >> testEmbeddedFiles [
	"Each of the 12 Croscore faces decompresses into its file, and the 8 unmodified Tinos and Cousine faces match their pinned upstream sizes and SHA256 digests"

	| unmodifiedUpstream |
	self assert: CroscoreFonts faces size equals: 12.
	CroscoreFonts faces do: [ :each |
		self assert: (each inheritsFrom: FontsEmbeddedFace).
		self assert: (each inheritsFrom: EmbeddedFreeTypeFontDescription).
		self deny: each isAbstract.
		self assert: each canBeInstalled.
		self assert: each isIntact.
		self assert: each fontContents size equals: each fontSize.
		self assert: (each originalFileName endsWith: '.ttf') ].
	unmodifiedUpstream := {
		                      { TinosRegular. 'Tinos-Regular.ttf'. 521588. '60a0e8ef0c04dd5dd69ffe91025fa2ae5836cbd35600a82ba031977557e2cb61' }.
		                      { TinosBold. 'Tinos-Bold.ttf'. 597880. '393269dbab8899f938db19783eca5eac92eb431f7ae0ab45b8349ca895f1a06b' }.
		                      { TinosItalic. 'Tinos-Italic.ttf'. 565016. '5942266ed398b155d7dc23e36833e7ec6be988f2439bdbeb8ef1bede808eaa91' }.
		                      { TinosBoldItalic. 'Tinos-BoldItalic.ttf'. 578976. 'a5de79f0fe863ea0954757acb3d47b3ccd0a930ce3dd5b97230cd3866790a06e' }.
		                      { CousineRegular. 'Cousine-Regular.ttf'. 296856. '1da22250675fc4c42fcf3a9736c44bc0570516105331443b663fd5cfbd1412fe' }.
		                      { CousineBold. 'Cousine-Bold.ttf'. 298048. '17c8a7245156d2253531c9e529474937b09d9f641c5ae7695c5e33f22822eef4' }.
		                      { CousineItalic. 'Cousine-Italic.ttf'. 306880. 'ea2a76ae3d0ece9cd59f0d30fdc08dd70e8f5f457beee5b0852a7b50c2286c7c' }.
		                      { CousineBoldItalic. 'Cousine-BoldItalic.ttf'. 308292. '848e858726fee0ae27b754e4cd6a2755209bf1428a8c91f747696d58c33906c3' } }.
	unmodifiedUpstream do: [ :spec |
		self assert: spec first originalFileName equals: spec second.
		self assert: spec first fontSize equals: spec third.
		self assert: spec first fontSha256 equals: spec fourth ]
]

{ #category : 'tests' }
CroscoreFontsTest >> testFaces [
	"Every weight and slant of each Croscore family resolves to its real embedded face, not simulated"

	self skipWithoutFreeType.
	CroscoreFonts install.
	#( 'Arimo' 'Tinos' 'Cousine' ) do: [ :name |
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
CroscoreFontsTest >> testFamiliesAndStyles [
	"All three Croscore families, with their four real non-simulated styles"

	self skipWithoutFreeType.
	self assert: CroscoreFonts install.
	self assert: CroscoreFonts isInstalled.
	#( 'Arimo' 'Tinos' 'Cousine' ) do: [ :name |
		| family styles |
		family := FreeTypeFontProvider current families at: name.
		styles := (family members reject: [ :each | each isSimulatedStyle ]) collect: [ :each | each styleName ].
		self assert: styles asSet equals: #( 'Regular' 'Bold' 'Italic' 'Bold Italic' ) asSet ]
]

{ #category : 'tests' }
CroscoreFontsTest >> testFontAccessors [
	"The facade loading messages answer LogicalFonts backed by the embedded FreeType faces"

	self skipWithoutFreeType.
	{
		{ CroscoreFonts arimo. 'Arimo'. 10. 'Regular' }.
		{ CroscoreFonts arimo: 12. 'Arimo'. 12. 'Regular' }.
		{ CroscoreFonts tinos. 'Tinos'. 10. 'Regular' }.
		{ CroscoreFonts tinos: 12. 'Tinos'. 12. 'Regular' }.
		{ CroscoreFonts cousine. 'Cousine'. 10. 'Regular' }.
		{ CroscoreFonts cousine: 10. 'Cousine'. 10. 'Regular' }.
		{ ArimoFonts boldFont: 12. 'Arimo'. 12. 'Bold' }.
		{ TinosFonts italicFont: 12. 'Tinos'. 12. 'Italic' }.
		{ TinosFonts boldItalicFont: 14. 'Tinos'. 14. 'Bold Italic' }.
		{ ArimoFonts codeFont: 10. 'Cousine'. 10. 'Regular' } } do: [ :spec |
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
CroscoreFontsTest >> testGlyphsOfTheSampleCharacters [
	"Every face draws its family's native pan-script sample characters (not as the missing-glyph box or blank)"

	self skipWithoutFreeType.
	CroscoreFonts install.
	CroscoreFonts sets do: [ :set |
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
CroscoreFontsTest >> testInstallSharesTheBytes [
	"The FreeType font provider and kept FreeTypeFace hold the bytes of each face, not a copy of them"

	self skipWithoutFreeType.
	CroscoreFonts install.
	CroscoreFonts faces do: [ :each |
		self deny: each embeddedFileInfos isEmpty.
		each embeddedFileInfos do: [ :info | self assert: info fileContents identicalTo: each fontContents ].
		self
			assert: ((each freeTypeFace instVarNamed: #fileContentsExternalMemory) instVarNamed: #bytes)
			identicalTo: each fontContents ]
]

{ #category : 'tests' }
CroscoreFontsTest >> testInstallSurvivesAnUpdate [
	"Each startup of the image puts the embedded faces in again, keeping all three Croscore families"

	self skipWithoutFreeType.
	FreeTypeFontProvider current updateEmbeddedFreeTypeFonts.
	self assert: CroscoreFonts isInstalled.
	self assert: (CroscoreFonts faces allSatisfy: [ :each | EmbeddedFreeTypeFontDescription allSubclasses includes: each ])
]

{ #category : 'tests' }
CroscoreFontsTest >> testKeptFacesOutliveTheirFonts [
	"The race that FontsEmbeddedFace keeps its FreeType face against (see GoogleSansFontsTest)"

	| done faces |
	self skipWithoutFreeType.
	CroscoreFonts install.
	faces := Dictionary new.
	done := Semaphore new.
	CroscoreFonts faces do: [ :each | self assert: each freeTypeFace notNil ].
	LogicalFont allInstancesDo: [ :each | each clearRealFont ].
	[
	Smalltalk garbageCollect.
	CroscoreFonts faces do: [ :each |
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
CroscoreFontsTest >> testMonoFontIsMonospaced [
	"Every printable ASCII character and native sample character across Regular, Bold, Italic and Bold Italic of Cousine has one width"

	| ascii |
	self skipWithoutFreeType.
	CousineFonts install.
	ascii := ((32 to: 126) collect: [ :cp | Character value: cp ]) as: String.
	#( #( 400 0 ) #( 700 0 ) #( 400 1 ) #( 700 1 ) ) do: [ :style |
		| font width |
		font := self
			        fontFamily: 'Cousine'
			        weight: style first
			        slant: (style second = 1 ifTrue: [ LogicalFont slantItalic ] ifFalse: [ 0 ]).
		width := font widthOf: $M.
		self assert: width > 0.
		(ascii , CousineFonts sampleCharacters) do: [ :each |
			self assert: (font widthOf: each) equals: width ] ]
]

{ #category : 'tests' }
CroscoreFontsTest >> testUseAsDefaultAndSpecificRoles [

	self skipWithoutFreeType.
	CroscoreFonts useAsDefault.
	self assert: CroscoreFonts isDefault.
	self assert: ArimoFonts isDefault.
	self assert: FontsFamilySet inUse equals: ArimoFonts.
	self assert: StandardFonts defaultFont familyName equals: 'Arimo'.
	self assert: StandardFonts codeFont familyName equals: 'Cousine'.

	CroscoreFonts useSerifAsDefault.
	self deny: CroscoreFonts isDefault.
	self assert: TinosFonts isDefault.
	self assert: FontsFamilySet inUse equals: TinosFonts.
	self assert: StandardFonts defaultFont familyName equals: 'Tinos'.
	self assert: StandardFonts codeFont familyName equals: 'Cousine'.

	FontsFamilySet restorePharoDefaults.
	self deny: CroscoreFonts isDefault.
	self assert: FontsFamilySet inUse isNil.
	CousineFonts useAsCodeFont.
	self assert: StandardFonts codeFont familyName equals: 'Cousine'.
	self assert: StandardFonts defaultFont familyName equals: 'Source Sans Pro'
]
