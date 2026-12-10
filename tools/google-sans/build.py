#!/usr/bin/env python3
"""build.py - build 12 static faces of Google Sans Flex, Google Sans Code and Google Sans

Google Sans Flex and Google Sans Code, each with the glyphs that it lacks
(Greek, Cyrillic, arrows, mathematical operators, technical and geometric
symbols...) taken from Noto fonts, plus Google Sans (pure static instances at
opsz 18, GRAD 0, wght 400 and 700, keeping its full native glyph coverage).
All the sources are fonts of the SIL Open Font License 1.1, from the repository
google/fonts at a fixed commit (SOURCES below, each with its SHA256), and so
are the faces built: a Modified Version under the OFL.  None of the Google
fonts declares a Reserved Font Name, so the faces keep their family names
(Google Sans Flex, Google Sans Code and Google Sans), which identify them; the
modification is recorded in the name table instead: the version string
(nameID 5), the description (nameID 10), the unique identifier (nameID 3) and
the copyright notices of every source used (nameID 0), next to the OFL fields
(nameID 13, 14).

    python3 -I tools/google-sans/build.py --downloads DIR --out DIR [--check | --write-sums]

--downloads  where the sources go, each into a directory of its own (DIR/<key>),
             downloaded when missing, always checked against its SHA256 before
             it is read; nothing of them is ever run
--out        where the 12 TTF files go (GoogleSansFlex-Regular.ttf ...)
--check      exit 1 unless the files built are those of tools/google-sans/SHA256SUMS
--write-sums write tools/google-sans/SHA256SUMS from the files built

The faces:

    Google Sans Flex Regular, Bold, Italic, Bold Italic: Google Sans Flex at
                     opsz 12 (its optical size for text of 10 to 12 points,
                     those of Pharo's UI; the font's default is 18), wdth 100,
                     ROND 0, wght 400 or 700, slnt 0 or -10 (its italic named
                     instances are slnt -10: an oblique), with Noto glyphs added
    Google Sans Code Regular, Bold from GoogleSansCode[wght].ttf, Italic, Bold
                     Italic from GoogleSansCode-Italic[wght].ttf, wght 400 or 700,
                     with Noto glyphs added
    Google Sans      Regular, Bold from GoogleSans[GRAD,opsz,wght].ttf, Italic,
                     Bold Italic from GoogleSans-Italic[GRAD,opsz,wght].ttf, at
                     opsz 18, GRAD 0, wght 400 or 700, keeping full native glyphs

The glyphs added: every code point of TARGETS that the Google font lacks, from
the first source of its list that has it (Google Sans Flex: Noto Sans, Noto
Sans Symbols, Noto Sans Math, Noto Sans Symbols 2; Google Sans Code: Noto Sans
Mono first).  Each source is scaled so that its capital H is as tall as the Google
font's, and the variable ones (Noto Sans, Noto Sans Mono, Noto Sans Symbols)
are instantiated at the weight whose stem of H, scaled, is the Google font's;
Noto Sans Math and Noto Sans Symbols 2 have one weight (400), also in the bold
faces.  The glyphs are drawn decomposed and without hinting.  In the code font
every glyph added is one cell wide (1200 units): a glyph of Noto Sans Mono of
one cell keeps its side bearings, any other is centred in the cell, made
smaller when it is wider than 90% of the cell (about its vertical centre).
The italic faces take the upright glyphs of Noto, slanted by the Google font's
italic angle (10 degrees) about half the x-height, as the oblique Google Sans
Flex is (Noto Sans Mono has no italic).  A glyph taller than the ascender or
deeper than the descender is made smaller to fit.

fontTools only (4.46.0 built the SHA256SUMS: another version may write other
bytes for the same fonts).  Run it with python3 -I, from any directory.
"""

import argparse
import hashlib
import io
import math
import os
import sys
import unicodedata
import urllib.request

from fontTools import version as fonttools_version
from fontTools.misc.fixedTools import otRound
from fontTools.pens.recordingPen import DecomposingRecordingPen
from fontTools.pens.basePen import BasePen
from fontTools.pens.boundsPen import BoundsPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

HERE = os.path.dirname(os.path.abspath(__file__))
SUMS = os.path.join(HERE, 'SHA256SUMS')

