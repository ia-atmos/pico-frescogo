# Pins

The commits of the dependencies that the port is built and tested with.
They are cloned in `.deps/` (gitignored), with `../lang`, `../env-pico`
and `../env-posix` pointing to them. Update this file with each move.

| Dependency | Commit | Since |
|---|---|---|
| lang | 6484b0a8 | 2026-12-20, pin alignment of all ports (atmos) |
| env-pico | fa2b9bf6 | 2026-12-20, idem |
| env-posix | 9feadb7 | 2026-12-19 (`posix.atm` unchanged since) |

Results at these pins: suite 46/46 plain and ASAN, `make test-idioms`
(lang `tst/idioms.sh *.atm tst/*.atm`) 0 hits.
