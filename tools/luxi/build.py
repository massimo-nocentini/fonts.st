#!/usr/bin/env python3
"""build.py - fetch, verify and stage the 12 unmodified static faces of Luxi

Unmodified static TTF faces of Luxi Sans, Luxi Serif and Luxi Mono (Version 1.2)
from neeeeow/Bluecurve at a fixed commit (SOURCES below, each with its SHA256),
keeping their full native Latin, Latin Extended and punctuation/currency glyph
coverage:

    Luxi Sans:   Regular, Bold, Oblique, Bold Oblique (luxis{r,b,ri,bi}.ttf)
    Luxi Serif:  Regular, Bold, Oblique, Bold Oblique (luxir{r,b,ri,bi}.ttf)
    Luxi Mono:   Regular, Bold, Oblique, Bold Oblique (luxim{r,b,ri,bi}.ttf)

CRITICAL LICENSE REQUIREMENT: Bigelow & Holmes Inc. and URW++ GmbH
(fonts/COPYRIGHT.BH, copied verbatim to COPYRIGHT-Luxi.txt at the root of
fonts.st) forbid ANY modification of the font files. Every file is copied
byte-for-byte unmodified after size and SHA256 verification, and COPYRIGHT-Luxi.txt
is checked byte-for-byte against upstream fonts/COPYRIGHT.BH.

    python3 -I tools/luxi/build.py --downloads DIR --out DIR [--check | --write-sums]

--downloads  where the sources go, each into a directory of its own (DIR/<key>),
             downloaded when missing, always checked against its SHA256 before
             it is read; nothing of them is ever run
--out        where the 12 unmodified TTF files go (luxisr.ttf ...)
--check      exit 1 unless the files staged are those of tools/luxi/SHA256SUMS
--write-sums write tools/luxi/SHA256SUMS from the files staged

Uses fontTools read-only to inspect and validate the staged TTF tables. Run it
with python3 -I, from any directory.
"""

import argparse
import hashlib
import os
import shutil
import sys
import urllib.request

from fontTools.ttLib import TTFont

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
SUMS = os.path.join(HERE, 'SHA256SUMS')
COPYRIGHT_LUXI = os.path.join(ROOT, 'COPYRIGHT-Luxi.txt')

COMMIT = 'a6e6c9832913b789417741f7015511f4044ffae6'  # neeeeow/Bluecurve
BASE_URL = 'https://raw.githubusercontent.com/neeeeow/Bluecurve/' + COMMIT + '/fonts/'

# key: (path in neeeeow/Bluecurve/fonts, SHA256, size)
SOURCES = {
    'copyright-bh': (
        'COPYRIGHT.BH',
        '27d47d50006773f1c0bd97661252ae27bb8cfd6951f253bd9d3ef81ed1243934',
        2049,
    ),
    'luxi-sans-regular': (
        'luxisr.ttf',
        '19f7bd6b9f7a400f4c7c1f1e8a817533df16f352d42050a0dbb4553f435df707',
        67548,
    ),
    'luxi-sans-bold': (
        'luxisb.ttf',
        'bd4d2920512c61d4b8b9333b38baeee42bf4b4676d8ce4f139236413c2c5f043',
        69972,
    ),
    'luxi-sans-oblique': (
        'luxisri.ttf',
        '459152bfb3bb3ceb6d9f4ee7c49ddf9c44b628648115489c330a8cd1aa93237e',
        66372,
    ),
    'luxi-sans-bold-oblique': (
        'luxisbi.ttf',
        '11a0092305fb3468cb9ef5cdb292d7262fd58f3d58eff279a8b1a88efc007120',
        65568,
    ),
    'luxi-serif-regular': (
        'luxirr.ttf',
        'd574b4a5e60d6a4f2f7a4c7bf72ed7b8c8a2e0b9c7479a5423d8908a0dda2dc9',
        88732,
    ),
    'luxi-serif-bold': (
        'luxirb.ttf',
        '5afe61a3be695d8c82070ca8cc1bf3d28d7246636d81b773278e7ef6144d1b98',
        87160,
    ),
    'luxi-serif-oblique': (
        'luxirri.ttf',
        '3fbbcb7685aee5e69310edb9dfbc4d33cf4b26ffaddc1f968d13980a3c1d3204',
        86396,
    ),
    'luxi-serif-bold-oblique': (
        'luxirbi.ttf',
        '329a56e0282752a9ebde62774fea1622b9b4e8ab86c4aa880dd12bbe8caa3879',
        85756,
    ),
    'luxi-mono-regular': (
        'luximr.ttf',
        'c01beb574c20a697cff608597083b3c7770d70a08714dee913f2c294aba70d80',
        71784,
    ),
    'luxi-mono-bold': (
        'luximb.ttf',
        'aadb5b1810dad31243e774e0c5a461d1fad9c31a347179dbcf8d5a78ab69816c',
        74076,
    ),
    'luxi-mono-oblique': (
        'luximri.ttf',
        '1d2695df98700781cba3e5f548855772f6b348364bd4093b1064997cbae39196',
        69496,
    ),
    'luxi-mono-bold-oblique': (
        'luximbi.ttf',
        'd387aecb781f31d63a5a1f49978479d8c717c709015ccf622367191cf80db793',
        69872,
    ),
}