COMMIT = 'a3ce071dcb9e6fee84b92523b8064a9eee8742ad'  # google/fonts, 2026-12-03
BASE_URL = 'https://raw.githubusercontent.com/google/fonts/' + COMMIT + '/'

# key: (path in google/fonts, SHA256, size)
SOURCES = {
    'flex': ('ofl/googlesansflex/GoogleSansFlex[ROND,opsz,slnt,wdth,wght].ttf',
             'a9ac770798857d5e8ac593ced42b22e40a7c08cec98319f92b0eccc2783a77ba', 3910784),
    'code': ('ofl/googlesanscode/GoogleSansCode[wght].ttf',
             'c9649573afcd966f61096b1e9c3c3115e7b54315ca2adf9839c6f8b17d5f8e1f', 126224),
    'code-italic': ('ofl/googlesanscode/GoogleSansCode-Italic[wght].ttf',
                    'bdf116292f27aca16e2aefb5534042a25f244d3a9187a521ce97fc2117a4a844', 132968),
    'sans': ('ofl/googlesans/GoogleSans[GRAD,opsz,wght].ttf',
             'd0a87d835a944b8b40d0e82a5651bb59ab97b936a2aeed5946eb57e7b2a3a90a', 4974940),
    'sans-italic': ('ofl/googlesans/GoogleSans-Italic[GRAD,opsz,wght].ttf',
                    'b6662abd2131cad1b248750149a7f2b644f871ebcc9af7fe4cd1135cd290b6d1', 5079424),
    'noto-sans': ('ofl/notosans/NotoSans[wdth,wght].ttf',
                  'bfb7bb691513f12e734dc346c03a03f784912432d7e3fa8e56efcf906fe86b3d', 2049096),
    'noto-mono': ('ofl/notosansmono/NotoSansMono[wdth,wght].ttf',
                  '2cb2adb378a8f574213e23df697050b83c54c27df465a2015552740b2769a081', 1708408),
    'noto-math': ('ofl/notosansmath/NotoSansMath-Regular.ttf',
                  '3f495fe933c06786e4d5f6d86b8ee70b6753a68ee3b9d87528726de0f6e2c47d', 1015396),
    'noto-symbols': ('ofl/notosanssymbols/NotoSansSymbols[wght].ttf',
                     'f7e7e04b4a24b6c78893d50cbfd2b2f6cae49617ab047bfef668d252adb128f7', 372684),
    'noto-symbols2': ('ofl/notosanssymbols2/NotoSansSymbols2-Regular.ttf',
                      '7d5fb73b7ca67a6798101741f5d280a3d016a56a197afcd4199dbb57b4b82a21', 1233128),
}

# The copyright lines of the OFL.txt of each source (google/fonts at COMMIT)
COPYRIGHT = {
    'flex': 'Copyright 2015 The Google Sans Flex Authors (https://github.com/googlefonts/googlesans-flex)',
    'code': 'Copyright 2025 The Google Sans Code Project Authors (github.com/googlefonts/googlesans-code)',
    'sans': 'Copyright 2025 The Google Sans Project Authors (https://github.com/googlefonts/googlesans)',
    'noto-sans': 'Copyright 2022 The Noto Project Authors (https://github.com/notofonts/latin-greek-cyrillic)',
    'noto-mono': 'Copyright 2022 The Noto Project Authors (https://github.com/notofonts/latin-greek-cyrillic)',
    'noto-math': 'Copyright 2022 The Noto Project Authors (https://github.com/notofonts/math)',
    'noto-symbols': 'Copyright 2022 The Noto Project Authors (https://github.com/notofonts/symbols)',
    'noto-symbols2': 'Copyright 2022 The Noto Project Authors (https://github.com/notofonts/symbols)',
}
SOURCE_NAMES = {
    'noto-sans': 'Noto Sans', 'noto-mono': 'Noto Sans Mono', 'noto-math': 'Noto Sans Math',
    'noto-symbols': 'Noto Sans Symbols', 'noto-symbols2': 'Noto Sans Symbols 2',
}

OPSZ = 12

