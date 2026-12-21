#!/bin/sh
# regenerate.sh - build the 12 static faces of the three Red Hat families,
# check them against SHA256SUMS, and write the classes of src/FontsST-RedHat
# that embed them (one tag per family)
#
#   tools/redhat/regenerate.sh WORK_DIR [--write-sums]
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
python3 -I "$root/tools/embed.py" --package FontsST-RedHat --tag RedHatText --family 'Red Hat Text' \
    --generator tools/redhat/build.py \
    RedHatTextRegular="$out/RedHatText-Regular.ttf" \
    RedHatTextBold="$out/RedHatText-Bold.ttf" \
    RedHatTextItalic="$out/RedHatText-Italic.ttf" \
    RedHatTextBoldItalic="$out/RedHatText-BoldItalic.ttf"
python3 -I "$root/tools/embed.py" --package FontsST-RedHat --tag RedHatDisplay --family 'Red Hat Display' \
    --generator tools/redhat/build.py \
    RedHatDisplayRegular="$out/RedHatDisplay-Regular.ttf" \
    RedHatDisplayBold="$out/RedHatDisplay-Bold.ttf" \
    RedHatDisplayItalic="$out/RedHatDisplay-Italic.ttf" \
    RedHatDisplayBoldItalic="$out/RedHatDisplay-BoldItalic.ttf"
python3 -I "$root/tools/embed.py" --package FontsST-RedHat --tag RedHatMono --family 'Red Hat Mono' \
    --generator tools/redhat/build.py \
    RedHatMonoRegular="$out/RedHatMono-Regular.ttf" \
    RedHatMonoBold="$out/RedHatMono-Bold.ttf" \
    RedHatMonoItalic="$out/RedHatMono-Italic.ttf" \
    RedHatMonoBoldItalic="$out/RedHatMono-BoldItalic.ttf"
