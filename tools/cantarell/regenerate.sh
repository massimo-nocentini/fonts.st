#!/bin/sh
# regenerate.sh - fetch and verify the 4 static faces of Cantarell, check them
# against SHA256SUMS, and write the classes of src/FontsST-Cantarell that embed
# them
#
#   tools/cantarell/regenerate.sh WORK_DIR [--write-sums]
#
# WORK_DIR receives the downloads (WORK_DIR/downloads/<key>, see build.py)
# and the 4 TTF files (WORK_DIR/out).  With --write-sums, SHA256SUMS is
# written from the files staged instead of checked (after a change of
# build.py or of its sources).  Needs python3 with fontTools.

set -e

here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
work=${1:?usage: regenerate.sh WORK_DIR [--write-sums]}
mode=${2:---check}
mkdir -p "$work"
work=$(cd "$work" && pwd)

python3 -I "$here/build.py" --downloads "$work/downloads" --out "$work/out" "$mode"

out=$work/out
python3 -I "$root/tools/embed.py" --package FontsST-Cantarell --family 'Cantarell' \
    --generator tools/cantarell/build.py \
    CantarellRegular="$out/Cantarell-Regular.ttf" \
    CantarellBold="$out/Cantarell-Bold.ttf" \
    CantarellItalic="$out/Cantarell-Italic.ttf" \
    CantarellBoldItalic="$out/Cantarell-BoldItalic.ttf"
