#!/usr/bin/env python3
"""build.py - build 18 static faces of five Noto families from google/fonts

Static instances of five variable Noto families from google/fonts at a fixed
commit (SOURCES below, each with its SHA256), keeping their full native glyph
coverage:

    Noto Sans:          Regular, Bold, Italic, Bold Italic (wdth 100, wght 400/700)
    Noto Serif:         Regular, Bold, Italic, Bold Italic (wdth 100, wght 400/700)
    Noto Sans Mono:     Regular, Bold (wdth 100, wght 400/700), plus Italic and
                        Bold Italic slanted by 10 degrees about half the x-height
                        (Noto Sans Mono has no native italic)
    Noto Sans Display:  Regular, Bold, Italic, Bold Italic (wdth 100, wght 400/700)
    Noto Sans Symbols:  Regular, Bold (wght 400/700)

All sources are licensed under the SIL Open Font License 1.1 with no Reserved
Font Name, and so are the static faces built: a Modified Version under the OFL
that keeps the original family names and records the static instantiation (and
oblique slant for Noto Sans Mono Italic/Bold Italic) in the name table
(nameID 3, 5, 10) alongside the original copyright, trademark and OFL notices.

    python3 -I tools/noto/build.py --downloads DIR --out DIR [--check | --write-sums]

--downloads  where the sources go, each into a directory of its own (DIR/<key>),
             downloaded when missing, always checked against its SHA256 before
             it is read; nothing of them is ever run
--out        where the 18 TTF files go (NotoSans-Regular.ttf ...)
--check      exit 1 unless the files built are those of tools/noto/SHA256SUMS
--write-sums write tools/noto/SHA256SUMS from the files built

fontTools only (4.46.0 built the SHA256SUMS: another version may write other
bytes for the same fonts).  Run it with python3 -I, from any directory.
"""

import argparse
import hashlib
import math
import os
import sys
import urllib.request

from fontTools import version as fonttools_version
from fontTools.misc.fixedTools import otRound
from fontTools.pens.recordingPen import DecomposingRecordingPen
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
    'noto-sans': ('ofl/notosans/NotoSans[wdth,wght].ttf',
                  'bfb7bb691513f12e734dc346c03a03f784912432d7e3fa8e56efcf906fe86b3d', 2049096),
    'noto-sans-italic': ('ofl/notosans/NotoSans-Italic[wdth,wght].ttf',
                         '58e6e0ebd1931b29a365aa2d3e2ee9a9e831a3af7cf3ad1462d4e72154f0b291', 2322640),
    'noto-serif': ('ofl/notoserif/NotoSerif[wdth,wght].ttf',
                   '4d8e6761424656867019081a1a01336f3cb086982682698714054fc33f782713', 1887192),
    'noto-serif-italic': ('ofl/notoserif/NotoSerif-Italic[wdth,wght].ttf',
                          'e87acbc6c0efd0d9a20d6a8cbbda2b266c14be3a3a6f5af8ec9d7b2460570ad1', 2448496),
    'noto-mono': ('ofl/notosansmono/NotoSansMono[wdth,wght].ttf',
                  '2cb2adb378a8f574213e23df697050b83c54c27df465a2015552740b2769a081', 1708408),
    'noto-display': ('ofl/notosansdisplay/NotoSansDisplay[wdth,wght].ttf',
                     'deaa68141fa5ad21bd17d7c11fa79183ceda19b32e40ff5c33874d42f3636dde', 1544512),
    'noto-display-italic': ('ofl/notosansdisplay/NotoSansDisplay-Italic[wdth,wght].ttf',
                            '81374b375e9476e2fa5b31a9ee4bcab524a307270dd5bf033346c7ba932f226b', 1699368),
    'noto-symbols': ('ofl/notosanssymbols/NotoSansSymbols[wght].ttf',
                     'f7e7e04b4a24b6c78893d50cbfd2b2f6cae49617ab047bfef668d252adb128f7', 372684),
}

# The copyright lines of the OFL.txt of each source (google/fonts at COMMIT)
COPYRIGHT = {
    'noto-sans': 'Copyright 2022 The Noto Project Authors (https://github.com/notofonts/latin-greek-cyrillic)',
    'noto-sans-italic': 'Copyright 2022 The Noto Project Authors (https://github.com/notofonts/latin-greek-cyrillic)',
    'noto-serif': 'Copyright 2022 The Noto Project Authors (https://github.com/notofonts/latin-greek-cyrillic)',
    'noto-serif-italic': 'Copyright 2022 The Noto Project Authors (https://github.com/notofonts/latin-greek-cyrillic)',
    'noto-mono': 'Copyright 2022 The Noto Project Authors (https://github.com/notofonts/latin-greek-cyrillic)',
    'noto-display': 'Copyright 2012 Google Inc. All Rights Reserved.',
    'noto-display-italic': 'Copyright 2012 Google Inc. All Rights Reserved.',
    'noto-symbols': 'Copyright 2022 The Noto Project Authors (https://github.com/notofonts/symbols)',
}

