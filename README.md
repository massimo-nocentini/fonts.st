# fonts.st

Fonts that a Pharo image (12 to 15) embeds and draws with FreeType, family by
family, and a facade that makes them the fonts of the UI and of code.

```smalltalk
Metacello new
	baseline: 'FontsST';
	repository: 'github://massimo-nocentini/fonts.st:master/src';
	load.

GoogleSansFonts useAsDefault.           "the UI in Google Sans Flex, code in Google Sans Code"
GoogleSans useAsDefault.                "the UI in Google Sans, code in Google Sans Code"
GoogleSansCodeFonts useAsCodeFont.      "code in Google Sans Code (keep current UI font)"
GoogleSansFonts googleSans: 12.         "direct LogicalFont of Google Sans 12 pt"
GoogleSansFonts googleSansFlex: 12.     "direct LogicalFont of Google Sans Flex 12 pt"
GoogleSansFonts googleSansCode: 10.     "direct LogicalFont of Google Sans Code 10 pt"
FontsFamilySet restorePharoDefaults.    "Source Sans Pro and Source Code Pro, as in the stock images"
```

To load the five Noto families (`FontsST-Noto`, group `Noto`, with one package tag per family):

```smalltalk
Metacello new
	baseline: 'FontsST';
	repository: 'github://massimo-nocentini/fonts.st:master/src';
	load: 'Noto'.

NotoFonts install.                    "install all five Noto families into FreeType"
NotoSansFonts useAsDefault.           "UI in Noto Sans, code in Noto Sans Mono"
NotoSerifFonts useAsDefault.          "UI in Noto Serif, code in Noto Sans Mono"
NotoSansDisplayFonts useAsDefault.    "UI in Noto Sans Display, code in Noto Sans Mono"
NotoSansMonoFonts useAsCodeFont.      "code in Noto Sans Mono (keep current UI font)"
NotoSansDisplayFonts useAsWindowTitleFont.

"Direct LogicalFont access (installs into FreeType when needed):"
NotoFonts notoSans: 12.
NotoFonts notoSerif: 12.
NotoFonts notoSansMono: 10.
NotoFonts notoSansDisplay: 14.
NotoFonts notoSansSymbols: 12.
```

`load: 'Cantarell'` loads Cantarell (`FontsST-Cantarell`):

```smalltalk
Metacello new
	baseline: 'FontsST';
	repository: 'github://massimo-nocentini/fonts.st:master/src';
	load: 'Cantarell'.

CantarellFonts install.                "install Cantarell into FreeType"
CantarellFonts useAsDefault.           "UI in Cantarell, code in Source Code Pro"
CantarellFonts useAsUIFont.            "UI in Cantarell, keeping the current code font"
CantarellFonts useAsWindowTitleFont.
CantarellFonts cantarell: 12.          "direct LogicalFont of Cantarell 12 pt"
```

`load: 'Luxi'` loads Luxi Sans, Luxi Serif and Luxi Mono (`FontsST-Luxi`, one package tag per family):

```smalltalk
Metacello new
	baseline: 'FontsST';
	repository: 'github://massimo-nocentini/fonts.st:master/src';
	load: 'Luxi'.

LuxiFonts install.                     "install Luxi Sans, Luxi Serif and Luxi Mono into FreeType"
LuxiSansFonts useAsDefault.            "UI in Luxi Sans, code in Luxi Mono"
LuxiSerifFonts useAsDefault.           "UI in Luxi Serif, code in Luxi Mono"
LuxiMonoFonts useAsCodeFont.           "code in Luxi Mono (keep current UI font)"
LuxiFonts luxiSans: 12.
LuxiFonts luxiSerif: 12.
LuxiFonts luxiMono: 10.
```

`load: 'RedHat'` loads Red Hat Text, Red Hat Display and Red Hat Mono (`FontsST-RedHat`, one package tag per family):