# (family, style, base key, axes of the base, bold, italic)
FACES = [
    ('Google Sans Flex', 'Regular', 'flex', {'opsz': OPSZ, 'wdth': 100, 'ROND': 0, 'wght': 400, 'slnt': 0}, False, False),
    ('Google Sans Flex', 'Bold', 'flex', {'opsz': OPSZ, 'wdth': 100, 'ROND': 0, 'wght': 700, 'slnt': 0}, True, False),
    ('Google Sans Flex', 'Italic', 'flex', {'opsz': OPSZ, 'wdth': 100, 'ROND': 0, 'wght': 400, 'slnt': -10}, False, True),
    ('Google Sans Flex', 'Bold Italic', 'flex', {'opsz': OPSZ, 'wdth': 100, 'ROND': 0, 'wght': 700, 'slnt': -10}, True, True),
    ('Google Sans Code', 'Regular', 'code', {'wght': 400}, False, False),
    ('Google Sans Code', 'Bold', 'code', {'wght': 700}, True, False),
    ('Google Sans Code', 'Italic', 'code-italic', {'wght': 400}, False, True),
    ('Google Sans Code', 'Bold Italic', 'code-italic', {'wght': 700}, True, True),
    ('Google Sans', 'Regular', 'sans', {'opsz': 18, 'GRAD': 0, 'wght': 400}, False, False),
    ('Google Sans', 'Bold', 'sans', {'opsz': 18, 'GRAD': 0, 'wght': 700}, True, False),
    ('Google Sans', 'Italic', 'sans-italic', {'opsz': 18, 'GRAD': 0, 'wght': 400}, False, True),
    ('Google Sans', 'Bold Italic', 'sans-italic', {'opsz': 18, 'GRAD': 0, 'wght': 700}, True, True),
]

MUST_SANS = 'AaBbHhMmZz019λ→←↑↓≤≥≠≈∞∑∏√∫±×÷·•…–—‘’“”«»αβγΩΑΒΓЖжЯя✓■□€£¥©®™'

UI_SOURCES = ['noto-sans', 'noto-symbols', 'noto-math', 'noto-symbols2']
CODE_SOURCES = ['noto-mono', 'noto-symbols', 'noto-math', 'noto-symbols2']
CELL = 1200  # the advance of every glyph of Google Sans Code

# The code points to add when the Google font lacks them, and a source has them
TARGET_RANGES = [
    (0x00A0, 0x00FF),  # Latin-1 Supplement
    (0x0100, 0x017F),  # Latin Extended-A
    (0x0180, 0x024F),  # Latin Extended-B
    (0x02B0, 0x02FF),  # Spacing Modifier Letters
    (0x0370, 0x03FF),  # Greek and Coptic
    (0x0400, 0x04FF),  # Cyrillic
    (0x0500, 0x052F),  # Cyrillic Supplement
    (0x1E00, 0x1EFF),  # Latin Extended Additional
    (0x2000, 0x206F),  # General Punctuation (not its format characters, below)
    (0x2070, 0x209F),  # Superscripts and Subscripts
    (0x20A0, 0x20C0),  # Currency Symbols
    (0x2100, 0x214F),  # Letterlike Symbols
    (0x2150, 0x218F),  # Number Forms
    (0x2190, 0x21FF),  # Arrows
    (0x2200, 0x22FF),  # Mathematical Operators
    (0x2300, 0x23FF),  # Miscellaneous Technical (⌘ ⌥ ⌃ ⎋ ⌫ ⏎ ...)
    (0x2500, 0x257F),  # Box Drawing
    (0x2580, 0x259F),  # Block Elements
    (0x25A0, 0x25FF),  # Geometric Shapes
    (0x2600, 0x266F),  # Miscellaneous Symbols: weather, stars, ballot boxes, hands, chess, cards, music
    (0x26A0, 0x26A1),  #   ⚠ ⚡
    (0x2700, 0x27BF),  # Dingbats (✓ ✗ ...)
    (0x27C0, 0x27EF),  # Miscellaneous Mathematical Symbols-A (⟨ ⟩ ...)
    (0x27F0, 0x27FF),  # Supplemental Arrows-A (⟶ ⟹ ...)
    (0xFFFD, 0xFFFD),  # the replacement character
]
FORMAT_CHARACTERS = set(range(0x200B, 0x2010)) | set(range(0x2028, 0x202F)) | set(range(0x2060, 0x2070))