# (family, style, base key, axes, bold, italic, slant_angle)
FACES = [
    ('Noto Sans', 'Regular', 'noto-sans', {'wdth': 100, 'wght': 400}, False, False, 0.0),
    ('Noto Sans', 'Bold', 'noto-sans', {'wdth': 100, 'wght': 700}, True, False, 0.0),
    ('Noto Sans', 'Italic', 'noto-sans-italic', {'wdth': 100, 'wght': 400}, False, True, 0.0),
    ('Noto Sans', 'Bold Italic', 'noto-sans-italic', {'wdth': 100, 'wght': 700}, True, True, 0.0),
    ('Noto Serif', 'Regular', 'noto-serif', {'wdth': 100, 'wght': 400}, False, False, 0.0),
    ('Noto Serif', 'Bold', 'noto-serif', {'wdth': 100, 'wght': 700}, True, False, 0.0),
    ('Noto Serif', 'Italic', 'noto-serif-italic', {'wdth': 100, 'wght': 400}, False, True, 0.0),
    ('Noto Serif', 'Bold Italic', 'noto-serif-italic', {'wdth': 100, 'wght': 700}, True, True, 0.0),
    ('Noto Sans Mono', 'Regular', 'noto-mono', {'wdth': 100, 'wght': 400}, False, False, 0.0),
    ('Noto Sans Mono', 'Bold', 'noto-mono', {'wdth': 100, 'wght': 700}, True, False, 0.0),
    ('Noto Sans Mono', 'Italic', 'noto-mono', {'wdth': 100, 'wght': 400}, False, True, 10.0),
    ('Noto Sans Mono', 'Bold Italic', 'noto-mono', {'wdth': 100, 'wght': 700}, True, True, 10.0),
    ('Noto Sans Display', 'Regular', 'noto-display', {'wdth': 100, 'wght': 400}, False, False, 0.0),
    ('Noto Sans Display', 'Bold', 'noto-display', {'wdth': 100, 'wght': 700}, True, False, 0.0),
    ('Noto Sans Display', 'Italic', 'noto-display-italic', {'wdth': 100, 'wght': 400}, False, True, 0.0),
    ('Noto Sans Display', 'Bold Italic', 'noto-display-italic', {'wdth': 100, 'wght': 700}, True, True, 0.0),
    ('Noto Sans Symbols', 'Regular', 'noto-symbols', {'wght': 400}, False, False, 0.0),
    ('Noto Sans Symbols', 'Bold', 'noto-symbols', {'wght': 700}, True, False, 0.0),
]

MONO_CELL = 600
MUST_TEXT = 'AaBbHhMmZz019±×÷·•…–—‘’“”«»λαβγΩΑΒΓЖжЯя€£¥©®™'
MUST_MONO = '→←↑↓∀∃≤≥≠'
MUST_SYMBOLS = '←↑→↓↔↕↖↗↘↙−⌀⌂⌃⌄⌈⌉⌊⌋⌒♪♫'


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


def instance(path, axes):
    font = TTFont(path)
    if 'fvar' not in font:
        return font
    present = {a.axisTag for a in font['fvar'].axes}
    location = {tag: value for tag, value in axes.items() if tag in present}
    for a in font['fvar'].axes:
        location.setdefault(a.axisTag, a.defaultValue)
    return instancer.instantiateVariableFont(font, location, updateFontNames=False)


def slant_glyphs(font, angle):
    """Slant every glyph in FONT by ANGLE degrees about half the x-height, preserving advance widths"""
    slant = math.tan(math.radians(angle))
    x_height = font['OS/2'].sxHeight
    matrix = (1.0, 0, slant, 1.0, -slant * x_height / 2, 0)
    glyph_set = font.getGlyphSet()
    glyf = font['glyf']
    hmtx = font['hmtx']
    for name in font.getGlyphOrder():
        advance, _ = hmtx.metrics[name]
        recording = DecomposingRecordingPen(glyph_set)
        glyph_set[name].draw(recording)
        pen = TTGlyphPen(None)
        recording.replay(TransformPen(pen, matrix))
        glyph = pen.glyph()
        glyf.glyphs[name] = glyph
        if glyph.numberOfContours:
            glyph.recalcBounds(glyf)
            lsb = glyph.xMin
        else:
            lsb = 0
        hmtx.metrics[name] = (advance, lsb)
    for tag in ('prep', 'fpgm', 'cvt '):
        if tag in font:
            del font[tag]