```smalltalk
Metacello new
	baseline: 'FontsST';
	repository: 'github://massimo-nocentini/fonts.st:master/src';
	load: 'RedHat'.

RedHatFonts install.                   "install Red Hat Text, Display and Mono into FreeType"
RedHatTextFonts useAsDefault.          "UI in Red Hat Text, code in Red Hat Mono"
RedHatDisplayFonts useAsDefault.       "UI in Red Hat Display, code in Red Hat Mono"
RedHatDisplayFonts useAsWindowTitleFont.
RedHatMonoFonts useAsCodeFont.
RedHatFonts redHatText: 12.
RedHatFonts redHatDisplay: 14.
RedHatFonts redHatMono: 10.
```

`load: 'Croscore'` loads Arimo, Tinos and Cousine (`FontsST-Croscore`, one package tag per family):

```smalltalk
Metacello new
	baseline: 'FontsST';
	repository: 'github://massimo-nocentini/fonts.st:master/src';
	load: 'Croscore'.

CroscoreFonts install.                 "install Arimo, Tinos and Cousine into FreeType"
ArimoFonts useAsDefault.               "UI in Arimo, code in Cousine"
TinosFonts useAsDefault.               "UI in Tinos, code in Cousine"
CousineFonts useAsCodeFont.            "code in Cousine (keep current UI font)"
CroscoreFonts arimo: 12.
CroscoreFonts tinos: 12.
CroscoreFonts cousine: 10.
```

`load: 'All'` loads `GoogleSans`, `Noto`, `Cantarell`, `Luxi`, `RedHat` and `Croscore` with their test suites (`FontsST-Tests`, `FontsST-Noto-Tests`, `FontsST-Cantarell-Tests`, `FontsST-Luxi-Tests`, `FontsST-RedHat-Tests` and `FontsST-Croscore-Tests`). `repository: 'tonel:///path/to/fonts.st/src'` loads a local clone.  (The
baseline is `BaselineOfFontsST`, and the packages `FontsST-*`: Pharo 15 has a
`BaselineOfFonts` and packages `Fonts-*` of its own.)

## The families