# Each face must have these, glyphs that Pharo's tools, its documentation and
# its users' code show
MUST = ('λ→←↑↓↔↕⇒⇐⇔⇑⇓↦↩↪⟶⟹∀∃∄∈∉∋⊂⊃⊆⊇∪∩∅∧∨¬⊕⊗≤≥≠≈≡≢∞∑∏√∫∂∇±×÷·•…–—‘’“”«»‹›'
        '°′″αβγδεζηθικμνξπρστφχψωΑΒΓΔΘΛΞΠΣΦΨΩЖжЯяЁёЩщЫыЭэЮю'
        '✓✗✔✘★☆■□▪▫▲△▶▷▼▽◀◁◆◇○●◦⌘⌥⌃⇧⇥⇤⏎⌫⌦⎋⌂⏏⌚⌛€£¥₿№™©®ℕℤℚℝℂ∘⊤⊥⊢⊨')


def targets():
    cps = set()
    for lo, hi in TARGET_RANGES:
        cps.update(range(lo, hi + 1))
    cps -= FORMAT_CHARACTERS
    cps |= {ord(c) for c in MUST}
    # (marks: a glyph of no width that Pharo, which positions no mark, draws over the character before)
    return sorted(cp for cp in cps if unicodedata.category(chr(cp)) not in ('Mn', 'Me', 'Cc', 'Cf', 'Cn', 'Co', 'Cs'))


def fail(message):
    print('build.py: ' + message, file=sys.stderr)
    sys.exit(1)


def sha256(path):
    h = hashlib.sha256()
    with open(path, 'rb') as f:
        for chunk in iter(lambda: f.read(1 << 20), b''):
            h.update(chunk)
    return h.hexdigest()


def fetch(downloads):
    """The path of each source, downloaded into DOWNLOADS/<key>/ when missing, and checked"""
    paths = {}
    for key, (path, digest, size) in SOURCES.items():
        directory = os.path.join(downloads, key)
        target = os.path.join(directory, os.path.basename(path))
        if not os.path.exists(target):
            os.makedirs(directory, exist_ok=True)
            if os.listdir(directory):
                fail(directory + ' is not empty, and has no ' + os.path.basename(path))
            url = BASE_URL + path.replace('[', '%5B').replace(']', '%5D')
            print('build.py: downloading ' + url)
            request = urllib.request.Request(url, headers={'User-Agent': 'font-build'})
            with urllib.request.urlopen(request, timeout=120) as response:
                data = response.read()
            with open(target + '.part', 'wb') as f:
                f.write(data)
            os.replace(target + '.part', target)
        if os.path.getsize(target) != size or sha256(target) != digest:
            fail(target + ' is not the file of SOURCES (size or SHA256): remove it to download it again')
        paths[key] = target
    return paths


class CrossingsPen(BasePen):
    """The x of the crossings of the outline with the horizontal line y (curves flattened)"""

    def __init__(self, y):
        super().__init__(None)
        self.y = y
        self.xs = []
        self.current = None
        self.start = None

    def _moveTo(self, p):
        self.current = self.start = p

    def _line(self, p0, p1):
        (x0, y0), (x1, y1) = p0, p1
        if (y0 <= self.y < y1) or (y1 <= self.y < y0):
            self.xs.append(x0 + (self.y - y0) * (x1 - x0) / (y1 - y0))

    def _lineTo(self, p):
        self._line(self.current, p)
        self.current = p

    def _curveToOne(self, p1, p2, p3):
        p0 = self.current
        last = p0
        for i in range(1, 17):
            t = i / 16
            u = 1 - t
            q = (u ** 3 * p0[0] + 3 * u * u * t * p1[0] + 3 * u * t * t * p2[0] + t ** 3 * p3[0],
                 u ** 3 * p0[1] + 3 * u * u * t * p1[1] + 3 * u * t * t * p2[1] + t ** 3 * p3[1])
            self._line(last, q)
            last = q
        self.current = p3

    def _qCurveToOne(self, p1, p2):
        p0 = self.current
        last = p0
        for i in range(1, 17):
            t = i / 16
            u = 1 - t
            q = (u * u * p0[0] + 2 * u * t * p1[0] + t * t * p2[0], u * u * p0[1] + 2 * u * t * p1[1] + t * t * p2[1])
            self._line(last, q)
            last = q
        self.current = p2

    def _closePath(self):
        if self.current != self.start:
            self._line(self.current, self.start)
        self.current = self.start


