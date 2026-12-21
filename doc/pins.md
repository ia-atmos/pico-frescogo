# Pins

The commits of the dependencies that the port is built and tested with.
They are cloned in `.deps/` (gitignored), with `../lang`, `../env-pico`
and `../env-posix` pointing to them. Update this file with each move.

| Dependency | Commit | Since |
|---|---|---|
| lang | 0b21c713 (main) | 2026-12-21, index merged |
| env-pico | f891f006 (main) | 2026-12-21, index merged |
| env-posix | 9feadb7 | 2026-12-19 (`posix.atm` unchanged since) |

Results at these pins: suite 46/46 plain and ASAN, `make test-idioms`
(lang `tst/idioms.sh *.atm tst/*.atm`) 0 hits.
