#!/bin/sh
# All the tests, with no display (needs a JDK, Python with PIL, and
# xvfb-run). The compiler is a checkout of https://github.com/ia-atmos/lang,
# built, beside this one (or ATMOS=<dir>), and pico a checkout of
# https://github.com/ia-atmos/env-pico beside it (see `frescogo.cfg`).
# FRESCOGO_ASAN=1 builds with the address sanitizer (`--debug=asan`), and
# ignores the leaks of the libraries under SDL (`tst/lsan.supp` of pico).
# The build is kept in `build/`.
#
#   tst/run.sh

cd "$(dirname "$0")/.." || exit 1
if [ -n "$FRESCOGO_ASAN" ] && [ -z "$LSAN_OPTIONS" ]; then
    export LSAN_OPTIONS="suppressions=$(realpath ../env-pico)/tst/lsan.supp:print_suppressions=0"
fi
err=0
oracle/run.sh  || err=1
tst/jogo.sh    || err=1
tst/fluxo.sh   || err=1
tst/telas.sh   || err=1
exit $err
