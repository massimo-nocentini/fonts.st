#!/bin/sh
# regenerate.sh - build and stage the 12 static faces of the three Croscore
# families (Arimo, Tinos and Cousine), check them against SHA256SUMS, and write
# the classes of src/FontsST-Croscore that embed them (one tag per family)
#
#   tools/croscore/regenerate.sh WORK_DIR [--write-sums]
#
# WORK_DIR receives the downloads (WORK_DIR/downloads/<key>, see build.py)
# and the 12 TTF files (WORK_DIR/out).  With --write-sums, SHA256SUMS is
# written from the files written instead of checked (after a change of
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
python3 -I "$root/tools/embed.py" --package FontsST-Croscore --tag Arimo --family 'Arimo' \
    --generator tools/croscore/build.py \
    ArimoRegular="$out/Arimo-Regular.ttf" \
    ArimoBold="$out/Arimo-Bold.ttf" \
    ArimoItalic="$out/Arimo-Italic.ttf" \
    ArimoBoldItalic="$out/Arimo-BoldItalic.ttf"
python3 -I "$root/tools/embed.py" --package FontsST-Croscore --tag Tinos --family 'Tinos' \
    --generator tools/croscore/build.py \
    TinosRegular="$out/Tinos-Regular.ttf" \
    TinosBold="$out/Tinos-Bold.ttf" \
    TinosItalic="$out/Tinos-Italic.ttf" \
    TinosBoldItalic="$out/Tinos-BoldItalic.ttf"
python3 -I "$root/tools/embed.py" --package FontsST-Croscore --tag Cousine --family 'Cousine' \
    --generator tools/croscore/build.py \
    CousineRegular="$out/Cousine-Regular.ttf" \
    CousineBold="$out/Cousine-Bold.ttf" \
    CousineItalic="$out/Cousine-Italic.ttf" \
    CousineBoldItalic="$out/Cousine-BoldItalic.ttf"
