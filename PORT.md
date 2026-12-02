# FrescoGO! in Atmos

The scoreboard of FrescoGO! (`placar/placar.pde`, a Processing sketch)
ported to [Atmos](https://github.com/ia-atmos/lang),
over the environment [pico](https://github.com/ia-atmos/env-pico).

**The port is made with AI** (Claude, in Claude Code), under the direction
of the author of FrescoGO! and of Atmos.

**The reference is v4.1.0**, the version in real use: the source that comes
in its release package
(<https://github.com/frescogo/frescogo/releases/tag/v4.1.0>), kept here as
`placar/placar.pde`.

There are three versions:

| Branch | What |
|--------|------|
| `fidelity` | The port that is one to one with the original, function by function |
| `4.1` | The same program written for Atmos: the flow of a presentation is a hierarchy of tasks, each state is a place in the code, and the screen and the radar are separate from it. Exactly v4.1.0 |
| `master` | `4.1` with the changes of the rule since then (`.claude/plans/TODO.md`): no `trinca` mode (`#5`), no hits by the keyboard and a key of the referee for the clock (`#23`), the rule of time (`#6`), version 4.2.0 (`#24`) |

`fidelity` and `4.1` are checked against the original itself, run over the
same scripted keys, and their rule is that of the readme of
`frescogo/frescogo` at the tag `v4.1.0`. `master` is checked against the
oracle of the score, changed with the rule, and against expected outputs of
its own, checked by hand.

`README.md` and `README-v5.3.0` describe later versions (5.x), which are
not the reference.

## Files

| Path | What |
|------|------|
| `frescogo.atm` | The program: the flow of a presentation as tasks, the keys, the sounds |
| `tela.atm` | The screen, by regions: a function of the state of the game |
| `radar.atm` | The radar: the packets and the filter of the readings |
| `desenho.atm` | The drawing that the screen uses, over pico: boxes, discs, lines, text, images |
| `serial.atm` | The serial line of the radar, over POSIX |
| `jogo.atm` | The configuration and the score, with no pico: tested against the oracle |
| `placar/` | The original: `placar.pde` and `conf.json` of v4.1.0, as the reference |
| `data/` | The images, fonts, and sounds of v4.1.0, and `conf.atm`: the configuration, in sections, with each value apart from the others |
| `oracle/` | The oracle: the functions of the score of the original in plain Java, with the changes of the rule, and scripts of hits |
| `tst/` | The tests: the score against the oracle (`jogo.sh`), scripted presentations with scripted radars, whose reports also go back to the oracle (`fluxo.sh`, `radar.py`, `relatorio.py`), and the screen at chosen frames (`telas.sh`), all with no display |
| `.claude/plans/TODO.md` | What waits for a decision, and what is not done |

## Build and run

The compiler and pico are checkouts beside this one: `frescogo.cfg` gives
pico to the build (`../env-pico/`), and the scoreboard runs with the
compiler.

```
sudo apt-get install libsdl2-dev libsdl2-image-dev libsdl2-mixer-dev libsdl2-ttf-dev libsdl2-gfx-dev
git clone https://github.com/ia-atmos/lang
git clone https://github.com/ia-atmos/env-pico
git clone https://github.com/ia-atmos/pico-frescogo
make -C lang
cd pico-frescogo
../lang/atmos frescogo          # FRESCOGO_SERIAL=/nenhuma: with no radar
tst/run.sh                      # the tests: needs a JDK and xvfb-run
```

The program is made of closed modules (`import`): `frescogo.atm` (the flow),
`jogo.atm` (the score, and the state that the others share), `tela.atm`
(the screen), `desenho.atm`, `radar.atm`, `serial.atm`.

## Operation

The keys of v4.1.0 (the `README.md` of the root describes 5.x, which has
other keys and holds them for seconds), with the changes since then: the
hits are only those of the radar (there are no hits by the keyboard), and
a second `CTRL-↑` starts the clock. None is held here.

The keys with `CTRL`, but the arrows, are held for `tempos.segurar`
seconds (2), as in 5.x (since v4.1.0, `#42`); the arrows count at once. In
the pre-game (before the first serve, `#44`), the names, `CTRL-I` and
`CTRL-A` need not be held.

| Key | What |
|-----|------|
| `CTRL-R` | A new presentation |
| `CTRL-E` | A warm-up: the time runs from the serve, with no falls; the screen shows only the speeds and the time (no points, no report, no record) |
| `CTRL-↑` | The serve: a sequence starts |
| `CTRL-↑` again | In a sequence, before the first hit, once the key of the serve was released: starts the clock, in spite of the radar, with a sound (since v4.1.0, `#23`) |
| `CTRL-↓` | The ball fell |
| `←` `→` | With no radar: a hit of the athlete at the left or at the right; its speed comes from `manual.distancia` and the time to the next hit |
| `CTRL-BACKSPACE` | Between sequences, or before the first hit: discards the last sequence and its fall |
| `CTRL-=` `CTRL--` | One fall more, or less |
| `CTRL-1` `CTRL-2` `CTRL-0` | In the pre-game (before the first serve): types the name of the athlete at the left, at the right, or of the referee, until `ENTER` |
| `CTRL-I` | The athletes change sides |
| `CTRL-A` | The automatic mode: a fall after 3.5 seconds with no reading of the radar, and the serve one second later |
| `CTRL-S` | Ends the presentation, and writes its report; again, writes it again |
| `CTRL-Q` | Closes the program |

A presentation ends when the time is over: 6 minutes, less 12 seconds for
each fall (since v4.1.0, `#6`).
The report, a picture of the screen, and a line of `resultados.csv` go to
`relatorios/`; with a radar, its readings go to `radar.txt`.

`launcher/` has an icon for the desktop, which runs `../lang/atmos
frescogo`.

## The radar

`serial.atm` is the serial line, a small library over POSIX (the list of
ports, `open` at 9600 baud, a read that blocks until a byte arrives, as the
original reads). With `radar.serial = ""` in `data/conf.atm`, the port is the last
one of the system, as in the original; otherwise, the path given. On a
machine with a serial port and no radar, name a port that does not exist
(`radar.serial = "nenhuma"`), or the program waits for the radar at the first
serve.

It was tried with scripted radars (files of packets, which the original
reads too) and over a pseudo-terminal (`tst/radar-pty.py`), not yet with
the device. Windows is left out.

### A first run with the device

What only the author can do. Each step says what to look for.

1. `tst/run.sh` (about 10 minutes): all `ok`.
2. Connect the radar, configured as `radar.md` says. Check its port
   (`ls /dev/ttyUSB*`) and that the user may read it (the group `dialout`).
   Leave `radar.serial = ""`, or write the port in `data/conf.atm`.
3. `./frescogo`. The top of the screen must say `radar` (not `sem radar`), and
   the icon of the radar must be at the side of `radar.lado`. If it says
   `sem radar`, the terminal has `Erro na comunicação com o radar:` and the port
   that was tried.
4. `CTRL-↑`, and hit a ball towards the radar and away from it. Each hit
   must show its speed at the side of who hit, with its sound, and
   `radar.txt` must have a line `>>> [....] -> NNN <<<` for each. A hit of
   the wrong side means `radar.lado`.
5. Stop hitting. The screen stops with the radar silent only if the radar
   itself stops sending (it sends packets with no speed all the time, so it
   should not): if the screen freezes, tell the session (`#18`).
6. `CTRL-↓`, then `CTRL-A` and `CTRL-↑`: with the automatic mode, 3.5
   seconds with no hit must give a fall, and the serve one second later.
7. `CTRL-S`: `relatorios/` must have the report, the picture, and the line
   of the csv. Compare the hits of the report with what was played.
8. If something differs from what v4.1.0 does with the same radar, the
   branch `fidelity` is the port that is one to one: try the same there
   (`git checkout fidelity`, which is built with the `Makefile` of that branch: `make run`), and tell which of the two differs.