def bounds(glyph_set, name):
    pen = BoundsPen(glyph_set)
    glyph_set[name].draw(pen)
    return pen.bounds


def h_metrics(font, location=None):
    """(cap height, stem) of the capital H: its top, and the width of its left stem at a quarter of its height"""
    glyph_set = font.getGlyphSet(location=location) if location else font.getGlyphSet()
    name = font.getBestCmap()[ord('H')]
    top = bounds(glyph_set, name)[3]
    pen = CrossingsPen(top / 4)
    glyph_set[name].draw(pen)
    xs = sorted(pen.xs)
    return top, xs[1] - xs[0]


def matching_weight(font, stem, scale, axes):
    """The wght of the variable FONT whose stem of H, times SCALE, is STEM (bisection)"""
    axis = next(a for a in font['fvar'].axes if a.axisTag == 'wght')
    lo, hi = axis.minValue, axis.maxValue
    for _ in range(20):
        mid = (lo + hi) / 2
        _, s = h_metrics(font, dict(axes, wght=mid))
        if s * scale < stem:
            lo = mid
        else:
            hi = mid
    return round((lo + hi) / 2)


def instance(path, axes):
    font = TTFont(path)
    if 'fvar' not in font:
        return font
    present = {a.axisTag for a in font['fvar'].axes}
    location = {tag: value for tag, value in axes.items() if tag in present}
    for a in font['fvar'].axes:
        location.setdefault(a.axisTag, a.defaultValue)
    return instancer.instantiateVariableFont(font, location, updateFontNames=False)


def glyph_name(font, cp, taken):
    name = ('uni%04X' % cp) if cp <= 0xFFFF else ('u%05X' % cp)
    n, i = name, 1
    while n in taken:
        n = '%s.%d' % (name, i)
        i += 1
    return n


def transformed(glyph_set, name, matrix):
    """The glyph NAME of GLYPH_SET, decomposed, transformed by MATRIX: (TrueType glyph, bounds or None)"""
    recording = DecomposingRecordingPen(glyph_set)
    glyph_set[name].draw(recording)
    pen = TTGlyphPen(None)
    recording.replay(TransformPen(pen, matrix))
    glyph = pen.glyph()
    box = BoundsPen(None)
    recording.replay(TransformPen(box, matrix))
    return glyph, box.bounds


