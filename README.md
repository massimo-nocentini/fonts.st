# fonts.st

Fonts that a Pharo image (12 to 15) embeds and draws with FreeType, family by
family, and a facade that makes them the fonts of the UI and of code.

```smalltalk
Metacello new
	baseline: 'FontsST';
	repository: 'github://massimo-nocentini/fonts.st:master/src';
	load.

GoogleSansFonts useAsDefault.         "the UI in Google Sans Flex, code in Google Sans Code"
FontsFamilySet restorePharoDefaults.  "Source Sans Pro and Source Code Pro, as in the stock images"
```

`repository: 'tonel:///path/to/fonts.st/src'` loads a local clone.  (The
baseline is `BaselineOfFontsST`, and the packages `FontsST-*`: Pharo 15 has a
`BaselineOfFonts` and packages `Fonts-*` of its own.)

## The families

| Set | Families | Faces | Made from | Licence |
|:---|:---|:---|:---|:---|
| `GoogleSansFonts` (group `GoogleSans`) | Google Sans Flex (UI), Google Sans Code (code) | Regular, Bold, Italic, Bold Italic of each | Google Sans Flex and Google Sans Code, with glyphs of Noto Sans, Noto Sans Mono, Noto Sans Symbols, Noto Sans Math and Noto Sans Symbols 2 | SIL Open Font License 1.1 ([OFL.txt](OFL.txt)) |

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

## Building the fonts again

The fonts are not in the repository as files: the classes of
`src/FontsST-GoogleSans` hold them, gzipped and in Base64, generated from the
files that `build.py` writes.

```sh
tools/google-sans/regenerate.sh /some/work/dir          # build, check SHA256SUMS, write the classes
tools/google-sans/regenerate.sh /some/work/dir --write-sums   # after a change of build.py
```

`build.py` downloads its sources from google/fonts at a fixed commit, each
into a directory of its own, checks each against its SHA256 before reading
it, and never runs anything from them (run it with `python3 -I`).  It needs
fontTools; 4.46.0 wrote `tools/google-sans/SHA256SUMS` (another version may
write other bytes).  Its checks: every character of its list `MUST` in every
face, every glyph added in the cmap, fewer than 65535 glyphs, the names (and
the version string that records the modification), one
advance for every glyph of the code font, no glyph beyond the extent of the
font.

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
  `FontsFamilySet inUse`, `FontsFamilySet restorePharoDefaults`,
  `FontsFamilySet allSets`, `FontsFamilySet named: 'Google Sans Flex'`.  All of it
  needs FreeType: without it (a VM without FreeType, or bitmap fonts),
  `useAsDefault` signals an error.
- `GoogleSansFontsTest` (`FontsST-Tests`, 11 tests): the files are intact, both families
  are there with their four faces (none simulated), the provider shares their
  bytes, the standard fonts set and
  restored, the code font monospaced, the glyphs added drawn (not as the box of
  a missing glyph) and as tall as the Latin capitals.

## Adding a family

1. A directory `tools/<family>/` with what builds the font files from pinned
   sources (URL and SHA256 of each), and the SHA256 of the files built.
2. A package `src/FontsST-<Family>` (and its `package.st`), with the classes of
   the faces written by `tools/embed.py` (`--package`, `--family`,
   `--generator`, `CLASS=FILE`...), and a subclass of `FontsFamilySet` that
   answers `uiFamilyName`, `codeFamilyName` and `faces`.
3. In `BaselineOfFontsST`: the package (requiring `FontsST-Core`, with the
   post-load `fontsPostLoad`), a group of its own, and its tests.
4. Its licence and copyright notices in this README and next to OFL.txt.

## Licences

The Smalltalk code and the tools: MIT ([LICENSE](LICENSE)).  The fonts, the
classes that embed them included: SIL Open Font License 1.1
([OFL.txt](OFL.txt)), with the copyright notices of Google Sans Flex, Google
Sans Code and the Noto fonts.  “Google”, “Google Sans” and “Google Sans
Code” are trademarks of Google LLC (the trademark notices of the fonts, nameID
7, are kept); the faces here are modified by fonts.st, not by Google, and
their name tables say so.
