#!/usr/bin/env python3
"""build.py - fetch, verify and stage the 4 static faces of Cantarell from google/fonts

Unmodified static TTF faces of Cantarell (Version 1.004) from google/fonts at a
fixed commit (SOURCES below, each with its SHA256), keeping their full native
Latin, Latin Extended and punctuation/currency glyph coverage:

    Cantarell:  Regular, Bold, Italic, Bold Italic

All sources are licensed under the SIL Open Font License 1.1 with no Reserved
Font Name (Original Version, copied verbatim after SHA256 verification).

    python3 -I tools/cantarell/build.py --downloads DIR --out DIR [--check | --write-sums]

--downloads  where the sources go, each into a directory of its own (DIR/<key>),
             downloaded when missing, always checked against its SHA256 before
             it is read; nothing of them is ever run
--out        where the 4 TTF files go (Cantarell-Regular.ttf ...)
--check      exit 1 unless the files staged are those of tools/cantarell/SHA256SUMS
--write-sums write tools/cantarell/SHA256SUMS from the files staged

Uses fontTools to inspect and validate the staged TTF tables. Run it with
python3 -I, from any directory.
"""

import argparse
import hashlib
import os
import shutil
import sys
import urllib.request

from fontTools.ttLib import TTFont

HERE = os.path.dirname(os.path.abspath(__file__))
SUMS = os.path.join(HERE, 'SHA256SUMS')

COMMIT = 'a3ce071dcb9e6fee84b92523b8064a9eee8742ad'  # google/fonts, 2026-12-03
BASE_URL = 'https://raw.githubusercontent.com/google/fonts/' + COMMIT + '/'

# key: (path in google/fonts, SHA256, size)
SOURCES = {
    'cantarell-regular': (
        'ofl/cantarell/Cantarell-Regular.ttf',
        '840a255779258a2b24b5e3d1f32a821ed641fdd5ef1e47c4dc180064db9ccfa1',
        43156,
    ),
    'cantarell-bold': (
        'ofl/cantarell/Cantarell-Bold.ttf',
        '1b15d4acd20df636755bafa1e026e73fb277740aa27442198795fcf0d1cb9818',
        44936,
    ),
    'cantarell-italic': (
        'ofl/cantarell/Cantarell-Italic.ttf',
        '113797007a0baa9eaba2688de40b51f1d907f5c4f2add61cfd25a5e626153613',
        45728,
    ),
    'cantarell-bold-italic': (
        'ofl/cantarell/Cantarell-BoldItalic.ttf',
        '913df4975de5e304a2395c7e1b9c994dad4bc93f1e80b94ec8662113d87d3e3b',
        47848,
    ),
}

# (family, style, base key, bold, italic)
FACES = [
    ('Cantarell', 'Regular', 'cantarell-regular', False, False),
    ('Cantarell', 'Bold', 'cantarell-bold', True, False),
    ('Cantarell', 'Italic', 'cantarell-italic', False, True),
    ('Cantarell', 'Bold Italic', 'cantarell-bold-italic', True, True),
]

MUST_TEXT = 'AaBbHhMmZz019±×÷·•…–—‘’“”«»€£¥©®™éèàùçñß'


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


def file_name(family, style):
    return '%s-%s.ttf' % (family.replace(' ', ''), style.replace(' ', ''))


def check(path, family, style, bold, italic):
    """The checks of a face, on the bytes staged"""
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
    os.makedirs(options.out, exist_ok=True)
    log = []
    problems = []
    sums = []
    for family, style, base_key, bold, italic in FACES:
        name = file_name(family, style)
        path = os.path.join(options.out, name)
        shutil.copyfile(paths[base_key], path)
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
            fail('the faces staged are not those of ' + SUMS)
        print('build.py: the faces are those of ' + SUMS)
    else:
        print(text, end='')


if __name__ == '__main__':
    main()
