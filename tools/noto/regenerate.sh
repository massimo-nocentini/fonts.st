#!/bin/sh
# regenerate.sh - build the 18 static faces of the five Noto families, check
# them against SHA256SUMS, and write the classes of src/FontsST-Noto that embed
# them (one tag per family)
#
#   tools/noto/regenerate.sh WORK_DIR [--write-sums]
#
# WORK_DIR receives the downloads (WORK_DIR/downloads/<key>, see build.py)
# and the 18 TTF files (WORK_DIR/out).  With --write-sums, SHA256SUMS is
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
python3 -I "$root/tools/embed.py" --package FontsST-Noto --tag NotoSans --family 'Noto Sans' \
    --generator tools/noto/build.py \
    NotoSansRegular="$out/NotoSans-Regular.ttf" \
    NotoSansBold="$out/NotoSans-Bold.ttf" \
    NotoSansItalic="$out/NotoSans-Italic.ttf" \
    NotoSansBoldItalic="$out/NotoSans-BoldItalic.ttf"
python3 -I "$root/tools/embed.py" --package FontsST-Noto --tag NotoSerif --family 'Noto Serif' \
    --generator tools/noto/build.py \
    NotoSerifRegular="$out/NotoSerif-Regular.ttf" \
    NotoSerifBold="$out/NotoSerif-Bold.ttf" \
    NotoSerifItalic="$out/NotoSerif-Italic.ttf" \
    NotoSerifBoldItalic="$out/NotoSerif-BoldItalic.ttf"
python3 -I "$root/tools/embed.py" --package FontsST-Noto --tag NotoSansMono --family 'Noto Sans Mono' \
    --generator tools/noto/build.py \
    NotoSansMonoRegular="$out/NotoSansMono-Regular.ttf" \
    NotoSansMonoBold="$out/NotoSansMono-Bold.ttf" \
    NotoSansMonoItalic="$out/NotoSansMono-Italic.ttf" \
    NotoSansMonoBoldItalic="$out/NotoSansMono-BoldItalic.ttf"
python3 -I "$root/tools/embed.py" --package FontsST-Noto --tag NotoSansDisplay --family 'Noto Sans Display' \
    --generator tools/noto/build.py \
    NotoSansDisplayRegular="$out/NotoSansDisplay-Regular.ttf" \
    NotoSansDisplayBold="$out/NotoSansDisplay-Bold.ttf" \
    NotoSansDisplayItalic="$out/NotoSansDisplay-Italic.ttf" \
    NotoSansDisplayBoldItalic="$out/NotoSansDisplay-BoldItalic.ttf"
python3 -I "$root/tools/embed.py" --package FontsST-Noto --tag NotoSansSymbols --family 'Noto Sans Symbols' \
    --generator tools/noto/build.py \
    NotoSansSymbolsRegular="$out/NotoSansSymbols-Regular.ttf" \
    NotoSansSymbolsBold="$out/NotoSansSymbols-Bold.ttf"
