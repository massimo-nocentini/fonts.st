#!/bin/sh
# regenerate.sh - build Google Sans Flex and Google Sans Code (with the glyphs
# of Noto that they lack) and Google Sans (pure static instances), check them
# against SHA256SUMS, and write the classes of src/FontsST-GoogleSans that
# embed them (one tag per family)
#
#   tools/google-sans/regenerate.sh WORK_DIR [--write-sums]
#
# WORK_DIR receives the downloads (WORK_DIR/downloads/<key>, see build.py)
# and the 12 TTF files (WORK_DIR/out).  With --write-sums, SHA256SUMS is
# written from the files built instead of checked (after a change of
# build.py or of its sources).  Needs python3 with fontTools 4.46.0.

set -e

here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
work=${1:?usage: regenerate.sh WORK_DIR [--write-sums]}
mode=${2:---check}
mkdir -p "$work"
work=$(cd "$work" && pwd)

python3 -I "$here/build.py" --downloads "$work/downloads" --out "$work/out" "$mode"

out=$work/out
python3 -I "$root/tools/embed.py" --package FontsST-GoogleSans --tag GoogleSansFlex --family 'Google Sans Flex' \
    --generator tools/google-sans/build.py \
    GoogleSansFlexRegular="$out/GoogleSansFlex-Regular.ttf" \
    GoogleSansFlexBold="$out/GoogleSansFlex-Bold.ttf" \
    GoogleSansFlexItalic="$out/GoogleSansFlex-Italic.ttf" \
    GoogleSansFlexBoldItalic="$out/GoogleSansFlex-BoldItalic.ttf"
python3 -I "$root/tools/embed.py" --package FontsST-GoogleSans --tag GoogleSansCode --family 'Google Sans Code' \
    --generator tools/google-sans/build.py \
    GoogleSansCodeRegular="$out/GoogleSansCode-Regular.ttf" \
    GoogleSansCodeBold="$out/GoogleSansCode-Bold.ttf" \
    GoogleSansCodeItalic="$out/GoogleSansCode-Italic.ttf" \
    GoogleSansCodeBoldItalic="$out/GoogleSansCode-BoldItalic.ttf"
python3 -I "$root/tools/embed.py" --package FontsST-GoogleSans --tag GoogleSans --family 'Google Sans' \
    --generator tools/google-sans/build.py \
    GoogleSansRegular="$out/GoogleSans-Regular.ttf" \
    GoogleSansBold="$out/GoogleSans-Bold.ttf" \
    GoogleSansItalic="$out/GoogleSans-Italic.ttf" \
    GoogleSansBoldItalic="$out/GoogleSans-BoldItalic.ttf"
