#!/usr/bin/env python3
"""build.py - build 12 static faces of three Red Hat families from google/fonts

Static instances of three variable Red Hat families from google/fonts at a fixed
commit (SOURCES below, each with its SHA256), keeping their full native glyph
coverage:

    Red Hat Text:     Regular, Bold, Italic, Bold Italic (wght 400/700)
    Red Hat Display:  Regular, Bold, Italic, Bold Italic (wght 400/700)
    Red Hat Mono:     Regular, Bold, Italic, Bold Italic (wght 400/700)

All sources are licensed under the SIL Open Font License 1.1 with no Reserved
Font Name, and so are the static faces built: a Modified Version under the OFL
that keeps the original family names and records the static instantiation in the
name table (nameID 3, 5, 10) alongside the original copyright, trademark and OFL
notices.

    python3 -I tools/redhat/build.py --downloads DIR --out DIR [--check | --write-sums]

--downloads  where the sources go, each into a directory of its own (DIR/<key>),
             downloaded when missing, always checked against its SHA256 before
             it is read; nothing of them is ever run
--out        where the 12 TTF files go (RedHatText-Regular.ttf ...)
--check      exit 1 unless the files built are those of tools/redhat/SHA256SUMS
--write-sums write tools/redhat/SHA256SUMS from the files built

fontTools only (4.46.0 built the SHA256SUMS: another version may write other
bytes for the same fonts).  Run it with python3 -I, from any directory.
"""

import argparse
import hashlib
import os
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
    'redhat-text': (
        'ofl/redhattext/RedHatText[wght].ttf',
        '52343c51f688537b72967b78a7883ac29d96d698e0f0707bb11bac1987e0855d',
        97332,
    ),
    'redhat-text-italic': (
        'ofl/redhattext/RedHatText-Italic[wght].ttf',
        'e7c263cf563dbd9fea7567839e22f3e34ed21234bd0a9b057402f921d1b1fa7e',
        99664,
    ),
    'redhat-display': (
        'ofl/redhatdisplay/RedHatDisplay[wght].ttf',
        '46c9d4c4a2415e7e72020b318f5cda2bcbc9018d78b1a67e480a76d8d6e4b379',
        98360,
    ),
    'redhat-display-italic': (
        'ofl/redhatdisplay/RedHatDisplay-Italic[wght].ttf',
        '6f1e62869decc48f589b022b88b486b1f3f55792618e79f986a6b656c9378a59',
        100788,
    ),
    'redhat-mono': (
        'ofl/redhatmono/RedHatMono[wght].ttf',
        '253377ac29ccce89cb1b5fb297c69812ffe993b0c436322b3656323ff30fd14f',
        68356,
    ),
    'redhat-mono-italic': (
        'ofl/redhatmono/RedHatMono-Italic[wght].ttf',
        'bdb184e308ec6dfb2790a5ec6a0b1aceb2aca32b95db447873451934eb3517b7',
        71768,
    ),
}

COPYRIGHT_LINE = 'Copyright 2024 The Red Hat Project Authors (https://github.com/RedHatOfficial/RedHatFont)'

# (family, style, base key, axes, bold, italic)
FACES = [
    ('Red Hat Text', 'Regular', 'redhat-text', {'wght': 400}, False, False),
    ('Red Hat Text', 'Bold', 'redhat-text', {'wght': 700}, True, False),
    ('Red Hat Text', 'Italic', 'redhat-text-italic', {'wght': 400}, False, True),
    ('Red Hat Text', 'Bold Italic', 'redhat-text-italic', {'wght': 700}, True, True),
    ('Red Hat Display', 'Regular', 'redhat-display', {'wght': 400}, False, False),
    ('Red Hat Display', 'Bold', 'redhat-display', {'wght': 700}, True, False),
    ('Red Hat Display', 'Italic', 'redhat-display-italic', {'wght': 400}, False, True),
    ('Red Hat Display', 'Bold Italic', 'redhat-display-italic', {'wght': 700}, True, True),
    ('Red Hat Mono', 'Regular', 'redhat-mono', {'wght': 400}, False, False),
    ('Red Hat Mono', 'Bold', 'redhat-mono', {'wght': 700}, True, False),
    ('Red Hat Mono', 'Italic', 'redhat-mono-italic', {'wght': 400}, False, True),
    ('Red Hat Mono', 'Bold Italic', 'redhat-mono-italic', {'wght': 700}, True, True),
]

MONO_CELL = 600
MUST_TEXT = 'AaBbHhMmZz019±×÷·•…–—‘’“”«»‹›€£¥©®™éèàùçñßöüäøåæœłžšµ≠↑↓'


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
    copyright_lines = [old(0), COPYRIGHT_LINE]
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
            'by fonts.st for Pharo (tools/redhat/build.py), under the SIL Open Font License 1.1. '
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
    font['post'].isFixedPitch = 1 if family == 'Red Hat Mono' else 0
    os2.recalcAvgCharWidth(font)
    os2.recalcUnicodeRanges(font)
    if hasattr(os2, 'recalcCodePageRanges'):
        os2.recalcCodePageRanges(font)


def build_face(paths, family, style, base_key, axes, bold, italic):
    font = instance(paths[base_key], axes)
    font.recalcTimestamp = False
    for tag in ('hdmx', 'LTSH', 'VDMX', 'DSIG', 'STAT', 'fvar', 'gvar', 'avar', 'HVAR', 'MVAR', 'cvar'):
        if tag in font:
            del font[tag]
    set_names(font, family, style, axes, bold, italic)
    return font


def file_name(family, style):
    return '%s-%s.ttf' % (family.replace(' ', ''), style.replace(' ', ''))


def check(path, family, style, bold, italic):
    """The checks of a face, on the bytes written"""
    font = TTFont(path)
    problems = []
    cmap = font.getBestCmap()
    for c in MUST_TEXT:
        if ord(c) not in cmap:
            problems.append('no glyph for U+%04X %s' % (ord(c), c))
    if len(font.getGlyphOrder()) >= 65535:
        problems.append('%d glyphs' % len(font.getGlyphOrder()))
    if font['name'].getDebugName(1) != family or font['name'].getDebugName(2) != style:
        problems.append('names %r %r' % (font['name'].getDebugName(1), font['name'].getDebugName(2)))
    if '(fonts.st)' not in (font['name'].getDebugName(5) or ''):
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
    if family == 'Red Hat Mono':
        if font['post'].isFixedPitch != 1:
            problems.append('post.isFixedPitch is %r' % font['post'].isFixedPitch)
        widths = {font['hmtx'][name][0] for name in cmap.values()}
        bad = sorted(w for w in widths if w % MONO_CELL != 0)
        if bad:
            problems.append('non-cell advances %r in Red Hat Mono' % bad)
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
        font = build_face(paths, family, style, base_key, axes, bold, italic)
        name = file_name(family, style)
        path = os.path.join(options.out, name)
        font.save(path, reorderTables=True)
        saved = TTFont(path)
        log.append('%s: %d glyphs, %d cmap entries, %d bytes' % (
            name, len(saved.getGlyphOrder()), len(saved.getBestCmap()), os.path.getsize(path)))
        problems += ['%s: %s' % (name, p) for p in check(path, family, style, bold, italic)]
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