def build_face(paths, family, style, base_key, axes, bold, italic, log):
    base = instance(paths[base_key], axes)
    # (the dates of the source: the same bytes at every build)
    base.recalcTimestamp = False
    if family == 'Google Sans':
        for tag in ('hdmx', 'LTSH', 'VDMX', 'DSIG', 'STAT', 'fvar', 'gvar', 'avar', 'HVAR', 'MVAR', 'cvar'):
            if tag in base:
                del base[tag]
        set_static_names(base, family, style, axes, bold, italic)
        log.append('%s %s: static instance %s %s' % (family, style, base_key, axes))
        return base, {}
    code = family == 'Google Sans Code'
    cap, stem = h_metrics(base)
    # (the extent of the glyphs of the font, its accented capitals say: OS/2's usWin*, which clip on Windows)
    top, bottom = base['OS/2'].usWinAscent, -base['OS/2'].usWinDescent
    x_height = base['OS/2'].sxHeight
    angle = 10.0 if italic else 0.0
    slant = math.tan(math.radians(angle))
    upright = dict(axes, slnt=0) if 'slnt' in axes else axes

    # the sources, scaled to the cap height, at the weight of the stems
    sources = []
    for key in (CODE_SOURCES if code else UI_SOURCES):
        font = TTFont(paths[key])
        source_cap = 714.0  # Noto's cap height (the H of Noto Sans Symbols 2 and Math: OS/2 sCapHeight 714 or 945)
        wght = 400
        if 'fvar' in font:
            reference = font if key in ('noto-sans', 'noto-mono') else TTFont(paths['noto-mono' if code else 'noto-sans'])
            ref_axes = {'wdth': 100}
            source_cap, _ = h_metrics(reference, dict(ref_axes, wght=400))
            scale = cap / source_cap
            wght = matching_weight(reference, stem, scale, ref_axes)
            font = instance(paths[key], {'wdth': 100, 'wght': wght})
        scale = cap / source_cap
        sources.append((key, font, font.getBestCmap(), font.getGlyphSet(), scale, wght))
    log.append('%s %s: base %s %s, H %d high, stem %d; sources %s' % (
        family, style, base_key, axes, cap, stem,
        ', '.join('%s wght %d scale %.4f' % (k, w, s) for k, _, _, _, s, w in sources)))

    cmap = base.getBestCmap()
    order = list(base.getGlyphOrder())
    taken = set(order)
    glyf = base['glyf']
    hmtx = base['hmtx']
    added = {}
    used = set()
    for cp in targets():
        if cp in cmap:
            continue
        for key, font, source_cmap, glyph_set, scale, wght in sources:
            if cp not in source_cmap:
                continue
            source_name = source_cmap[cp]
            advance = font['hmtx'][source_name][0]
            matrix = (scale, 0, 0, scale, 0, 0)
            glyph, box = transformed(glyph_set, source_name, matrix)
            if box is None:
                if source_name != '.notdef' and advance > 0:
                    # a space
                    new_advance = CELL if code else otRound(advance * scale)
                    break
                continue
            x0, y0, x1, y1 = box
            k = 1.0
            if code and not (key == 'noto-mono' and advance == 600):
                k = min(1.0, CELL * 0.9 / (x1 - x0)) if x1 > x0 else 1.0
            # (smaller about its vertical centre), within the extent of the font's own glyphs
            yc = (y0 + y1) / 2
            if y1 - y0 > top - bottom:
                k = min(k, (top - bottom) / (y1 - y0))
            dy = yc * (1 - k)
            if k * y1 + dy > top:
                dy = top - k * y1
            if k * y0 + dy < bottom:
                dy = bottom - k * y0
            if code:
                if key == 'noto-mono' and advance == 600 and k == 1.0:
                    dx = (CELL - advance * scale) / 2
                else:
                    dx = (CELL - k * (x1 - x0)) / 2 - k * x0
                new_advance = CELL
            else:
                dx = 0
                new_advance = otRound(advance * scale * k)
            # the slant of the italic faces, about half the x-height
            # (x' = x + (y - h/2) tan: the y of the glyph placed is s k y + dy)
            matrix = (scale * k, 0, scale * k * slant, scale * k, dx + slant * (dy - x_height / 2), dy)
            glyph, box = transformed(glyph_set, source_name, matrix)
            break
        else:
            continue
        name = glyph_name(base, cp, taken)
        taken.add(name)
        order.append(name)
        glyf.glyphs[name] = glyph
        if glyph.numberOfContours:
            glyph.recalcBounds(glyf)
            lsb = glyph.xMin
        else:
            lsb = 0
        hmtx.metrics[name] = (new_advance, lsb)
        added[cp] = (name, key)
        used.add(key)

    base.setGlyphOrder(order)
    glyf.glyphOrder = order
    for table in base['cmap'].tables:
        if table.isUnicode():
            for cp, (name, _) in added.items():
                if table.format in (4, 6) and cp > 0xFFFF:
                    continue
                table.cmap[cp] = name
    for tag in ('hdmx', 'LTSH', 'VDMX', 'DSIG', 'STAT', 'fvar', 'gvar', 'avar', 'HVAR', 'MVAR', 'cvar'):
        if tag in base:
            del base[tag]
    set_names(base, family, style, base_key, axes, bold, italic, [k for k in SOURCE_NAMES if k in used])
    return base, added