def set_names(font, family, style, base_key, axes, bold, italic, slant_angle):
    original = font['name']

    def old(name_id):
        return original.getDebugName(name_id) or ''

    version = old(5).split(';')[0].replace('Version ', '').strip()
    ps_family = family.replace(' ', '')
    ps_style = style.replace(' ', '')
    full = family + ('' if style == 'Regular' else ' ' + style)
    axes_text = ', '.join('%s %s' % (k, v) for k, v in axes.items())
    copyright_lines = [old(0), COPYRIGHT[base_key]]
    if slant_angle:
        version_text = 'Version %s; static instance, %g deg oblique (fonts.st)' % (version, slant_angle)
        desc_text = (
            'Modified Version of %s %s (static instance at %s, slanted %g degrees for oblique italic) '
            'by fonts.st for Pharo (tools/noto/build.py), under the SIL Open Font License 1.1. '
            '%s declares no Reserved Font Name.'
        ) % (family, version, axes_text, slant_angle, family)
    else:
        version_text = 'Version %s; static instance (fonts.st)' % version
        desc_text = (
            'Modified Version of %s %s (static instance at %s) '
            'by fonts.st for Pharo (tools/noto/build.py), under the SIL Open Font License 1.1. '
            '%s declares no Reserved Font Name.'
        ) % (family, version, axes_text, family)
    names = {
        0: ' '.join(dict.fromkeys(line for line in copyright_lines if line)),
        1: family,
        2: style,
        3: '%s;fonts.st;%s-%s' % (version, ps_family, ps_style),
        4: full,
        5: version_text,
        6: '%s-%s' % (ps_family, ps_style),
        7: old(7),
        9: old(9),
        10: desc_text,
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
    if slant_angle:
        font['post'].italicAngle = -float(slant_angle)
        font['hhea'].caretSlopeRise = 1000
        font['hhea'].caretSlopeRun = otRound(1000 * math.tan(math.radians(slant_angle)))
    elif not italic:
        font['post'].italicAngle = 0.0
        font['hhea'].caretSlopeRise, font['hhea'].caretSlopeRun = 1, 0
    font['post'].isFixedPitch = 1 if family == 'Noto Sans Mono' else 0
    os2.recalcAvgCharWidth(font)
    os2.recalcUnicodeRanges(font)
    if hasattr(os2, 'recalcCodePageRanges'):
        os2.recalcCodePageRanges(font)


def build_face(paths, family, style, base_key, axes, bold, italic, slant_angle):
    font = instance(paths[base_key], axes)
    font.recalcTimestamp = False
    if slant_angle:
        slant_glyphs(font, slant_angle)
    for tag in ('hdmx', 'LTSH', 'VDMX', 'DSIG', 'STAT', 'fvar', 'gvar', 'avar', 'HVAR', 'MVAR', 'cvar'):
        if tag in font:
            del font[tag]
    set_names(font, family, style, base_key, axes, bold, italic, slant_angle)
    return font


def file_name(family, style):
    return '%s-%s.ttf' % (family.replace(' ', ''), style.replace(' ', ''))


def check(path, family, style, slant_angle):
    """The checks of a face, on the bytes written"""
    font = TTFont(path)
    problems = []
    cmap = font.getBestCmap()
    required = MUST_SYMBOLS if family == 'Noto Sans Symbols' else (
        MUST_TEXT + MUST_MONO if family == 'Noto Sans Mono' else MUST_TEXT)
    for c in required:
        if ord(c) not in cmap:
            problems.append('no glyph for U+%04X %s' % (ord(c), c))
    if len(font.getGlyphOrder()) >= 65535:
        problems.append('%d glyphs' % len(font.getGlyphOrder()))
    if font['name'].getDebugName(1) != family or font['name'].getDebugName(2) != style:
        problems.append('names %r %r' % (font['name'].getDebugName(1), font['name'].getDebugName(2)))
    if '(fonts.st)' not in (font['name'].getDebugName(5) or ''):
        problems.append('the version string does not record fonts.st')
    if family == 'Noto Sans Mono':
        if font['post'].isFixedPitch != 1:
            problems.append('post.isFixedPitch is %r' % font['post'].isFixedPitch)
        widths = {font['hmtx'][name][0] for name in cmap.values()}
        bad = sorted(w for w in widths if w % MONO_CELL != 0)
        if bad:
            problems.append('non-cell advances %r in Noto Sans Mono' % bad)
        for cp in range(0x20, 0x7F):
            if cp in cmap and font['hmtx'][cmap[cp]][0] != MONO_CELL:
                problems.append('ASCII U+%04X advance %d != %d' % (cp, font['hmtx'][cmap[cp]][0], MONO_CELL))
    if slant_angle and abs(font['post'].italicAngle + slant_angle) > 0.01:
        problems.append('italicAngle %r' % font['post'].italicAngle)
    return problems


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
    for family, style, base_key, axes, bold, italic, slant_angle in FACES:
        font = build_face(paths, family, style, base_key, axes, bold, italic, slant_angle)
        name = file_name(family, style)
        path = os.path.join(options.out, name)
        font.save(path, reorderTables=True)
        saved = TTFont(path)
        log.append('%s: %d glyphs, %d cmap entries, %d bytes' % (
            name, len(saved.getGlyphOrder()), len(saved.getBestCmap()), os.path.getsize(path)))
        problems += ['%s: %s' % (name, p) for p in check(path, family, style, slant_angle)]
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
