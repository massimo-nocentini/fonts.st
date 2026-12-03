#!/bin/sh
# regenerate.sh - build Google Sans Flex and Google Sans Code with the glyphs
# of Noto that they lack, check them against SHA256SUMS, and write the
# classes of src/FontsST-GoogleSans that embed them
#
#   tools/google-sans/regenerate.sh WORK_DIR [--write-sums]
#
# WORK_DIR receives the downloads (WORK_DIR/downloads/<key>, see build.py)
# and the 8 TTF files (WORK_DIR/out).  With --write-sums, SHA256SUMS is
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
python3 -I "$root/tools/embed.py" --package FontsST-GoogleSans --family 'Google Sans Flex' \
    --generator tools/google-sans/build.py \
    GoogleSansFlexRegular="$out/GoogleSansFlex-Regular.ttf" \
    GoogleSansFlexBold="$out/GoogleSansFlex-Bold.ttf" \
    GoogleSansFlexItalic="$out/GoogleSansFlex-Italic.ttf" \
    GoogleSansFlexBoldItalic="$out/GoogleSansFlex-BoldItalic.ttf"
python3 -I "$root/tools/embed.py" --package FontsST-GoogleSans --family 'Google Sans Code' \
    --generator tools/google-sans/build.py \
    GoogleSansCodeRegular="$out/GoogleSansCode-Regular.ttf" \
    GoogleSansCodeBold="$out/GoogleSansCode-Bold.ttf" \
    GoogleSansCodeItalic="$out/GoogleSansCode-Italic.ttf" \
    GoogleSansCodeBoldItalic="$out/GoogleSansCode-BoldItalic.ttf"
