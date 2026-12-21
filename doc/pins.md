# Pins

The commits of the dependencies that the port is built and tested with.
They are cloned in `.deps/` (gitignored), with `../lang`, `../env-pico`
and `../env-posix` pointing to them. Update this file with each move.

| Dependency | Commit | Since |
|---|---|---|
| lang | 81a8ec0d (branch `index`) | 2026-12-21, index step 2; master: 6484b0a8 |
| env-pico | 61e746b4 (branch `index`) | 2026-12-21, idem; master: fa2b9bf6 |
| env-posix | 9feadb7 | 2026-12-19 (`posix.atm` unchanged since) |

Results at these pins: suite 46/46 plain and ASAN, `make test-idioms`
(lang `tst/idioms.sh *.atm tst/*.atm`) 0 hits.
