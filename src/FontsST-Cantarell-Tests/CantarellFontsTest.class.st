"
I test `FontsST-Cantarell` (`CantarellFonts`) and the 4 embedded static Cantarell faces: the embedded files, the family and styles in the FreeType font provider, the direct font accessors, setting and restoring standard fonts, and native Latin glyph rendering. I put the standard fonts back after each test. Without FreeType, the tests that need it skip.
"
Class {
	#name : 'CantarellFontsTest',
	#superclass : 'TestCase',
	#instVars : [
		'standardFonts'
	],
	#category : 'FontsST-Cantarell-Tests',
	#package : 'FontsST-Cantarell-Tests'
}

{ #category : 'running' }
CantarellFontsTest >> defaultTimeLimit [

	^ 60 seconds
]

{ #category : 'helpers' }
CantarellFontsTest >> fontFamily: aString weight: weight slant: slant [
	"The FreeTypeFont that draws the family at 24 points"

	^ (LogicalFont
		   familyName: aString
		   pointSize: 24
		   stretchValue: LogicalFont stretchRegular
		   weightValue: weight
		   slantValue: slant) realFont
]

{ #category : 'helpers' }
CantarellFontsTest >> formOf: aString font: aFont [
	"aString drawn in black on white"

	| form |
	form := Form extent: 96 @ 64 depth: 32.
	form fillWhite.
	form getCanvas drawString: aString at: 8 @ 8 font: aFont color: Color black.
	^ form
]

{ #category : 'helpers' }
CantarellFontsTest >> missingCharacter [
	"A character of the private use area, which no face of Cantarell has"

	^ Character value: 16rE100
]

{ #category : 'running' }
CantarellFontsTest >> setUp [

	super setUp.
	standardFonts := FontsFamilySet standardPointSizes collect: [ :each |
		                 each key -> (StandardFonts perform: each key allButLast asSymbol) ]
]

{ #category : 'helpers' }
CantarellFontsTest >> skipWithoutFreeType [

	CantarellFonts isFreeTypeAvailable ifFalse: [ self skip: 'FreeType is not available' ]
]

{ #category : 'running' }
CantarellFontsTest >> tearDown [

	standardFonts do: [ :each | StandardFonts perform: each key with: each value ].
	super tearDown
]

{ #category : 'tests' }
CantarellFontsTest >> testAllSets [

	self assert: (FontsFamilySet allSets includes: CantarellFonts).
	self assert: (FontsFamilySet named: 'Cantarell') equals: CantarellFonts.
	self assert: CantarellFonts familyNames equals: #( 'Cantarell' ).
	self assert: CantarellFonts uiFamilyName equals: 'Cantarell'.
	self assert: CantarellFonts codeFamilyName equals: 'Source Code Pro'
]

{ #category : 'tests' }
CantarellFontsTest >> testEmbeddedFiles [
	"Each of the 4 Cantarell faces decompresses into its file, whose size and SHA256 it knows"

	self assert: CantarellFonts faces size equals: 4.
	CantarellFonts faces do: [ :each |
		self assert: (each inheritsFrom: FontsEmbeddedFace).
		self assert: (each inheritsFrom: EmbeddedFreeTypeFontDescription).
		self deny: each isAbstract.
		self assert: each canBeInstalled.
		self assert: each isIntact.
		self assert: each fontContents size equals: each fontSize.
		self assert: (each originalFileName endsWith: '.ttf') ]
]

{ #category : 'tests' }
CantarellFontsTest >> testFaces [
	"Every weight and slant of Cantarell resolves to its real embedded face, not simulated"

	self skipWithoutFreeType.
	CantarellFonts install.
	{
		{ LogicalFont weightRegular. 0. 'Regular' }.
		{ LogicalFont weightBold. 0. 'Bold' }.
		{ LogicalFont weightRegular. LogicalFont slantItalic. 'Italic' }.
		{ LogicalFont weightBold. LogicalFont slantItalic. 'Bold Italic' } } do: [ :each |
		| font |
		font := self fontFamily: 'Cantarell' weight: each first slant: each second.
		self assert: (font isKindOf: FreeTypeFont).
		self assert: font familyName equals: 'Cantarell'.
		self assert: font face styleName equals: each third.
		self deny: font isSimulatedStyle ]
]

{ #category : 'tests' }
CantarellFontsTest >> testFamiliesAndStyles [
	"Cantarell is present in the FreeType font provider with its four real non-simulated styles"

	| family styles |
	self skipWithoutFreeType.
	self assert: CantarellFonts install.
	self assert: CantarellFonts isInstalled.
	family := FreeTypeFontProvider current families at: 'Cantarell'.
	styles := (family members reject: [ :each | each isSimulatedStyle ]) collect: [ :each | each styleName ].
	self assert: styles asSet equals: #( 'Regular' 'Bold' 'Italic' 'Bold Italic' ) asSet
]

{ #category : 'tests' }
CantarellFontsTest >> testFontAccessors [
	"The facade loading messages answer LogicalFonts backed by the embedded FreeType faces"

	self skipWithoutFreeType.
	{
		{ CantarellFonts cantarell. 'Cantarell'. 10. 'Regular' }.
		{ CantarellFonts cantarell: 12. 'Cantarell'. 12. 'Regular' }.
		{ CantarellFonts font: 11. 'Cantarell'. 11. 'Regular' }.
		{ CantarellFonts boldFont: 12. 'Cantarell'. 12. 'Bold' }.
		{ CantarellFonts italicFont: 12. 'Cantarell'. 12. 'Italic' }.
		{ CantarellFonts boldItalicFont: 14. 'Cantarell'. 14. 'Bold Italic' } } do: [ :spec |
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
CantarellFontsTest >> testGlyphsOfTheSampleCharacters [
	"Every face draws Cantarell's native Latin, accented Latin and punctuation/currency sample characters"

	self skipWithoutFreeType.
	CantarellFonts install.
	#( #( 400 0 ) #( 700 0 ) #( 400 1 ) #( 700 1 ) ) do: [ :style |
		| font missing |
		font := self
			        fontFamily: 'Cantarell'
			        weight: style first
			        slant: (style second = 1 ifTrue: [ LogicalFont slantItalic ] ifFalse: [ 0 ]).
		missing := (self formOf: (String with: self missingCharacter) font: font) bits.
		self
			assert: (font face ffiGetCharIndex: self missingCharacter asInteger) = 0
			description: [ font printString , ' has a glyph for U+E100' ].
		CantarellFonts sampleCharacters do: [ :character |
			| bits where |
			where := [ font printString , ' (Cantarell ' , style printString , ') U+'
			         , (character asInteger printStringBase: 16) ].
			self
				deny: (font face ffiGetCharIndex: character asInteger) = 0
				description: [ where value , ': no glyph' ].
			bits := (self formOf: (String with: character) font: font) bits.
			self deny: bits = missing description: [ where value , ': drawn as the missing glyph' ].
			self
				assert: (bits anySatisfy: [ :pixel | (pixel bitAnd: 16rFFFFFF) ~= 16rFFFFFF ])
				description: [ where value , ': drawn blank' ] ] ]
]

{ #category : 'tests' }
CantarellFontsTest >> testInstallSharesTheBytes [
	"The FreeType font provider holds the bytes of each face, not a copy of them"

	self skipWithoutFreeType.
	CantarellFonts install.
	CantarellFonts faces do: [ :each |
		self deny: each embeddedFileInfos isEmpty.
		each embeddedFileInfos do: [ :info | self assert: info fileContents identicalTo: each fontContents ] ]
]

{ #category : 'tests' }
CantarellFontsTest >> testInstallSurvivesAnUpdate [
	"Each startup of the image puts the embedded faces in again, keeping Cantarell"

	self skipWithoutFreeType.
	FreeTypeFontProvider current updateEmbeddedFreeTypeFonts.
	self assert: CantarellFonts isInstalled.
	self assert: (CantarellFonts faces allSatisfy: [ :each | EmbeddedFreeTypeFontDescription allSubclasses includes: each ])
]

{ #category : 'tests' }
CantarellFontsTest >> testKeptFacesOutliveTheirFonts [
	"The race that FontsEmbeddedFace keeps its FreeType face against"

	| done faces |
	self skipWithoutFreeType.
	CantarellFonts install.
	faces := Dictionary new.
	done := Semaphore new.
	CantarellFonts faces do: [ :each | self assert: each freeTypeFace notNil ].
	LogicalFont allInstancesDo: [ :each | each clearRealFont ].
	[
	Smalltalk garbageCollect.
	CantarellFonts faces do: [ :each |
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
CantarellFontsTest >> testUseAsDefaultAndSpecificRoles [

	| customCodeFont |
	self skipWithoutFreeType.
	CantarellFonts useAsDefault.
	self assert: CantarellFonts isDefault.
	self assert: FontsFamilySet inUse equals: CantarellFonts.
	self assert: StandardFonts defaultFont familyName equals: 'Cantarell'.
	self assert: StandardFonts codeFont familyName equals: 'Source Code Pro'.
	self assert: StandardFonts windowTitleFont familyName equals: 'Cantarell'.
	self assert: StandardFonts windowTitleFont pointSize equals: 11.

	FontsFamilySet restorePharoDefaults.
	self deny: CantarellFonts isDefault.
	self assert: FontsFamilySet inUse isNil.
	self assert: StandardFonts defaultFont familyName equals: 'Source Sans Pro'.

	customCodeFont := LogicalFont familyName: 'Source Code Pro' pointSize: 12.
	StandardFonts codeFont: customCodeFont.
	CantarellFonts useAsUIFont.
	self assert: StandardFonts defaultFont familyName equals: 'Cantarell'.
	self assert: StandardFonts codeFont pointSize equals: 12.

	FontsFamilySet restorePharoDefaults.
	CantarellFonts useAsWindowTitleFont.
	self assert: StandardFonts windowTitleFont familyName equals: 'Cantarell'.
	self assert: StandardFonts windowTitleFont pointSize equals: 11.
	self assert: StandardFonts defaultFont familyName equals: 'Source Sans Pro'
]