| Set | Families | Faces | Made from | Licence |
|:---|:---|:---|:---|:---|
| `GoogleSansFonts`, `GoogleSans`, `GoogleSansCodeFonts` (group `GoogleSans`, package `FontsST-GoogleSans` with one tag per family) | Google Sans Flex (UI), Google Sans (UI), Google Sans Code (code) | Regular, Bold, Italic, Bold Italic of each (12 faces) | Google Sans Flex and Google Sans Code (with Noto glyphs added), plus Google Sans (pure static instances at opsz 18, GRAD 0, wght 400/700, keeping full native glyph coverage) | SIL Open Font License 1.1 ([OFL.txt](OFL.txt)) |
| `NotoFonts` / `NotoSansFonts`, `NotoSerifFonts`, `NotoSansMonoFonts`, `NotoSansDisplayFonts`, `NotoSansSymbolsFonts` (group `Noto`, package `FontsST-Noto` with one tag per family) | Noto Sans, Noto Serif, Noto Sans Mono, Noto Sans Display, Noto Sans Symbols | Regular, Bold, Italic, Bold Italic of Noto Sans, Noto Serif, Noto Sans Mono (10° slanted oblique italic) and Noto Sans Display; Regular and Bold of Noto Sans Symbols (18 faces) | Variable TTFs of Noto Sans, Noto Serif, Noto Sans Mono, Noto Sans Display and Noto Sans Symbols from google/fonts, keeping their full native glyph coverage | SIL Open Font License 1.1 ([OFL.txt](OFL.txt)) |
| `CantarellFonts` (group `Cantarell`, package `FontsST-Cantarell`) | Cantarell (UI, paired with Pharo's embedded Source Code Pro for code) | Regular, Bold, Italic, Bold Italic (4 faces) | Unmodified static TTFs of Cantarell Version 1.004 from google/fonts (`ofl/cantarell/`), keeping their full native Latin, Latin Extended and punctuation/currency coverage | SIL Open Font License 1.1 ([OFL.txt](OFL.txt)) |
| `LuxiFonts` / `LuxiSansFonts`, `LuxiSerifFonts`, `LuxiMonoFonts` (group `Luxi`, package `FontsST-Luxi` with one tag per family) | Luxi Sans (UI), Luxi Serif (UI), Luxi Mono (code) | Regular, Bold, Oblique, Bold Oblique of each (12 faces) | Unmodified static TTFs `luxis{r,b,ri,bi}.ttf`, `luxir{r,b,ri,bi}.ttf`, `luxim{r,b,ri,bi}.ttf` (Version 1.2) from `neeeeow/Bluecurve` (`fonts/`), staged byte-for-byte unmodified | Bigelow & Holmes Inc. / URW++ GmbH ([COPYRIGHT-Luxi.txt](COPYRIGHT-Luxi.txt)) |
| `RedHatFonts` / `RedHatTextFonts`, `RedHatDisplayFonts`, `RedHatMonoFonts` (group `RedHat`, package `FontsST-RedHat` with one tag per family) | Red Hat Text (UI), Red Hat Display (UI / window titles), Red Hat Mono (code) | Regular, Bold, Italic, Bold Italic of each (12 faces) | Variable TTFs of Red Hat Text, Red Hat Display and Red Hat Mono from google/fonts (`ofl/redhattext`, `ofl/redhatdisplay`, `ofl/redhatmono`), instantiated at wght 400 and 700 | SIL Open Font License 1.1 ([OFL.txt](OFL.txt)) |
| `CroscoreFonts` / `ArimoFonts`, `TinosFonts`, `CousineFonts` (group `Croscore`, package `FontsST-Croscore` with one tag per family) | Arimo (UI), Tinos (UI), Cousine (code) | Regular, Bold, Italic, Bold Italic of each (12 faces) | Static instances of variable Arimo (`ofl/arimo`) at wght 400 and 700, plus unmodified static TTFs of Tinos (`ofl/tinos`) and Cousine (`ofl/cousine`) from google/fonts, keeping their pan-script glyph coverage | SIL Open Font License 1.1 ([OFL.txt](OFL.txt)) |

### Google Sans Flex and Google Sans Code, with Noto glyphs

Google Sans Flex and Google Sans Code are variable fonts with Latin glyphs
only (Google Sans Code has a few arrows): no Greek, no Cyrillic, no λ, no
mathematical operators.  Pharo's FreeType text has no fallback from glyph to
glyph, so a missing glyph is drawn as a box.  The faces here are static
instances of those fonts with the glyphs that they lack taken from Noto
fonts: a Modified Version under the OFL.  Neither OFL.txt of the Google fonts
declares a Reserved Font Name, so the faces keep the family names Google Sans
Flex and Google Sans Code, which identify them.  The modification is recorded
in the name table of each face instead: the version string (nameID 5) is
`Version 5.000; with Noto glyphs added (fonts.st)` (6.001 for Google Sans
Code), the description (nameID 10) says from which instance and which Noto
fonts, the unique identifier (nameID 3) is `5.000;fonts.st;GoogleSansFlex-Regular`
and so on, and the copyright notice (nameID 0) holds those of every source,
next to the fields of the OFL (nameID 13 and 14).  An image that also finds
the original Google fonts among the files of the system (Pharo looks there
only when asked: `FreeTypeSettings updateFontsAtImageStartup`) has two faces
of one family and style.

- **Google Sans Flex**: at opsz 12 (the optical size for text of
  10 to 12 points, those of Pharo's UI; the font's default is 18), wdth 100,
  ROND 0; Regular and Bold at wght 400 and 700, Italic and Bold Italic at slnt
  -10, as the italic named instances of the font (an oblique).  Glyphs added
  from Noto Sans, Noto Sans Symbols, Noto Sans Math and Noto Sans Symbols 2,
  in this order.
- **Google Sans Code**: at wght 400 and 700, upright and
  italic (its two files).  Glyphs added from Noto Sans Mono, Noto Sans
  Symbols, Noto Sans Math and Noto Sans Symbols 2, each one cell wide (1200
  units, as every glyph of Google Sans Code): monospaced throughout.
- **Google Sans** (`GoogleSans`, tag `GoogleSans`): pure static instances of
  `GoogleSans[GRAD,opsz,wght].ttf` and `GoogleSans-Italic[GRAD,opsz,wght].ttf`
  at `opsz` 18, `GRAD` 0 and `wght` 400 / 700 (Regular, Bold, Italic, Bold
  Italic), keeping their full native glyph coverage (Latin, Greek, Cyrillic,
  arrows, mathematical operators, check marks, and pan-script coverage).

What is added, when the Google font lacks it: Latin-1, Latin Extended-A and
-B, Latin Extended Additional, the spacing modifier letters, Greek and
Coptic, Cyrillic and its supplement, general punctuation (not its format
characters), superscripts and subscripts, currency symbols, letterlike
symbols (ℕ ℤ ℝ …), number forms, arrows, mathematical operators,
miscellaneous technical symbols (⌘ ⌥ ⌃ ⎋ ⌫ ⏎ …), box drawing and blocks,
geometric shapes, miscellaneous symbols U+2600 to U+266F and ⚠ ⚡, dingbats
(✓ ✗ …), the mathematical symbols U+27C0 to U+27EF (⟨ ⟩ …), the
supplemental arrows U+27F0 to U+27FF (⟶ ⟹ …) and U+FFFD: about 2170 code
points per face (each face has about 2860 glyphs, and 340 to 460 KB).  Marks
(Mn, Me) are left out: Pharo positions none.

How (`tools/google-sans/build.py`): each source is scaled so that its capital
H is as tall as the Google font's (Noto ×2.0056 to the 2000 units per em of
the Google fonts); the variable ones (Noto Sans, Noto Sans Mono, Noto Sans
Symbols) are instantiated at the weight whose stem of H, scaled, is the Google
font's (about wght 436 and 740 for Google Sans Flex, 417 and 758 for
Google Sans Code); Noto Sans Math and Noto Sans Symbols 2 have one weight, 400, also in
the bold faces.  In the italic faces the upright Noto glyphs are slanted by
10 degrees, as the Google fonts are.  The glyphs are decomposed, unhinted,
and kept within the extent of the font's own glyphs (OS/2 usWin*); in the
code font a glyph wider than 90% of the cell is made smaller and centred.

