# Pins

The commits of the dependencies that the port is built and tested with.
They are cloned in `.deps/` (gitignored), with `../lang`, `../env-pico`
and `../env-posix` pointing to them. Update this file with each move.

| Dependency | Commit | Since |
|---|---|---|
| lang | 362e041a (main) | 2026-12-22, pin alignment of all ports (atmos) |
| env-pico | de2c6d7f (main) | 2026-12-22, idem |
| env-posix | fdb12eb4 (main) | 2026-12-22, idem (`posix.atm` unchanged) |

Results at these pins: suite 46/46 plain and ASAN, `make test-idioms`
(lang `tst/idioms.sh *.atm tst/*.atm`) 0 hits.
