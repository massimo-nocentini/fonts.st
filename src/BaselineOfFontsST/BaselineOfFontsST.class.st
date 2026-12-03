"
I load fonts.st, fonts that Pharo 12 to 15 embed and draw with FreeType, family by family:

- group `Core`: `FontsST-Core`, the embedding of font files into the image (`FontsEmbeddedFace`) and the facade of a set of families (`FontsFamilySet`): install its faces, make them the standard fonts of the UI and the code font, restore Pharo's;
- group `GoogleSans`: `Core` and `FontsST-GoogleSans`, `GoogleSansFonts`: Google Sans Flex and Google Sans Code with the glyphs of Noto fonts that they lack (Greek, Cyrillic, arrows, mathematical and technical symbols), a Modified Version under the SIL Open Font License 1.1 that keeps their names (the name table records the modification);
- group `Tests`: `FontsST-Tests`;
- group `default`: `GoogleSans` and `Tests`.

Loading changes no font of the UI: `GoogleSansFonts useAsDefault` does.

```smalltalk
Metacello new
	baseline: 'FontsST';
	repository: 'github://massimo-nocentini/fonts.st:master/src';
	load
```

`repository: 'tonel:///path/to/fonts.st/src'` loads a local clone.
"
Class {
	#name : 'BaselineOfFontsST',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfFontsST',
	#package : 'BaselineOfFontsST'
}

{ #category : 'baselines' }
BaselineOfFontsST >> baseline: spec [

	<baseline>
	spec for: #common do: [
		spec
			package: 'FontsST-Core';
			package: 'FontsST-GoogleSans' with: [
				spec
					requires: #( 'FontsST-Core' );
					postLoadDoIt: #fontsPostLoad ];
			package: 'FontsST-Tests' with: [ spec requires: #( 'FontsST-GoogleSans' ) ].
		spec
			group: 'Core' with: #( 'FontsST-Core' );
			group: 'GoogleSans' with: #( 'Core' 'FontsST-GoogleSans' );
			group: 'Tests' with: #( 'FontsST-Tests' );
			group: 'default' with: #( 'GoogleSans' 'Tests' ) ]
]

{ #category : 'doits' }
BaselineOfFontsST >> fontsPostLoad [
	"A new version of the faces forgets the bytes of the older one, and the FreeType font provider lists the families (the standard fonts are left as they are)"

	(Smalltalk globals at: #FontsFamilySet ifAbsent: [ nil ]) ifNotNil: [ :sets |
		sets allSets do: [ :each |
			each faces do: [ :face | face reset ].
			each install ] ]
]