### Noto Sans, Noto Serif, Noto Sans Mono, Noto Sans Display and Noto Sans Symbols

Package `FontsST-Noto` (group `Noto`) embeds static instances of five variable
Noto families from the same pinned `google/fonts` commit, organized into one
package tag per family (`NotoSans`, `NotoSerif`, `NotoSansMono`,
`NotoSansDisplay`, `NotoSansSymbols`) with an umbrella facade `NotoFonts` at
the package root:

- **Noto Sans** (`NotoSansFonts`, tag `NotoSans`): Regular, Bold, Italic and Bold
  Italic at `wdth` 100 and `wght` 400 / 700, keeping full native glyph coverage.
- **Noto Serif** (`NotoSerifFonts`, tag `NotoSerif`): Regular, Bold, Italic and
  Bold Italic at `wdth` 100 and `wght` 400 / 700.
- **Noto Sans Mono** (`NotoSansMonoFonts`, tag `NotoSansMono`): Regular and Bold
  at `wdth` 100 and `wght` 400 / 700, plus Italic and Bold Italic slanted by 10°
  about half the x-height (since Noto Sans Mono has no native italic) while
  preserving fixed-pitch advances.
- **Noto Sans Display** (`NotoSansDisplayFonts`, tag `NotoSansDisplay`): Regular,
  Bold, Italic and Bold Italic at `wdth` 100 and `wght` 400 / 700.
- **Noto Sans Symbols** (`NotoSansSymbolsFonts`, tag `NotoSansSymbols`): Regular
  and Bold at `wght` 400 / 700 (no italic).

