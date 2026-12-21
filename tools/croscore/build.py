#!/usr/bin/env python3
"""build.py - build and stage the 12 static faces of the Croscore families

Static faces of Arimo, Tinos and Cousine from google/fonts at a fixed commit
(SOURCES below, each with its SHA256), keeping their full native pan-script
glyph coverage (Latin, Greek, Cyrillic, Hebrew, Vietnamese, arrows, math and
currency):

    Arimo:    Regular, Bold, Italic, Bold Italic (static instances at wght 400/700)
    Tinos:    Regular, Bold, Italic, Bold Italic (unmodified static TTFs)
    Cousine:  Regular, Bold, Italic, Bold Italic (unmodified static TTFs)

All sources are licensed under the SIL Open Font License 1.1 with no Reserved
Font Name: Arimo is a Modified Version under the OFL that keeps its family name
and records the static instantiation in the name table (nameID 3, 5, 10)
alongside the original copyright, trademark and OFL notices; Tinos and Cousine
are the Original Version static TTFs copied byte-for-byte unmodified after
SHA256 verification.

    python3 -I tools/croscore/build.py --downloads DIR --out DIR [--check | --write-sums]

--downloads  where the sources go, each into a directory of its own (DIR/<key>),
             downloaded when missing, always checked against its SHA256 before
             it is read; nothing of them is ever run
--out        where the 12 TTF files go (Arimo-Regular.ttf ...)
--check      exit 1 unless the files written are those of tools/croscore/SHA256SUMS
--write-sums write tools/croscore/SHA256SUMS from the files written

fontTools only (4.46.0 built the SHA256SUMS: another version may write other
bytes for the Arimo instances).  Run it with python3 -I, from any directory.
"""

import argparse
import hashlib
import os
import shutil
import sys
import urllib.request

from fontTools import version as fonttools_version
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

HERE = os.path.dirname(os.path.abspath(__file__))
SUMS = os.path.join(HERE, 'SHA256SUMS')

COMMIT = 'a3ce071dcb9e6fee84b92523b8064a9eee8742ad'  # google/fonts, 2026-12-03
BASE_URL = 'https://raw.githubusercontent.com/google/fonts/' + COMMIT + '/'

# key: (path in google/fonts, SHA256, size)
SOURCES = {
    'arimo': (
        'ofl/arimo/Arimo[wght].ttf',
        'e43898b143ec826ac8cb4034816458a7047fbe0836558de2a1f8c6223ae3e0ca',
        496268,
    ),
    'arimo-italic': (
        'ofl/arimo/Arimo-Italic[wght].ttf',
        'a80fc54fd0233c1dfe298577c4d00f5ae81d5bb83510975e473c47e699b7f4ed',
        543196,
    ),
    'tinos-regular': (
        'ofl/tinos/Tinos-Regular.ttf',
        '60a0e8ef0c04dd5dd69ffe91025fa2ae5836cbd35600a82ba031977557e2cb61',
        521588,
    ),
    'tinos-bold': (
        'ofl/tinos/Tinos-Bold.ttf',
        '393269dbab8899f938db19783eca5eac92eb431f7ae0ab45b8349ca895f1a06b',
        597880,
    ),
    'tinos-italic': (
        'ofl/tinos/Tinos-Italic.ttf',
        '5942266ed398b155d7dc23e36833e7ec6be988f2439bdbeb8ef1bede808eaa91',
        565016,
    ),
    'tinos-bold-italic': (
        'ofl/tinos/Tinos-BoldItalic.ttf',
        'a5de79f0fe863ea0954757acb3d47b3ccd0a930ce3dd5b97230cd3866790a06e',
        578976,
    ),
    'cousine-regular': (
        'ofl/cousine/Cousine-Regular.ttf',
        '1da22250675fc4c42fcf3a9736c44bc0570516105331443b663fd5cfbd1412fe',
        296856,
    ),
    'cousine-bold': (
        'ofl/cousine/Cousine-Bold.ttf',
        '17c8a7245156d2253531c9e529474937b09d9f641c5ae7695c5e33f22822eef4',
        298048,
    ),
    'cousine-italic': (
        'ofl/cousine/Cousine-Italic.ttf',
        'ea2a76ae3d0ece9cd59f0d30fdc08dd70e8f5f457beee5b0852a7b50c2286c7c',
        306880,
    ),
    'cousine-bold-italic': (
        'ofl/cousine/Cousine-BoldItalic.ttf',
        '848e858726fee0ae27b754e4cd6a2755209bf1428a8c91f747696d58c33906c3',
        308292,
    ),
}

ARIMO_COPYRIGHT = 'Copyright 2026 The Arimo Project Authors (https://github.com/googlefonts/arimo)'

# (family, style, base key, axes or None for unmodified static TTF, bold, italic)
FACES = [
    ('Arimo', 'Regular', 'arimo', {'wght': 400}, False, False),
    ('Arimo', 'Bold', 'arimo', {'wght': 700}, True, False),
    ('Arimo', 'Italic', 'arimo-italic', {'wght': 400}, False, True),
    ('Arimo', 'Bold Italic', 'arimo-italic', {'wght': 700}, True, True),
    ('Tinos', 'Regular', 'tinos-regular', None, False, False),
    ('Tinos', 'Bold', 'tinos-bold', None, True, False),
    ('Tinos', 'Italic', 'tinos-italic', None, False, True),
    ('Tinos', 'Bold Italic', 'tinos-bold-italic', None, True, True),
    ('Cousine', 'Regular', 'cousine-regular', None, False, False),
    ('Cousine', 'Bold', 'cousine-bold', None, True, False),
    ('Cousine', 'Italic', 'cousine-italic', None, False, True),
    ('Cousine', 'Bold Italic', 'cousine-bold-italic', None, True, True),
]