# (family, style, base key, bold, oblique)
FACES = [
    ('Luxi Sans', 'Regular', 'luxi-sans-regular', False, False),
    ('Luxi Sans', 'Bold', 'luxi-sans-bold', True, False),
    ('Luxi Sans', 'Oblique', 'luxi-sans-oblique', False, True),
    ('Luxi Sans', 'Bold Oblique', 'luxi-sans-bold-oblique', True, True),
    ('Luxi Serif', 'Regular', 'luxi-serif-regular', False, False),
    ('Luxi Serif', 'Bold', 'luxi-serif-bold', True, False),
    ('Luxi Serif', 'Oblique', 'luxi-serif-oblique', False, True),
    ('Luxi Serif', 'Bold Oblique', 'luxi-serif-bold-oblique', True, True),
    ('Luxi Mono', 'Regular', 'luxi-mono-regular', False, False),
    ('Luxi Mono', 'Bold', 'luxi-mono-bold', True, False),
    ('Luxi Mono', 'Oblique', 'luxi-mono-oblique', False, True),
    ('Luxi Mono', 'Bold Oblique', 'luxi-mono-bold-oblique', True, True),
]

MONO_CELL = 1229
MUST_TEXT = 'AaBbHhMmZz019±×÷·•…–—‘’“”«»‹›€£¥©®™éèàùçñßöüäøåæœłžšµ'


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
            url = BASE_URL + path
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


def check(path, family, style, base_key, bold, oblique):
    """Read-only checks of a staged face, verifying it is byte-for-byte unmodified"""
    problems = []
    expected_digest = SOURCES[base_key][1]
    if sha256(path) != expected_digest:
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
    os2 = font['OS/2']
    expected_weight = 700 if bold else 400
    if os2.usWeightClass != expected_weight:
        problems.append('OS/2 usWeightClass %d != %d' % (os2.usWeightClass, expected_weight))
    expected_mac = (1 if bold else 0) | (2 if oblique else 0)
    if font['head'].macStyle != expected_mac:
        problems.append('head macStyle 0x%x != 0x%x' % (font['head'].macStyle, expected_mac))
    fs = os2.fsSelection
    if bool(fs & 0x01) != oblique or bool(fs & 0x20) != bold or bool(fs & 0x40) != (not bold and not oblique):
        problems.append('OS/2 fsSelection 0x%x does not match bold=%r oblique=%r' % (fs, bold, oblique))
    if oblique and font['post'].italicAngle >= 0.0:
        problems.append('italicAngle %r is not negative' % font['post'].italicAngle)
    if not oblique and font['post'].italicAngle != 0.0:
        problems.append('italicAngle %r is not 0.0' % font['post'].italicAngle)
    expected_fixed = 1 if family == 'Luxi Mono' else 0
    if font['post'].isFixedPitch != expected_fixed:
        problems.append('post.isFixedPitch %r != %d' % (font['post'].isFixedPitch, expected_fixed))
    if family == 'Luxi Mono':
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
    paths = fetch(os.path.abspath(options.downloads))
    _, copyright_digest, copyright_size = SOURCES['copyright-bh']
    if (not os.path.isfile(COPYRIGHT_LUXI)
            or os.path.getsize(COPYRIGHT_LUXI) != copyright_size
            or sha256(COPYRIGHT_LUXI) != copyright_digest):
        fail(COPYRIGHT_LUXI + ' is missing or differs from upstream fonts/COPYRIGHT.BH')
    os.makedirs(options.out, exist_ok=True)
    log = []
    problems = []
    sums = []
    for family, style, base_key, bold, oblique in FACES:
        name = os.path.basename(SOURCES[base_key][0])
        path = os.path.join(options.out, name)
        shutil.copyfile(paths[base_key], path)
        saved = TTFont(path)
        log.append('%s (%s %s): %d glyphs, %d cmap entries, %d bytes (unmodified)' % (
            name, family, style, len(saved.getGlyphOrder()), len(saved.getBestCmap()), os.path.getsize(path)))
        problems += ['%s: %s' % (name, p) for p in check(path, family, style, base_key, bold, oblique)]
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
            fail('the faces staged are not those of ' + SUMS)
        print('build.py: the faces are those of ' + SUMS)
    else:
        print(text, end='')


if __name__ == '__main__':
    main()
