"
I test `GoogleSansFonts` and the machinery of `FontsST-Core` with it: the embedded files, the faces in the FreeType font provider, the standard fonts set and restored, and the glyphs that the Google fonts lack, drawn by FreeType (not as the box of the missing glyph). I put the standard fonts back after each test. Without FreeType, the tests that need it skip.
"
Class {
	#name : 'GoogleSansFontsTest',
	#superclass : 'TestCase',
	#instVars : [
		'standardFonts'
	],
	#category : 'FontsST-Tests',
	#package : 'FontsST-Tests'
}

{ #category : 'helpers' }
GoogleSansFontsTest >> fontFamily: aString weight: weight slant: slant [
	"The FreeTypeFont that draws the family at 24 points"

	^ (LogicalFont
		   familyName: aString
		   pointSize: 24
		   stretchValue: LogicalFont stretchRegular
		   weightValue: weight
		   slantValue: slant) realFont
]

{ #category : 'helpers' }
GoogleSansFontsTest >> formOf: aString font: aFont [
	"aString drawn in black on white"

	| form |
	form := Form extent: 96 @ 64 depth: 32.
	form fillWhite.
	form getCanvas drawString: aString at: 8 @ 8 font: aFont color: Color black.
	^ form
]

{ #category : 'helpers' }
GoogleSansFontsTest >> inkRowsOf: aForm [
	"The first and last rows of aForm with a dark pixel"

	| rows |
	rows := (0 to: aForm height - 1) select: [ :y |
		        (0 to: aForm width - 1) anySatisfy: [ :x | (aForm colorAt: x @ y) luminance < 0.5 ] ].
	^ rows first -> rows last
]

{ #category : 'helpers' }
GoogleSansFontsTest >> missingCharacter [
	"A character of the private use area, which no face of the set has (Google Sans Flex has U+E000 to U+E006)"

	^ Character value: 16rE100
]

{ #category : 'running' }
GoogleSansFontsTest >> defaultTimeLimit [
	"Pure-Smalltalk GZip decompression and SHA256 over the 2.4 MB Google Sans faces can exceed the 10 s default watchdog"

	^ 60 seconds
]

{ #category : 'running' }
GoogleSansFontsTest >> setUp [

	super setUp.
	standardFonts := FontsFamilySet standardPointSizes collect: [ :each |
		                 each key -> (StandardFonts perform: each key allButLast asSymbol) ]
]

{ #category : 'helpers' }
GoogleSansFontsTest >> skipWithoutFreeType [

	GoogleSansFonts isFreeTypeAvailable ifFalse: [ self skip: 'FreeType is not available' ]
]

{ #category : 'running' }
GoogleSansFontsTest >> tearDown [

	standardFonts do: [ :each | StandardFonts perform: each key with: each value ].
	super tearDown
]

{ #category : 'tests' }
GoogleSansFontsTest >> testAllSets [

	self assert: (FontsFamilySet allSets includes: GoogleSansFonts).
	self assert: (FontsFamilySet allSets includes: GoogleSans).
	self assert: (FontsFamilySet allSets includes: GoogleSansCodeFonts).
	self deny: (FontsFamilySet allSets includes: FontsFamilySet).
	self assert: (FontsFamilySet named: 'Google Sans Flex') equals: GoogleSansFonts.
	self assert: (FontsFamilySet named: 'Google Sans') equals: GoogleSans.
	self assert: (FontsFamilySet named: 'Google Sans Code') equals: GoogleSansCodeFonts.
	self assert: (FontsFamilySet named: 'No Such Family') isNil.
	self assert: GoogleSansFonts familyNames equals: #( 'Google Sans Flex' 'Google Sans Code' ).
	self assert: GoogleSans familyNames equals: #( 'Google Sans' 'Google Sans Code' ).
	self assert: GoogleSansCodeFonts familyNames equals: #( 'Google Sans Code' ).
	self assert: GoogleSansFonts allFamilyNames equals: #( 'Google Sans Flex' 'Google Sans Code' 'Google Sans' )
]

{ #category : 'tests' }
GoogleSansFontsTest >> testGoogleSansEmbeddedFiles [
	"The four Google Sans faces decompress into their files, whose size and SHA256 they know"

	| googleSansFaces |
	self assert: GoogleSansFonts allFaces size equals: 12.
	googleSansFaces := {
		                   GoogleSansRegular.
		                   GoogleSansBold.
		                   GoogleSansItalic.
		                   GoogleSansBoldItalic }.
	googleSansFaces do: [ :each |
		self assert: (each inheritsFrom: FontsEmbeddedFace).
		self assert: each isIntact.
		self assert: each fontContents size equals: each fontSize.
		self assert: (each originalFileName endsWith: '.ttf') ]
]

{ #category : 'tests' }
GoogleSansFontsTest >> testGoogleSansFacesAndGlyphs [
	"Google Sans has its four non-simulated faces and draws its native sample characters"

	self skipWithoutFreeType.
	self assert: GoogleSansFonts installAll.
	{
		{ LogicalFont weightRegular. 0. 'Regular' }.
		{ LogicalFont weightBold. 0. 'Bold' }.
		{ LogicalFont weightRegular. LogicalFont slantItalic. 'Italic' }.
		{ LogicalFont weightBold. LogicalFont slantItalic. 'Bold Italic' } } do: [ :each |
		| font missing |
		font := self fontFamily: 'Google Sans' weight: each first slant: each second.
		self assert: (font isKindOf: FreeTypeFont).
		self assert: font familyName equals: 'Google Sans'.
		self assert: font face styleName equals: each third.
		self deny: font isSimulatedStyle.
		missing := (self formOf: (String with: self missingCharacter) font: font) bits.
		self assert: (font face ffiGetCharIndex: self missingCharacter asInteger) = 0.
		GoogleSans sampleCharacters do: [ :character |
			| bits |
			self deny: (font face ffiGetCharIndex: character asInteger) = 0.
			bits := (self formOf: (String with: character) font: font) bits.
			self deny: bits = missing.
			self assert: (bits anySatisfy: [ :pixel | (pixel bitAnd: 16rFFFFFF) ~= 16rFFFFFF ]) ] ]
]

{ #category : 'tests' }
GoogleSansFontsTest >> testGoogleSansUseAsDefaultAndAccessors [
	"Google Sans and Google Sans Code default switching and direct LogicalFont accessors"

	self skipWithoutFreeType.
	GoogleSansFonts useGoogleSansAsDefault.
	self assert: GoogleSans isDefault.
	self assert: FontsFamilySet inUse equals: GoogleSans.
	self assert: StandardFonts defaultFont familyName equals: 'Google Sans'.
	self assert: StandardFonts codeFont familyName equals: 'Google Sans Code'.

	FontsFamilySet restorePharoDefaults.
	GoogleSansCodeFonts useAsCodeFont.
	self assert: StandardFonts codeFont familyName equals: 'Google Sans Code'.
	self assert: StandardFonts defaultFont familyName equals: 'Source Sans Pro'.

	{
		{ GoogleSansFonts googleSans: 12. 'Google Sans'. 12. 'Regular' }.
		{ GoogleSansFonts googleSansFlex: 12. 'Google Sans Flex'. 12. 'Regular' }.
		{ GoogleSansFonts googleSansCode: 10. 'Google Sans Code'. 10. 'Regular' }.
		{ GoogleSans boldFont: 12. 'Google Sans'. 12. 'Bold' }.
		{ GoogleSans italicFont: 12. 'Google Sans'. 12. 'Italic' }.
		{ GoogleSans boldItalicFont: 12. 'Google Sans'. 12. 'Bold Italic' } } do: [ :spec |
		| font |
		font := spec first.
		self assert: font familyName equals: spec second.
		self assert: font pointSize equals: spec third.
		self assert: font realFont familyName equals: spec second.
		self assert: font realFont face styleName equals: spec fourth.
		self deny: font realFont isSimulatedStyle ]
]

{ #category : 'tests' }
GoogleSansFontsTest >> testCodeFontIsMonospaced [
	"Every glyph of the code font, the Latin ones of Google Sans Code and those added from Noto, has one width"

	| font width |
	self skipWithoutFreeType.
	GoogleSansFonts install.
	font := self fontFamily: 'Google Sans Code' weight: LogicalFont weightRegular slant: 0.
	width := font widthOf: $M.
	self assert: width > 0.
	('il.W_' , GoogleSansFonts sampleCharacters) do: [ :each |
		self assert: (font widthOf: each) equals: width ]
]

{ #category : 'tests' }
GoogleSansFontsTest >> testEmbeddedFiles [
	"Each face decompresses into its file, whose size and SHA256 it knows"

	self assert: GoogleSansFonts faces size equals: 8.
	GoogleSansFonts faces do: [ :each |
		self assert: (each inheritsFrom: FontsEmbeddedFace).
		self assert: (each inheritsFrom: EmbeddedFreeTypeFontDescription).
		self deny: each isAbstract.
		self assert: each canBeInstalled.
		self assert: each isIntact.
		self assert: each fontContents size equals: each fontSize.
		self assert: (each originalFileName endsWith: '.ttf') ].
	self assert: FontsEmbeddedFace isAbstract.
	self deny: FontsEmbeddedFace canBeInstalled
]

{ #category : 'tests' }
GoogleSansFontsTest >> testFamiliesAndStyles [
	"Both families, each with its four faces of its own: none of them simulated by FreeType"

	self skipWithoutFreeType.
	self assert: GoogleSansFonts install.
	self assert: GoogleSansFonts isInstalled.
	GoogleSansFonts familyNames do: [ :name |
		| family styles |
		family := FreeTypeFontProvider current families at: name.
		styles := (family members reject: [ :each | each isSimulatedStyle ]) collect: [ :each | each styleName ].
		self assert: styles asSet equals: #( 'Regular' 'Bold' 'Italic' 'Bold Italic' ) asSet ]
]

{ #category : 'tests' }
GoogleSansFontsTest >> testFaces [
	"The fonts of each weight and slant are drawn by the faces of that style, not simulated"

	self skipWithoutFreeType.
	GoogleSansFonts install.
	GoogleSansFonts familyNames do: [ :name |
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
GoogleSansFontsTest >> testGlyphsOfTheSampleCharacters [
	"Every face draws the sample characters (Greek, Cyrillic, arrows, mathematical operators...): FreeType has a glyph for each, and draws it as something else than the box of a missing glyph"

	self skipWithoutFreeType.
	GoogleSansFonts install.
	GoogleSansFonts familyNames do: [ :name |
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
			GoogleSansFonts sampleCharacters do: [ :character |
				| bits where |
				where := [ font printString , ' (' , name , ' ' , style printString , ' of ' , font face printString , ') U+'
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
GoogleSansFontsTest >> testInstallSharesTheBytes [
	"The FreeType font provider holds the bytes of each face, not a copy of them"

	self skipWithoutFreeType.
	GoogleSansFonts install.
	GoogleSansFonts faces do: [ :each |
		self deny: each embeddedFileInfos isEmpty.
		each embeddedFileInfos do: [ :info | self assert: info fileContents identicalTo: each fontContents ] ]
]

{ #category : 'tests' }
GoogleSansFontsTest >> testInstallSurvivesAnUpdate [
	"What each startup of the image does (FreeTypeSettings class>>#updateFreeType): the provider puts the embedded faces in again, and has both families"

	self skipWithoutFreeType.
	FreeTypeFontProvider current updateEmbeddedFreeTypeFonts.
	self assert: GoogleSansFonts isInstalled.
	self assert: (GoogleSansFonts faces allSatisfy: [ :each | EmbeddedFreeTypeFontDescription allSubclasses includes: each ])
]

{ #category : 'tests' }
GoogleSansFontsTest >> testKeptFacesOutliveTheirFonts [
	"The race that FontsEmbeddedFace keeps its FreeType face against: the fonts of a face are gone, a garbage collection runs above the priority of the finalizers, and a new font of the same bytes comes before they run. The new font gets the face kept, which nothing finalizes: it still has its glyphs once the finalizers have run"

	| done faces |
	self skipWithoutFreeType.
	GoogleSansFonts install.
	faces := Dictionary new.
	done := Semaphore new.
	GoogleSansFonts faces do: [ :each | self assert: each freeTypeFace notNil ].
	LogicalFont allInstancesDo: [ :each | each clearRealFont ].
	[
	Smalltalk garbageCollect.
	GoogleSansFonts faces do: [ :each |
		faces at: each put: ((FreeTypeFace fromBytes: each fontContents index: 0)
				 validate;
				 yourself) ].
	[
	(Delay forMilliseconds: 100) wait.
	done signal ] forkAt: Processor userSchedulingPriority ] forkAt: Processor timingPriority - 1.
	done wait.
	faces keysAndValuesDo: [ :class :face |
		self assert: face identicalTo: class freeTypeFace.
		"(as the finalizers left it: validating it again would recreate a face that they closed)"
		self
			deny: (face ffiGetCharIndex: 16r3BB) = 0
			description: [ class name , ': no glyph for U+3BB once the finalizers have run' ] ]
]

{ #category : 'tests' }
GoogleSansFontsTest >> testMergedGlyphsHaveTheCapHeight [
	"The capitals of Noto (Cyrillic, Greek) are as tall as those of the Google fonts, on the same baseline"

	self skipWithoutFreeType.
	GoogleSansFonts install.
	GoogleSansFonts familyNames do: [ :name |
		| font latin |
		font := self fontFamily: name weight: LogicalFont weightRegular slant: 0.
		latin := self inkRowsOf: (self formOf: 'H' font: font).
		#( 16r416 16r414 16r3A9 16r3A3 ) do: [ :each |
			| rows |
			rows := self inkRowsOf: (self formOf: (String with: (Character value: each)) font: font).
			"(a capital of Noto: its top within one pixel of H's; Д and Ж go down to the baseline, or below it for Д)"
			self assert: (rows key - latin key) abs <= 1.
			self assert: rows value >= (latin value - 1) ] ]
]

{ #category : 'tests' }
GoogleSansFontsTest >> testRestorePharoDefaults [

	self skipWithoutFreeType.
	GoogleSansFonts useAsDefault.
	FontsFamilySet restorePharoDefaults.
	self deny: GoogleSansFonts isDefault.
	self assert: FontsFamilySet inUse isNil.
	self assert: StandardFonts defaultFont familyName equals: 'Source Sans Pro'.
	self assert: StandardFonts codeFont familyName equals: 'Source Code Pro'.
	self assert: StandardFonts windowTitleFont pointSize equals: 11
]

{ #category : 'tests' }
GoogleSansFontsTest >> testUseAsDefault [

	self skipWithoutFreeType.
	GoogleSansFonts useAsDefault.
	self assert: GoogleSansFonts isDefault.
	self assert: FontsFamilySet inUse equals: GoogleSansFonts.
	FontsFamilySet standardPointSizes do: [ :each |
		| font |
		font := StandardFonts perform: each key allButLast asSymbol.
		self assert: font familyName equals: (each key = #codeFont:
				 ifTrue: [ 'Google Sans Code' ]
				 ifFalse: [ 'Google Sans Flex' ]).
		self assert: font pointSize equals: each value.
		self assert: (font realFont isKindOf: FreeTypeFont).
		self assert: font realFont familyName equals: font familyName ].
	self assert: TextStyle default defaultFont familyName equals: 'Google Sans Flex'
]