None of the five Noto sources declares a Reserved Font Name under the OFL 1.1,
so the static faces keep their family names and record the static instantiation
(and oblique slant for Noto Sans Mono Italic / Bold Italic) in their name
tables (`nameID` 3, 5, 10) alongside the original copyright, trademark and OFL
fields.

### Cantarell

Package `FontsST-Cantarell` (group `Cantarell`) embeds the four unmodified
static TTF faces of **Cantarell** (Regular, Bold, Italic and Bold Italic,
Version 1.004) from the same pinned `google/fonts` commit (`ofl/cantarell/`),
preserving their full native Latin, Latin Extended and punctuation/currency
glyph coverage (391 glyphs per face, ~181 KB uncompressed total).  Cantarell is
paired with Pharo's embedded `Source Code Pro` for `useAsDefault` so group
`Cantarell` works standalone without requiring `GoogleSans` or `Noto`, and also
provides `CantarellFonts useAsUIFont` to switch only the UI fonts while keeping
whichever code font is currently active.  Cantarell is licensed under the SIL
Open Font License 1.1 with no Reserved Font Name.

### Luxi Sans, Luxi Serif and Luxi Mono

Package `FontsST-Luxi` (group `Luxi`) embeds the 12 unmodified static TTF faces
of **Luxi Sans** (`luxis{r,b,ri,bi}.ttf`), **Luxi Serif** (`luxir{r,b,ri,bi}.ttf`)
and **Luxi Mono** (`luxim{r,b,ri,bi}.ttf`, Version 1.2) from a pinned commit of
`neeeeow/Bluecurve` (`fonts/`), organized into one package tag per family
(`LuxiSans`, `LuxiSerif`, `LuxiMono`) with an umbrella facade `LuxiFonts` at the
package root.  Each family has `Regular`, `Bold`, `Oblique` and `Bold Oblique`
styles (391–395 glyphs per face, ~903 KB uncompressed total), preserving their
native Latin, Latin Extended and punctuation/currency coverage.  Because the
Bigelow & Holmes Inc. and URW++ GmbH license ([COPYRIGHT-Luxi.txt](COPYRIGHT-Luxi.txt))
forbids any modification of the font files, `tools/luxi/build.py` stages all 12
TTF files byte-for-byte unmodified after SHA-256 verification and verifies
`COPYRIGHT-Luxi.txt` byte-for-byte against upstream `fonts/COPYRIGHT.BH`.

### Red Hat Text, Red Hat Display and Red Hat Mono

Package `FontsST-RedHat` (group `RedHat`) embeds 12 static instances of the
three variable Red Hat families from the same pinned `google/fonts` commit
(`ofl/redhattext`, `ofl/redhatdisplay`, `ofl/redhatmono`), organized into one
package tag per family (`RedHatText`, `RedHatDisplay`, `RedHatMono`) with an
umbrella facade `RedHatFonts` at the package root: Regular, Bold, Italic and
Bold Italic at `wght` 400 and 700, keeping their native Latin, Latin Extended
and punctuation/currency coverage under the SIL Open Font License 1.1 with no
Reserved Font Name (recording the static instantiation in `nameID` 3, 5, 10).

### Croscore: Arimo, Tinos and Cousine

Package `FontsST-Croscore` (group `Croscore`) embeds 12 static faces of the
three pan-script Croscore families from the same pinned `google/fonts` commit,
organized into one package tag per family (`Arimo`, `Tinos`, `Cousine`) with an
umbrella facade `CroscoreFonts` at the package root:

- **Arimo** (`ArimoFonts`, tag `Arimo`): static instances of `Arimo[wght].ttf`
  and `Arimo-Italic[wght].ttf` at `wght` 400 and 700 (recording the static
  instantiation in `nameID` 3, 5, 10).
- **Tinos** (`TinosFonts`, tag `Tinos`): the four unmodified static TTF faces of
  `ofl/tinos/` (Version 1.340).