def set_static_names(font, family, style, axes, bold, italic):
    original = font['name']
    def old(name_id):
        return original.getDebugName(name_id) or ''
    version = old(5).split(';')[0].replace('Version ', '').strip()
    ps_family = family.replace(' ', '')
    ps_style = style.replace(' ', '')
    full = family + ('' if style == 'Regular' else ' ' + style)
    axes_text = ', '.join('%s %s' % (k, v) for k, v in axes.items())
    copyright_lines = [old(0), COPYRIGHT['sans']]
    names = {
        0: ' '.join(dict.fromkeys(line for line in copyright_lines if line)),
        1: family,
        2: style,
        3: '%s;fonts.st;%s-%s' % (version, ps_family, ps_style),
        4: full,
        5: 'Version %s; static instance (fonts.st)' % version,
        6: '%s-%s' % (ps_family, ps_style),
        7: old(7),
        9: old(9),
        10: ('Modified Version of %s %s (static instance at %s) '
             'by fonts.st for Pharo (tools/google-sans/build.py), under the SIL Open Font License 1.1. '
             '%s declares no Reserved Font Name.') % (family, version, axes_text, family),
        13: 'This Font Software is licensed under the SIL Open Font License, Version 1.1. '
            'This license is available with a FAQ at: https://openfontlicense.org',
        14: 'https://openfontlicense.org',
    }
    original.names = []
    for name_id, text in sorted(names.items()):
        if text:
            original.setName(text, name_id, 3, 1, 0x409)
    os2 = font['OS/2']
    os2.usWeightClass = 700 if bold else 400
    selection = os2.fsSelection & ~(0x01 | 0x20 | 0x40 | 0x200)
    selection |= (0x01 if italic else 0) | (0x20 if bold else 0)
    if not bold and not italic:
        selection |= 0x40
    os2.fsSelection = selection
    font['head'].macStyle = (1 if bold else 0) | (2 if italic else 0)
    if not italic:
        font['post'].italicAngle = 0.0
        font['hhea'].caretSlopeRise, font['hhea'].caretSlopeRun = 1, 0
    font['post'].isFixedPitch = 0
    os2.recalcAvgCharWidth(font)
    os2.recalcUnicodeRanges(font)
    if hasattr(os2, 'recalcCodePageRanges'):
        os2.recalcCodePageRanges(font)


def set_names(font, family, style, base_key, axes, bold, italic, used):
    original = font['name']
    def old(name_id):
        return original.getDebugName(name_id) or ''
    version = old(5).split(';')[0].replace('Version ', '').strip()
    ps_family = family.replace(' ', '')
    ps_style = style.replace(' ', '')
    full = family + ('' if style == 'Regular' else ' ' + style)
    axes_text = ', '.join('%s %s' % (k, v) for k, v in axes.items())
    copyright_lines = [old(0), COPYRIGHT['code' if base_key.startswith('code') else 'flex']] + \
        sorted({COPYRIGHT[k] for k in used})
    names = {
        0: ' '.join(dict.fromkeys(copyright_lines)),
        1: family,
        2: style,
        3: '%s;fonts.st;%s-%s' % (version, ps_family, ps_style),
        4: family + ' ' + style,
        5: 'Version %s; with Noto glyphs added (fonts.st)' % version,
        6: '%s-%s' % (ps_family, ps_style),
        7: old(7),
        9: 'Google Sans Authors; Noto Project Authors',
        10: ('Modified Version of %s %s (static instance at %s) with the glyphs of %s added for the '
             'characters that it lacks (Greek, Cyrillic, arrows, mathematical and technical symbols...), '
             'by fonts.st for Pharo (tools/google-sans/build.py), under the SIL Open Font License 1.1. '
             '%s declares no Reserved Font Name.') % (family, version, axes_text, ', '.join(SOURCE_NAMES[k] for k in used), family),
        13: 'This Font Software is licensed under the SIL Open Font License, Version 1.1. '
            'This license is available with a FAQ at: https://openfontlicense.org',
        14: 'https://openfontlicense.org',
    }
    names[4] = full
    original.names = []
    for name_id, text in sorted(names.items()):
        if text:
            original.setName(text, name_id, 3, 1, 0x409)
    os2 = font['OS/2']
    os2.usWeightClass = 700 if bold else 400
    selection = os2.fsSelection & ~(0x01 | 0x20 | 0x40 | 0x200)
    selection |= (0x01 if italic else 0) | (0x20 if bold else 0)
    if not bold and not italic:
        selection |= 0x40
    os2.fsSelection = selection
    font['head'].macStyle = (1 if bold else 0) | (2 if italic else 0)
    font['post'].italicAngle = -10.0 if italic else 0.0
    if italic:
        font['hhea'].caretSlopeRise = 1000
        font['hhea'].caretSlopeRun = otRound(1000 * math.tan(math.radians(10)))
    else:
        font['hhea'].caretSlopeRise, font['hhea'].caretSlopeRun = 1, 0
    font['post'].isFixedPitch = 1 if family == 'Google Sans Code' else 0
    os2.recalcAvgCharWidth(font)
    os2.recalcUnicodeRanges(font)
    if hasattr(os2, 'recalcCodePageRanges'):
        os2.recalcCodePageRanges(font)


