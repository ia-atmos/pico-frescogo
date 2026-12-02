#!/bin/sh
# Runs the scoreboard (the port to Atmos) from the directory of the
# repository, where `data/` is and where `relatorios/` goes, with the
# compiler beside it (`../lang`) and pico by `frescogo.cfg` (`../env-pico`).
cd "$(dirname "$(readlink -f "$0")")/.." || exit 1
exec ../lang/atmos frescogo