- **Cousine** (`CousineFonts`, tag `Cousine`): the four unmodified static TTF
  faces of `ofl/cousine/` (Version 1.241, monospaced at 1229 units).

All three Croscore families preserve their full native pan-script coverage
(Latin, Greek, Cyrillic, Hebrew, Vietnamese, arrows, mathematical operators and
currency) under the SIL Open Font License 1.1 with no Reserved Font Name.

## Building the fonts again

The fonts are not in the repository as files: the classes of
`src/FontsST-GoogleSans`, `src/FontsST-Noto`, `src/FontsST-Cantarell`,
`src/FontsST-Luxi`, `src/FontsST-RedHat` and `src/FontsST-Croscore` hold
them, gzipped and in Base64, generated from the files that each `build.py`
writes or stages.

```sh
tools/google-sans/regenerate.sh /some/work/dir                # build, check SHA256SUMS, write the classes
tools/google-sans/regenerate.sh /some/work/dir --write-sums   # after a change of build.py

tools/noto/regenerate.sh /some/work/dir                       # build, check SHA256SUMS, write the classes
tools/noto/regenerate.sh /some/work/dir --write-sums          # after a change of build.py

tools/cantarell/regenerate.sh /some/work/dir                  # verify, check SHA256SUMS, write the classes
tools/cantarell/regenerate.sh /some/work/dir --write-sums     # after a change of build.py

tools/luxi/regenerate.sh /some/work/dir                       # verify unmodified TTFs, check SHA256SUMS, write the classes
tools/luxi/regenerate.sh /some/work/dir --write-sums          # after a change of build.py

tools/redhat/regenerate.sh /some/work/dir                     # build, check SHA256SUMS, write the classes
tools/redhat/regenerate.sh /some/work/dir --write-sums        # after a change of build.py

tools/croscore/regenerate.sh /some/work/dir                   # build/verify, check SHA256SUMS, write the classes
tools/croscore/regenerate.sh /some/work/dir --write-sums      # after a change of build.py
```

`build.py` downloads its sources from google/fonts at a fixed commit, each
into a directory of its own, checks each against its SHA256 before reading
it, and never runs anything from them (run it with `python3 -I`).  It needs
fontTools; 4.46.0 wrote `tools/google-sans/SHA256SUMS` and `tools/noto/SHA256SUMS`
(another version may write other bytes).  Its checks: every character of its list
`MUST` in every face, every glyph added in the cmap, fewer than 65535 glyphs,
the names (and the version string that records the modification), monospace
advances for the code fonts, and no added glyph beyond the extent of the font.

## In the image

- `FontsEmbeddedFace` (`FontsST-Core`): a subclass of
  `EmbeddedFreeTypeFontDescription` per font file, as Pharo embeds Source
  Sans Pro.  Pharo puts the embedded fonts into the FreeType font provider at
  every startup, so the faces survive a save and a restart with no file
  outside the image, on the web VMs too.  A face keeps its bytes once
  decompressed, and the provider keeps those bytes rather than a copy
  (`shareContents`): a startup does not decompress them again, and the
  image holds each file once.  Loading the default group adds about 7 MB to
  a Pharo 15 image (the files, 3.2 MB, and their Base64 in the methods,
  2.3 MB), and 2.3 MB to its `.changes`.
- `FontsFamilySet` (`FontsST-Core`): `install`, `isInstalled`,
  `useAsDefault` (every standard font at the point size of the stock images:
  10, the window titles 11, the balloons and halos 9), `isDefault`,
  `font:`, `boldFont:`, `italicFont:`, `boldItalicFont:`, `codeFont:`,
  `font:weight:slant:`, `FontsFamilySet inUse`,
  `FontsFamilySet restorePharoDefaults`, `FontsFamilySet allSets`,
  `FontsFamilySet named: 'Google Sans Flex'`.  All of it
  needs FreeType: without it (a VM without FreeType, or bitmap fonts),
  `useAsDefault` signals an error.
