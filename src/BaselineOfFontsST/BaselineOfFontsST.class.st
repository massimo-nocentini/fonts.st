"
I load fonts.st, fonts that Pharo 12 to 15 embed and draw with FreeType, family by family:

- group `Core`: `FontsST-Core`, the embedding of font files into the image (`FontsEmbeddedFace`) and the facade of a set of families (`FontsFamilySet`): install its faces, make them the standard fonts of the UI and the code font, restore Pharo's;
- group `GoogleSans`: `Core` and `FontsST-GoogleSans`, `GoogleSansFonts`, `GoogleSans` and `GoogleSansCodeFonts`, each in its own tag (`GoogleSansFlex`, `GoogleSans`, `GoogleSansCode`): Google Sans Flex and Google Sans Code with the glyphs of Noto fonts that they lack (Greek, Cyrillic, arrows, mathematical and technical symbols), plus Google Sans (pure static instances with its full native glyph coverage), under the SIL Open Font License 1.1 that keeps their names (the name table records the modification);
- group `Noto`: `Core` and `FontsST-Noto`, `NotoFonts` and the per-family sets (`NotoSansFonts`, `NotoSerifFonts`, `NotoSansMonoFonts`, `NotoSansDisplayFonts`, `NotoSansSymbolsFonts`), each in its own tag: static instances of Noto Sans, Noto Serif, Noto Sans Mono (with 10-degree slanted oblique italics), Noto Sans Display and Noto Sans Symbols with their full native glyph coverage, under the SIL Open Font License 1.1;
- group `Cantarell`: `Core` and `FontsST-Cantarell`, `CantarellFonts`: unmodified static TTF faces of Cantarell (Regular, Bold, Italic, Bold Italic, Version 1.004) with its native Latin, Latin Extended and punctuation/currency coverage, under the SIL Open Font License 1.1;
- group `Tests`: `FontsST-Tests` (for `GoogleSans`);
- group `NotoTests`: `FontsST-Noto-Tests` (for `Noto`);
- group `CantarellTests`: `FontsST-Cantarell-Tests` (for `Cantarell`);
- group `All`: `GoogleSans`, `Noto`, `Cantarell`, `Tests`, `NotoTests` and `CantarellTests`;
- group `default`: `GoogleSans` and `Tests`.

Loading changes no font of the UI: `GoogleSansFonts useAsDefault`, `NotoSansFonts useAsDefault` or `CantarellFonts useAsDefault` (or `NotoSerifFonts useAsDefault`, `NotoSansDisplayFonts useAsDefault`, `NotoSansMonoFonts useAsCodeFont`) does.

```smalltalk
Metacello new
	baseline: 'FontsST';
	repository: 'github://massimo-nocentini/fonts.st:master/src';
	load: 'Noto'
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
			package: 'FontsST-Noto' with: [
				spec
					requires: #( 'FontsST-Core' );
					postLoadDoIt: #fontsPostLoad ];
			package: 'FontsST-Cantarell' with: [
				spec
					requires: #( 'FontsST-Core' );
					postLoadDoIt: #fontsPostLoad ];
			package: 'FontsST-Tests' with: [ spec requires: #( 'FontsST-GoogleSans' ) ];
			package: 'FontsST-Noto-Tests' with: [ spec requires: #( 'FontsST-Noto' ) ];
			package: 'FontsST-Cantarell-Tests' with: [ spec requires: #( 'FontsST-Cantarell' ) ].
		spec
			group: 'Core' with: #( 'FontsST-Core' );
			group: 'GoogleSans' with: #( 'Core' 'FontsST-GoogleSans' );
			group: 'Noto' with: #( 'Core' 'FontsST-Noto' );
			group: 'Cantarell' with: #( 'Core' 'FontsST-Cantarell' );
			group: 'Tests' with: #( 'FontsST-Tests' );
			group: 'NotoTests' with: #( 'FontsST-Noto-Tests' );
			group: 'CantarellTests' with: #( 'FontsST-Cantarell-Tests' );
			group: 'All' with: #( 'GoogleSans' 'Noto' 'Cantarell' 'Tests' 'NotoTests' 'CantarellTests' );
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
