#!/bin/sh
# regenerate.sh - fetch and verify the 12 unmodified static faces of Luxi Sans,
# Luxi Serif and Luxi Mono, check them against SHA256SUMS, and write the classes
# of src/FontsST-Luxi that embed them (one tag per family)
#
#   tools/luxi/regenerate.sh WORK_DIR [--write-sums]
#
# WORK_DIR receives the downloads (WORK_DIR/downloads/<key>, see build.py)
# and the 12 unmodified TTF files (WORK_DIR/out).  With --write-sums,
# SHA256SUMS is written from the files staged instead of checked (after a
# change of build.py or of its sources).  Needs python3 with fontTools.

set -e

here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
work=${1:?usage: regenerate.sh WORK_DIR [--write-sums]}
mode=${2:---check}
mkdir -p "$work"
work=$(cd "$work" && pwd)

python3 -I "$here/build.py" --downloads "$work/downloads" --out "$work/out" "$mode"

out=$work/out
python3 -I "$root/tools/embed.py" --package FontsST-Luxi --tag LuxiSans --family 'Luxi Sans' \
    --generator tools/luxi/build.py \
    LuxiSansRegular="$out/luxisr.ttf" \
    LuxiSansBold="$out/luxisb.ttf" \
    LuxiSansOblique="$out/luxisri.ttf" \
    LuxiSansBoldOblique="$out/luxisbi.ttf"
python3 -I "$root/tools/embed.py" --package FontsST-Luxi --tag LuxiSerif --family 'Luxi Serif' \
    --generator tools/luxi/build.py \
    LuxiSerifRegular="$out/luxirr.ttf" \
    LuxiSerifBold="$out/luxirb.ttf" \
    LuxiSerifOblique="$out/luxirri.ttf" \
    LuxiSerifBoldOblique="$out/luxirbi.ttf"
python3 -I "$root/tools/embed.py" --package FontsST-Luxi --tag LuxiMono --family 'Luxi Mono' \
    --generator tools/luxi/build.py \
    LuxiMonoRegular="$out/luximr.ttf" \
    LuxiMonoBold="$out/luximb.ttf" \
    LuxiMonoOblique="$out/luximri.ttf" \
    LuxiMonoBoldOblique="$out/luximbi.ttf"
