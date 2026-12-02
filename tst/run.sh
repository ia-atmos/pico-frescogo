#!/bin/sh
# All the tests, with no display (needs a JDK, Python with PIL, and
# xvfb-run). The compiler is a checkout of https://github.com/ia-atmos/lang,
# built, beside this one (or ATMOS=<dir>), and pico a checkout of
# https://github.com/ia-atmos/env-pico beside it (see `frescogo.cfg`).
# ATMOS_ASAN=1 builds with the address sanitizer.
#
#   tst/run.sh

cd "$(dirname "$0")/.." || exit 1
err=0
oracle/run.sh  || err=1
tst/jogo.sh    || err=1
tst/fluxo.sh   || err=1
tst/telas.sh   || err=1
exit $err
