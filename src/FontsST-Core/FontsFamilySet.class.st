"
I am a set of font families that fonts.st embeds, one for the UI and one for code, and the facade that installs them and makes them the standard fonts of the image. Each of my subclasses is one set, with the faces of its families (`faces`, subclasses of `FontsEmbeddedFace`): `GoogleSansFonts` (package FontsST-GoogleSans) say.

```smalltalk
GoogleSansFonts install.        ""its faces in the FreeType font provider (loading the package does it already)""
GoogleSansFonts useAsDefault.   ""and the standard fonts: the UI fonts and the code font""
GoogleSansFonts isDefault.
FontsFamilySet inUse.          ""the set of the standard fonts, or nil""
FontsFamilySet restorePharoDefaults.   ""Source Sans Pro and Source Code Pro, as in the stock images""
FontsFamilySet allSets.        ""the sets of the image""
FontsFamilySet named: 'Google Sans Flex'.
```

`useAsDefault` sets every standard font at the point size of the stock images (`standardPointSizes`): 10 points, the window titles 11, the balloons and the halos 9. The standard fonts are LogicalFonts of the family names: they survive a save and a restart, as the faces do (`FontsEmbeddedFace`). Windows that are open keep the fonts they have, as with Pharo's own settings of fonts.

It all needs FreeType (`isFreeTypeAvailable`): a VM without it, or an image with its bitmap fonts (`FreeTypeSystemSettings loadFt2Library: false`), draws none of these fonts, and `useAsDefault` signals an error there.
"
Class {
	#name : 'FontsFamilySet',
	#superclass : 'Object',
	#category : 'FontsST-Core',
	#package : 'FontsST-Core'
}