def file_name(family, style):
    return '%s-%s.ttf' % (family.replace(' ', ''), style.replace(' ', ''))


def check(path, family, style, added):
    """The checks of a face, on the bytes written"""
    font = TTFont(path)
    problems = []
    cmap = font.getBestCmap()
    required = MUST_SANS if family == 'Google Sans' else MUST
    for c in required:
        if ord(c) not in cmap:
            problems.append('no glyph for U+%04X %s' % (ord(c), c))
    for cp in added:
        if cp not in cmap:
            problems.append('U+%04X added but not in the cmap' % cp)
    if len(font.getGlyphOrder()) >= 65535:
        problems.append('%d glyphs' % len(font.getGlyphOrder()))
    if font['name'].getDebugName(1) != family or font['name'].getDebugName(2) != style:
        problems.append('names %r %r' % (font['name'].getDebugName(1), font['name'].getDebugName(2)))
    marker = '(fonts.st)' if family == 'Google Sans' else 'Noto glyphs added'
    if marker not in (font['name'].getDebugName(5) or ''):
        problems.append('the version string does not record the modification')
    if family == 'Google Sans Code':
        widths = {font['hmtx'][name][0] for cp, name in cmap.items()}
        if not widths <= {0, CELL}:
            problems.append('advances %r in the code font' % sorted(widths))
        for cp, name in cmap.items():
            if font['hmtx'][name][0] == 0 and unicodedata.category(chr(cp)) not in ('Mn', 'Me', 'Cf', 'Cc'):
                problems.append('U+%04X has no advance' % cp)
    glyph_set = font.getGlyphSet()
    ascent, descent = font['OS/2'].usWinAscent, -font['OS/2'].usWinDescent
    for cp in added:
        b = bounds(glyph_set, cmap[cp])
        if b and (b[3] > ascent + 1 or b[1] < descent - 1):
            problems.append('U+%04X beyond usWinAscent or usWinDescent %r' % (cp, b))
    return problems


def blocks(cps):
    names = {}
    for lo, hi in TARGET_RANGES:
        count = sum(1 for cp in cps if lo <= cp <= hi)
        if count:
            names['%04X-%04X' % (lo, hi)] = count
    return names


def main():
    parser = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    parser.add_argument('--downloads', required=True)
    parser.add_argument('--out', required=True)
    group = parser.add_mutually_exclusive_group()
    group.add_argument('--check', action='store_true')
    group.add_argument('--write-sums', action='store_true')
    options = parser.parse_args()
    if fonttools_version != '4.46.0':
        print('build.py: fontTools %s, not the 4.46.0 of SHA256SUMS' % fonttools_version, file=sys.stderr)
    paths = fetch(os.path.abspath(options.downloads))
    os.makedirs(options.out, exist_ok=True)
    log = []
    problems = []
    sums = []
    for family, style, base_key, axes, bold, italic in FACES:
        font, added = build_face(paths, family, style, base_key, axes, bold, italic, log)
        name = file_name(family, style)
        path = os.path.join(options.out, name)
        font.save(path, reorderTables=True)
        per_source = {}
        for cp, (_, key) in added.items():
            per_source[key] = per_source.get(key, 0) + 1
        log.append('  %s: %d glyphs, %d bytes, %d code points added %r by block %r' % (
            name, len(TTFont(path).getGlyphOrder()), os.path.getsize(path), len(added), per_source, blocks(added)))
        problems += ['%s: %s' % (name, p) for p in check(path, family, style, added)]
        sums.append('%s  %s' % (sha256(path), name))
    print('\n'.join(log))
    if problems:
        print('\n'.join(problems), file=sys.stderr)
        fail('%d problems' % len(problems))
    text = '\n'.join(sums) + '\n'
    if options.write_sums:
        with open(SUMS, 'w') as f:
            f.write(text)
        print('build.py: wrote ' + SUMS)
    elif options.check:
        with open(SUMS) as f:
            expected = f.read()
        if expected != text:
            print(text, file=sys.stderr)
            fail('the faces built are not those of ' + SUMS)
        print('build.py: the faces are those of ' + SUMS)
    else:
        print(text, end='')


if __name__ == '__main__':
    main()
