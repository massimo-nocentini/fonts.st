"
I load fonts.st, fonts that Pharo 12 to 15 embed and draw with FreeType, family by family:

- group `Core`: `FontsST-Core`, the embedding of font files into the image (`FontsEmbeddedFace`) and the facade of a set of families (`FontsFamilySet`): install its faces, make them the standard fonts of the UI and the code font, restore Pharo's;
- group `GoogleSans`: `Core` and `FontsST-GoogleSans`, `GoogleSansFonts`, `GoogleSans` and `GoogleSansCodeFonts`, each in its own tag (`GoogleSansFlex`, `GoogleSans`, `GoogleSansCode`): Google Sans Flex and Google Sans Code with the glyphs of Noto fonts that they lack (Greek, Cyrillic, arrows, mathematical and technical symbols), plus Google Sans (pure static instances with its full native glyph coverage), under the SIL Open Font License 1.1 that keeps their names (the name table records the modification);
- group `Noto`: `Core` and `FontsST-Noto`, `NotoFonts` and the per-family sets (`NotoSansFonts`, `NotoSerifFonts`, `NotoSansMonoFonts`, `NotoSansDisplayFonts`, `NotoSansSymbolsFonts`), each in its own tag: static instances of Noto Sans, Noto Serif, Noto Sans Mono (with 10-degree slanted oblique italics), Noto Sans Display and Noto Sans Symbols with their full native glyph coverage, under the SIL Open Font License 1.1;
- group `Cantarell`: `Core` and `FontsST-Cantarell`, `CantarellFonts`: unmodified static TTF faces of Cantarell (Regular, Bold, Italic, Bold Italic, Version 1.004) with its native Latin, Latin Extended and punctuation/currency coverage, under the SIL Open Font License 1.1;
- group `Luxi`: `Core` and `FontsST-Luxi`, `LuxiFonts` and the per-family sets (`LuxiSansFonts`, `LuxiSerifFonts`, `LuxiMonoFonts`), each in its own tag: unmodified static TTF faces of Luxi Sans, Luxi Serif and Luxi Mono (`luxis{r,b,ri,bi}.ttf`, `luxir{r,b,ri,bi}.ttf`, `luxim{r,b,ri,bi}.ttf`, Version 1.2), distributed byte-for-byte unmodified under the Bigelow & Holmes Inc. and URW++ GmbH license (`COPYRIGHT-Luxi.txt`);
- group `RedHat`: `Core` and `FontsST-RedHat`, `RedHatFonts` and the per-family sets (`RedHatTextFonts`, `RedHatDisplayFonts`, `RedHatMonoFonts`), each in its own tag: static instances of Red Hat Text, Red Hat Display and Red Hat Mono at wght 400 and 700, under the SIL Open Font License 1.1;
- group `Croscore`: `Core` and `FontsST-Croscore`, `CroscoreFonts` and the per-family sets (`ArimoFonts`, `TinosFonts`, `CousineFonts`), each in its own tag: static instances of Arimo at wght 400 and 700 together with the unmodified static TTF faces of Tinos and Cousine, with their full native pan-script coverage, under the SIL Open Font License 1.1;
- group `Tests`: `FontsST-Tests` (for `GoogleSans`);
- group `NotoTests`: `FontsST-Noto-Tests` (for `Noto`);
- group `CantarellTests`: `FontsST-Cantarell-Tests` (for `Cantarell`);
- group `LuxiTests`: `FontsST-Luxi-Tests` (for `Luxi`);
- group `RedHatTests`: `FontsST-RedHat-Tests` (for `RedHat`);
- group `CroscoreTests`: `FontsST-Croscore-Tests` (for `Croscore`);
- group `All`: `GoogleSans`, `Noto`, `Cantarell`, `Luxi`, `RedHat`, `Croscore`, `Tests`, `NotoTests`, `CantarellTests`, `LuxiTests`, `RedHatTests` and `CroscoreTests`;
- group `default`: `GoogleSans` and `Tests`.