MONO_CELL = 1229
MUST_TEXT = 'AaBbHhMmZz019±×÷·•…–—‘’“”«»‹›€£¥©®™éèàùçñßλαβγΩΑΒΓЖжЯяπµ∑∏√∞≈≠≤≥→←↑↓'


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


def set_names(font, family, style, axes, bold, italic):
    original = font['name']

    def old(name_id):
        return original.getDebugName(name_id) or ''

    version = old(5).split(';')[0].replace('Version ', '').strip()
    ps_family = family.replace(' ', '')
    ps_style = style.replace(' ', '')
    full = family + ('' if style == 'Regular' else ' ' + style)
    axes_text = ', '.join('%s %s' % (k, v) for k, v in axes.items())
    copyright_lines = [old(0), ARIMO_COPYRIGHT]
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
        10: (
            'Modified Version of %s %s (static instance at %s) '
            'by fonts.st for Pharo (tools/croscore/build.py), under the SIL Open Font License 1.1. '
            '%s declares no Reserved Font Name.'
        ) % (family, version, axes_text, family),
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


def build_arimo_face(paths, family, style, base_key, axes, bold, italic):
    font = instance(paths[base_key], axes)
    font.recalcTimestamp = False
    for tag in ('hdmx', 'LTSH', 'VDMX', 'DSIG', 'STAT', 'fvar', 'gvar', 'avar', 'HVAR', 'MVAR', 'cvar'):
        if tag in font:
            del font[tag]
    set_names(font, family, style, axes, bold, italic)
    return font


def file_name(family, style):
    return '%s-%s.ttf' % (family.replace(' ', ''), style.replace(' ', ''))


def check(path, family, style, base_key, axes, bold, italic):
    """The checks of a face, on the bytes written or staged"""
    problems = []
    if axes is None and sha256(path) != SOURCES[base_key][1]:
        problems.append('staged SHA256 differs from unmodified upstream source')
    font = TTFont(path)
    cmap = font.getBestCmap()
    for c in MUST_TEXT:
        if ord(c) not in cmap:
            problems.append('no glyph for U+%04X %s' % (ord(c), c))
    if len(font.getGlyphOrder()) >= 65535:
        problems.append('%d glyphs' % len(font.getGlyphOrder()))
    if font['name'].getDebugName(1) != family or font['name'].getDebugName(2) != style:
        problems.append('names %r %r' % (font['name'].getDebugName(1), font['name'].getDebugName(2)))
    if axes is not None and '(fonts.st)' not in (font['name'].getDebugName(5) or ''):
        problems.append('the version string does not record fonts.st')
    os2 = font['OS/2']
    expected_weight = 700 if bold else 400
    if os2.usWeightClass != expected_weight:
        problems.append('OS/2 usWeightClass %d != %d' % (os2.usWeightClass, expected_weight))
    expected_mac = (1 if bold else 0) | (2 if italic else 0)
    if font['head'].macStyle != expected_mac:
        problems.append('head macStyle 0x%x != 0x%x' % (font['head'].macStyle, expected_mac))
    fs = os2.fsSelection
    if bool(fs & 0x01) != italic or bool(fs & 0x20) != bold or bool(fs & 0x40) != (not bold and not italic):
        problems.append('OS/2 fsSelection 0x%x does not match bold=%r italic=%r' % (fs, bold, italic))
    if italic and font['post'].italicAngle >= 0.0:
        problems.append('italicAngle %r is not negative' % font['post'].italicAngle)
    if not italic and font['post'].italicAngle != 0.0:
        problems.append('italicAngle %r is not 0.0' % font['post'].italicAngle)
    if family == 'Cousine':
        if font['post'].isFixedPitch != 1:
            problems.append('post.isFixedPitch is %r' % font['post'].isFixedPitch)
        widths = {font['hmtx'][name][0] for name in cmap.values()}
        bad = sorted(w for w in widths if w % MONO_CELL != 0)
        if bad:
            problems.append('non-cell advances %r in Cousine' % bad)
        for cp in range(0x20, 0x7F):
            if cp in cmap and font['hmtx'][cmap[cp]][0] != MONO_CELL:
                problems.append('ASCII U+%04X advance %d != %d' % (cp, font['hmtx'][cmap[cp]][0], MONO_CELL))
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
    for family, style, base_key, axes, bold, italic in FACES:
        name = file_name(family, style)
        path = os.path.join(options.out, name)
        if axes is not None:
            font = build_arimo_face(paths, family, style, base_key, axes, bold, italic)
            font.save(path, reorderTables=True)
        else:
            shutil.copyfile(paths[base_key], path)
        saved = TTFont(path)
        log.append('%s: %d glyphs, %d cmap entries, %d bytes%s' % (
            name, len(saved.getGlyphOrder()), len(saved.getBestCmap()), os.path.getsize(path),
            ' (unmodified)' if axes is None else ''))
        problems += ['%s: %s' % (name, p) for p in check(path, family, style, base_key, axes, bold, italic)]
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
            fail('the faces written are not those of ' + SUMS)
        print('build.py: the faces are those of ' + SUMS)
    else:
        print(text, end='')


if __name__ == '__main__':
    main()