{ #category : 'accessing' }
FontsFamilySet class >> allSets [
	"My concrete subclasses, by name"

	^ (self allSubclasses reject: [ :each | each isAbstract ]) asSortedCollection: [ :a :b | a name <= b name ]
]

{ #category : 'accessing' }
FontsFamilySet class >> boldFont: aNumber [
	"A bold LogicalFont of my UI family at aNumber points, installing my faces first when needed"

	^ self font: aNumber weight: LogicalFont weightBold slant: 0
]

{ #category : 'accessing' }
FontsFamilySet class >> boldItalicFont: aNumber [
	"A bold italic LogicalFont of my UI family at aNumber points, installing my faces first when needed"

	^ self font: aNumber weight: LogicalFont weightBold slant: LogicalFont slantItalic
]

{ #category : 'accessing' }
FontsFamilySet class >> codeFamilyName [
	"The family of the code font"

	^ self subclassResponsibility
]

{ #category : 'accessing' }
FontsFamilySet class >> codeFont: aNumber [
	"A LogicalFont of my code family at aNumber points, installing my faces first when needed"

	self isInstalled ifFalse: [ self install ].
	^ LogicalFont familyName: self codeFamilyName pointSize: aNumber
]

{ #category : 'accessing' }
FontsFamilySet class >> faces [
	"The classes of my faces, subclasses of FontsEmbeddedFace"

	^ self subclassResponsibility
]

{ #category : 'accessing' }
FontsFamilySet class >> familyNames [

	^ { self uiFamilyName. self codeFamilyName }
]

{ #category : 'accessing' }
FontsFamilySet class >> font: aNumber [
	"A regular LogicalFont of my UI family at aNumber points, installing my faces first when needed"

	self isInstalled ifFalse: [ self install ].
	^ LogicalFont familyName: self uiFamilyName pointSize: aNumber
]

{ #category : 'accessing' }
FontsFamilySet class >> font: aNumber weight: weight slant: slant [
	"A LogicalFont of my UI family at aNumber points, weight and slant, installing my faces first when needed"

	self isInstalled ifFalse: [ self install ].
	^ LogicalFont
		  familyName: self uiFamilyName
		  pointSize: aNumber
		  stretchValue: LogicalFont stretchRegular
		  weightValue: weight
		  slantValue: slant
]

{ #category : 'accessing' }
FontsFamilySet class >> italicFont: aNumber [
	"An italic LogicalFont of my UI family at aNumber points, installing my faces first when needed"

	^ self font: aNumber weight: LogicalFont weightRegular slant: LogicalFont slantItalic
]

{ #category : 'accessing' }
FontsFamilySet class >> inUse [
	"The set whose families are the standard fonts, or nil"

	^ self allSets detect: [ :each | each isDefault ] ifNone: [ nil ]
]

{ #category : 'installing' }
FontsFamilySet class >> install [
	"Put my faces into the FreeType font provider, with the other embedded fonts of the image, and answer whether my families are there; the provider keeps the bytes of my faces, not copies of them (FontsEmbeddedFace class>>#shareContents), and my faces keep their FreeType faces (keepFreeTypeFaces). Loading my package does that already when FreeType is on"

	self isFreeTypeAvailable ifFalse: [ ^ false ].
	FreeTypeFontProvider current updateEmbeddedFreeTypeFonts.
	self faces do: [ :each | each shareContents ].
	self keepFreeTypeFaces.
	^ self isInstalled
]

{ #category : 'installing' }
FontsFamilySet class >> keepFreeTypeFaces [
	"Make each of my faces keep its FreeType face (FontsEmbeddedFace class>>#keepFreeTypeFace), once. Before, two full garbage collections: the first finalizes the faces of my bytes that nothing refers to, the second reclaims them, so that the face kept is not one of them"

	(self faces allSatisfy: [ :each | each freeTypeFace notNil ]) ifTrue: [ ^ self ].
	Smalltalk garbageCollect.
	Smalltalk garbageCollect.
	self faces do: [ :each | each keepFreeTypeFace ]
]

{ #category : 'testing' }
FontsFamilySet class >> isAbstract [

	^ self == FontsFamilySet
]

{ #category : 'testing' }
FontsFamilySet class >> isDefault [
	"Whether the standard fonts are of my families: the code font of the code family, the others of the UI family"

	self isAbstract ifTrue: [ ^ false ].
	^ self standardPointSizes allSatisfy: [ :each |
		  | font |
		  font := StandardFonts perform: each key allButLast asSymbol.
		  (font respondsTo: #familyName) and: [
			  font familyName = (self familyNameFor: each key) ] ]
]

{ #category : 'testing' }
FontsFamilySet class >> isFreeTypeAvailable [
	"Whether FreeType draws the fonts of the image"

	^ FreeTypeSystemSettings loadFt2Library and: [
		  [ FT2Library current isAvailable ]
			  on: Error
			  do: [ :error | error return: false ] ]
]

{ #category : 'testing' }
FontsFamilySet class >> isInstalled [
	"Whether the FreeType font provider has my families"

	| families |
	self isFreeTypeAvailable ifFalse: [ ^ false ].
	families := FreeTypeFontProvider current families.
	^ self familyNames allSatisfy: [ :each | families includesKey: each ]
]

{ #category : 'accessing' }
FontsFamilySet class >> named: aString [
	"The set whose UI family is aString, or nil"

	^ self allSets detect: [ :each | each uiFamilyName = aString ] ifNone: [ nil ]
]

{ #category : 'accessing' }
FontsFamilySet class >> familyNameFor: aSelector [
	"The family of the standard font that aSelector (#codeFont: ...) sets"

	^ aSelector = #codeFont:
		  ifTrue: [ self codeFamilyName ]
		  ifFalse: [ self uiFamilyName ]
]

{ #category : 'defaults' }
FontsFamilySet class >> restorePharoDefaults [
	"The standard fonts of the stock Pharo images: Source Sans Pro, and Source Code Pro for code, which Pharo embeds"

	self setStandardFonts: [ :selector |
		selector = #codeFont:
			ifTrue: [ 'Source Code Pro' ]
			ifFalse: [ 'Source Sans Pro' ] ]
]

{ #category : 'defaults' }
FontsFamilySet class >> setStandardFonts: aBlock [
	"Set each standard font to the family that aBlock answers for its setter, at its size of standardPointSizes. The default font first: StandardFonts makes it the default text style"

	self standardPointSizes do: [ :each |
		StandardFonts
			perform: each key
			with: (LogicalFont familyName: (aBlock value: each key) pointSize: each value) ]
]

{ #category : 'defaults' }
FontsFamilySet class >> standardPointSizes [
	"The setters of the standard fonts, with the point sizes of the stock Pharo images"

	^ {
		  (#defaultFont: -> 10).
		  (#codeFont: -> 10).
		  (#listFont: -> 10).
		  (#menuFont: -> 10).
		  (#buttonFont: -> 10).
		  (#windowTitleFont: -> 11).
		  (#balloonFont: -> 9).
		  (#haloFont: -> 9) }
]

{ #category : 'accessing' }
FontsFamilySet class >> uiFamilyName [
	"The family of the fonts of the UI"

	^ self subclassResponsibility
]

{ #category : 'defaults' }
FontsFamilySet class >> useAsDefault [
	"Make my families the standard fonts: the UI family for all of them but the code font"

	self isAbstract ifTrue: [ ^ self error: 'FontsFamilySet is abstract: use one of its subclasses' ].
	self install ifFalse: [
		^ self error: 'FreeType is not available, or has not the families ' , self familyNames printString ].
	self setStandardFonts: [ :selector | self familyNameFor: selector ]
]