Loading changes no font of the UI: `GoogleSansFonts useAsDefault`, `NotoSansFonts useAsDefault`, `CantarellFonts useAsDefault`, `LuxiSansFonts useAsDefault`, `RedHatTextFonts useAsDefault` or `ArimoFonts useAsDefault` (or `NotoSerifFonts useAsDefault`, `NotoSansDisplayFonts useAsDefault`, `NotoSansMonoFonts useAsCodeFont`) does.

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
					postLoadDoIt: #googleSansPostLoad ];
			package: 'FontsST-Noto' with: [
				spec
					requires: #( 'FontsST-Core' );
					postLoadDoIt: #notoPostLoad ];
			package: 'FontsST-Cantarell' with: [
				spec
					requires: #( 'FontsST-Core' );
					postLoadDoIt: #cantarellPostLoad ];
			package: 'FontsST-Luxi' with: [
				spec
					requires: #( 'FontsST-Core' );
					postLoadDoIt: #luxiPostLoad ];
			package: 'FontsST-RedHat' with: [
				spec
					requires: #( 'FontsST-Core' );
					postLoadDoIt: #redHatPostLoad ];
			package: 'FontsST-Croscore' with: [
				spec
					requires: #( 'FontsST-Core' );
					postLoadDoIt: #croscorePostLoad ];
			package: 'FontsST-Tests' with: [ spec requires: #( 'FontsST-GoogleSans' ) ];
			package: 'FontsST-Noto-Tests' with: [ spec requires: #( 'FontsST-Noto' ) ];
			package: 'FontsST-Cantarell-Tests' with: [ spec requires: #( 'FontsST-Cantarell' ) ];
			package: 'FontsST-Luxi-Tests' with: [ spec requires: #( 'FontsST-Luxi' ) ];
			package: 'FontsST-RedHat-Tests' with: [ spec requires: #( 'FontsST-RedHat' ) ];
			package: 'FontsST-Croscore-Tests' with: [ spec requires: #( 'FontsST-Croscore' ) ].
		spec
			group: 'Core' with: #( 'FontsST-Core' );
			group: 'GoogleSans' with: #( 'Core' 'FontsST-GoogleSans' );
			group: 'Noto' with: #( 'Core' 'FontsST-Noto' );
			group: 'Cantarell' with: #( 'Core' 'FontsST-Cantarell' );
			group: 'Luxi' with: #( 'Core' 'FontsST-Luxi' );
			group: 'RedHat' with: #( 'Core' 'FontsST-RedHat' );
			group: 'Croscore' with: #( 'Core' 'FontsST-Croscore' );
			group: 'Tests' with: #( 'FontsST-Tests' );
			group: 'NotoTests' with: #( 'FontsST-Noto-Tests' );
			group: 'CantarellTests' with: #( 'FontsST-Cantarell-Tests' );
			group: 'LuxiTests' with: #( 'FontsST-Luxi-Tests' );
			group: 'RedHatTests' with: #( 'FontsST-RedHat-Tests' );
			group: 'CroscoreTests' with: #( 'FontsST-Croscore-Tests' );
			group: 'All' with: #( 'GoogleSans' 'Noto' 'Cantarell' 'Luxi' 'RedHat' 'Croscore' 'Tests' 'NotoTests' 'CantarellTests' 'LuxiTests' 'RedHatTests' 'CroscoreTests' );
			group: 'default' with: #( 'GoogleSans' 'Tests' ) ]
]

{ #category : 'doits' }
BaselineOfFontsST >> cantarellPostLoad [

	self installPackageFacade: #CantarellFonts
]

{ #category : 'doits' }
BaselineOfFontsST >> croscorePostLoad [

	self installPackageFacade: #CroscoreFonts
]

{ #category : 'doits' }
BaselineOfFontsST >> fontsPostLoad [
	"A new version of the faces forgets the bytes of the older one, and the FreeType font provider lists the families in one deduplicated pass (the standard fonts are left as they are)"

	(Smalltalk globals at: #FontsFamilySet ifAbsent: [ nil ]) ifNotNil: [ :sets |
		| faces |
		faces := IdentitySet new.
		sets allSets do: [ :each | faces addAll: each faces ].
		faces do: [ :face | face reset ].
		sets isFreeTypeAvailable ifFalse: [ ^ self ].
		FreeTypeFontProvider current updateEmbeddedFreeTypeFonts.
		faces do: [ :face | face shareContents ].
		(faces allSatisfy: [ :face | face freeTypeFace notNil ]) ifFalse: [
			Smalltalk garbageCollect.
			Smalltalk garbageCollect.
			faces do: [ :face | face keepFreeTypeFace ] ] ]
]

{ #category : 'doits' }
BaselineOfFontsST >> googleSansPostLoad [

	self installPackageFacade: #GoogleSansFonts
]

{ #category : 'private' }
BaselineOfFontsST >> installPackageFacade: aSymbol [
	"Reset and install the unique faces of the package facade named aSymbol in a single pass"

	(Smalltalk globals at: aSymbol ifAbsent: [ nil ]) ifNotNil: [ :facade |
		| faces |
		faces := (facade respondsTo: #allFaces)
			         ifTrue: [ facade allFaces ]
			         ifFalse: [ facade faces ].
		faces do: [ :face | face reset ].
		(facade respondsTo: #installAll)
			ifTrue: [ facade installAll ]
			ifFalse: [ facade install ] ]
]

{ #category : 'doits' }
BaselineOfFontsST >> luxiPostLoad [

	self installPackageFacade: #LuxiFonts
]

{ #category : 'doits' }
BaselineOfFontsST >> notoPostLoad [

	self installPackageFacade: #NotoFonts
]

{ #category : 'doits' }
BaselineOfFontsST >> redHatPostLoad [

	self installPackageFacade: #RedHatFonts
]
