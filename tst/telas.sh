#!/bin/sh
# The tests of the screen: runs the port over the scripted presentations of
# `tst/telas.txt`, with no display, and compares each screenshot with the
# expected one at the same frame (`tst/telas/ref/`).
#
# Up to v4.1.0 (the branch `4.1`), the expected screens were those of THE
# ORIGINAL, within a mean difference of 2.5 (the smoothing of the edges, the
# scaling of the images, and the sizes of the text differ). Since the rule
# changed, they are screenshots of the port, checked by hand. A screen
# passes if the mean difference of its pixels (0 to 255) is at most LIMITE.
#
#   tst/telas.sh            checks
#   tst/telas.sh -w         writes the expected screens (check them by hand)
#   tst/telas.sh <dir>      also keeps the screenshots of the port in <dir>

LIMITE=0.5
W=""
if [ "$1" = "-w" ]; then
    W=1; shift
    mkdir -p tst/telas/ref
fi

cd "$(dirname "$0")/.." || exit 1
# the compiler: a checkout of https://github.com/ia-atmos/lang, built, beside
# this one (or ATMOS=<dir>); pico comes by `frescogo.cfg`
ATMOS="${ATMOS:-../lang}"
OUT=$(mktemp -d)
trap 'rm -rf "$OUT"' EXIT
"$ATMOS/atmos" ${FRESCOGO_ASAN:+--debug=asan} --emit=exe:"$OUT/frescogo" frescogo.atm || exit 1      # built once
[ -n "$1" ] && mkdir -p "$1"

err=0
while read -r name frames shot; do
    case "$name" in ''|'#'*) continue ;; esac
    conf="tst/fluxo/$name.conf"
    [ -f "$conf" ] || conf="tst/fluxo/padrao.conf"      # see `tst/radar.py`
    serial="tst/fluxo/$name.radar"      # the packets of the radar, or no radar
    [ -f "$serial" ] || serial=/nenhuma
    FRESCOGO_SERIAL="$serial" FRESCOGO_RADAR="$OUT/radar.txt" FRESCOGO_TS=TESTE FRESCOGO_REL="$OUT/rel" FRESCOGO_CONF="$conf" \
    PICO_TESTS=1 SDL_AUDIODRIVER=dummy PICO_ATM_FRAMES="$frames:16" \
    PICO_ATM_KEYS="$(sed -n 2p "tst/fluxo/$name.keys")" PICO_ATM_SHOT="$shot:$OUT/$name-$shot.png" \
        xvfb-run -a -s "-screen 0 1300x900x24" "$OUT/frescogo" > "$OUT/log" 2>&1
    if [ $? -ne 0 ] || [ ! -f "$OUT/$name-$shot.png" ]; then
        echo "FAIL $name-$shot (exit)"; tail -5 "$OUT/log"; err=1; continue
    fi
    [ -n "$1" ] && cp "$OUT/$name-$shot.png" "$1/"
    if [ -n "$W" ]; then
        cp "$OUT/$name-$shot.png" tst/telas/ref/; echo "wrote $name-$shot"; continue
    fi
    d=$(python3 -I - "tst/telas/ref/$name-$shot.png" "$OUT/$name-$shot.png" <<'PY'
import sys
from PIL import Image, ImageChops
a = Image.open(sys.argv[1]).convert('RGB')
b = Image.open(sys.argv[2]).convert('RGB')
if a.size != b.size:
    print("999")
else:
    h = ImageChops.difference(a, b).convert('L').histogram()
    print("%.2f" % (sum(i*c for i, c in enumerate(h)) / (a.size[0]*a.size[1])))
PY
    )
    if [ "$(echo "$d <= $LIMITE" | bc)" = 1 ]; then
        echo "ok   $name-$shot ($d)"
    else
        echo "FAIL $name-$shot ($d > $LIMITE)"; err=1
    fi
done < tst/telas.txt
exit $err