- `GoogleSansFontsTest` (`FontsST-Tests`, 15 tests): the files are intact, all three
  families (Google Sans Flex, Google Sans Code and Google Sans) are there with their
  four faces (none simulated), the provider shares their bytes, the standard fonts
  and direct font accessors work, the code font is monospaced, and the native and
  merged glyphs draw cleanly.
- `NotoFontsTest` (`FontsST-Noto-Tests`, 11 tests): all 18 embedded files are intact,
  all five families have their non-simulated styles, the direct font accessors
  and standard font setters work, Noto Sans Mono is monospaced across all four
  styles, and native sample glyphs render cleanly.
- `CantarellFontsTest` (`FontsST-Cantarell-Tests`, 10 tests): all 4 embedded
  files are intact, Cantarell has its four non-simulated styles, the provider
  shares their bytes, the direct font accessors and standard/UI/window-title
  font setters work, and native Latin, accented Latin and punctuation/currency
  glyphs render cleanly.
- `LuxiFontsTest` (`FontsST-Luxi-Tests`, 11 tests): all 12 unmodified embedded
  files match their upstream filenames, sizes and SHA256 digests, all three Luxi
  families have their four non-simulated styles (`Regular`, `Bold`, `Oblique`,
  `Bold Oblique`), Luxi Mono is monospaced across all four styles, and native
  Latin, accented Latin and punctuation/currency glyphs render cleanly.
- `RedHatFontsTest` (`FontsST-RedHat-Tests`, 11 tests): all 12 embedded files
  are intact, all three Red Hat families have their four non-simulated styles,
  Red Hat Mono is monospaced across all four styles, and native sample glyphs
  render cleanly.
- `CroscoreFontsTest` (`FontsST-Croscore-Tests`, 11 tests): all 12 embedded
  files are intact, Arimo, Tinos and Cousine have their four non-simulated
  styles, Cousine is monospaced across all four styles, and native pan-script
  sample glyphs render cleanly.

## Adding a family

1. A directory `tools/<family>/` with what builds the font files from pinned
   sources (URL and SHA256 of each), and the SHA256 of the files built.
2. A package `src/FontsST-<Family>` (and its `package.st`), with the classes of
   the faces written by `tools/embed.py` (`--package`, optional `--tag`, `--family`,
   `--generator`, `CLASS=FILE`...), and a subclass of `FontsFamilySet` that
   answers `uiFamilyName`, `codeFamilyName` and `faces`.
3. In `BaselineOfFontsST`: the package (requiring `FontsST-Core`, with a
   per-package post-load calling `installPackageFacade:`), a group of its own, and its tests.
4. Its licence and copyright notices in this README and next to OFL.txt.

## Licences

The Smalltalk code and the tools: MIT ([LICENSE](LICENSE)).  The Google Sans,
Noto, Cantarell, Red Hat and Croscore fonts, the classes that embed them
included: SIL Open Font License 1.1 ([OFL.txt](OFL.txt)), with the copyright
notices of Google Sans Flex, Google Sans Code, Google Sans, the Noto fonts
(including Noto Sans Display), Cantarell, Red Hat Text / Display / Mono, and
Arimo / Tinos / Cousine.  “Google”, “Google Sans”, “Google Sans Code”, “Noto”,
“Arimo”, “Tinos” and “Cousine” are trademarks of Google LLC (the trademark
notices of the fonts, nameID 7, are kept); the Google Sans, Noto, Red Hat and
Arimo faces here are modified by fonts.st, not by Google or Red Hat, and their
name tables say so.  The Cantarell, Tinos and Cousine faces are unmodified
upstream OFL 1.1 static files.  The Luxi Sans, Luxi Serif and Luxi Mono faces
(`FontsST-Luxi`) are unmodified upstream static TTFs distributed under the
Bigelow & Holmes Inc. and URW++ GmbH license ([COPYRIGHT-Luxi.txt](COPYRIGHT-Luxi.txt)),
which forbids modification of the font files; “Luxi” is a registered trademark
of Bigelow & Holmes Inc.
