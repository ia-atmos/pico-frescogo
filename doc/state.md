# State variables

The review rule of `PORTS.md` (section 2, the author, 2026-12-16): a `var`,
a field of a table or a C static that is only read by an `if` or a `match`
to decide what to do next is a state variable, and must go.

The original (`placar/placar.pde`, v4.1.0) keeps its whole flow in globals:
`ESTADO`, `ESTADO_JOGANDO`, `INV`, `AUTO`, `AUTO_ULTIMA`, `NOME`, `MICROS`,
the arrays of the radar filter, and the computed totals.

## Removed

| Variable | Commit | How |
|---|---|---|
| `G.estado` (7 states) | 45cee5b | each phase spawns the clock and the rest it shows |
| `G.nome` (the name being typed) | ac2200f | `tela.Digita` mutes the label of the name |
| `G.livres` (keys that need not be held) | cbb0e4f | the pre-game is a `solo :key`, with its own `Teclas(livres)` |
| `G.auto`, `G.ultima` (automatic mode) | aa366fd | the task `Automatico`, with `:leitura`, `:queda`, `:auto.queda`, `:auto.saque` |
| `E.inicio`, `G.micros` | 1e44eb2 | local to the warm-up and to the clock |
| `J` and its computed fields, `jogo_calc` | 9f81ca9, 690e1b9 | the game is a value of its presentation; time and points computed when needed |
| `G.inv` (written, never read) | 069c727 | CTRL-I is a loop: `tela.Inv` lives while the sides are changed |
| `var modo` + `match` (presentation or warm-up) | dbc0654 | the variable holds the next task to run, `await modo()` |
| `ultimo` [t, jog], shared by `Leitor.Teclado` and `Sequencia` | 27b7859 | the reader is a sequence: the first hit is its first line, and the hit that waits for the next arrow is its `pub` |
| `var resta` (the function of the warm-up's clock) | ce08658 | one `watching` per phase; `inicio` is the serve, or the CTRL-S of the pre-game |
| `R.proximo`, `R.kmh` (the radar filter) | bf58967, fc3d7be, 2d103d6 | `radar.Filtro`, one task for the program, muted with no reader; whether a silence is logged is the place in the code (`Fala`); the flow of the radar is identical |
| `G.radar` read to clear the radar and to draw it | dbc0654 | `Leitor.Radar` clears it when it starts; `Centro` is spawned only with a radar |

## Left

| Variable | Where | What would remove it | Status |
|---|---|---|---|
| `var saque` | `Jogo` | a command once per press, if key events told a repeat from a press (38dc43d tried it with an `await :key.up` in `Teclas`, and broke 10-crono: the held key of the serve is taken by the pre-game's `Teclas`, and its repeats reach the global one; reverted in 4bfcd7e) | kept (the author, 2026-12-17: "2"): it tells the next sequence that the key of its serve may still be held |
| `G.radar` read to choose the reader and the pre-game warning | `Sequencia`, `Esquenta`, `PreJogo` | the reader chosen once at the start | a resource fixed at the start, not a state; kept |
| `G.zer`, `G.one` | the sides | data: which athlete is on each side | kept (data) |

## Data, not state

The last hit in the radar filter, `ultimo` [t, proximo, kmh]: the gate
compares the time of a reading with it, per frame as `radar_be`, which
keeps the flow identical; the window of readings, `leituras`.

`j` (the record of a presentation), `NOMES`, `recorde`, `SOM`, `CONF`,
`crono.t` and `crono.arbitro` (part
of the report).

## Polling, removed (PORTS.md section 7)

| Condition checked at each frame | Commit | Now |
|---|---|---|
| the warning and the end of the warm-up; the rest that runs out in a serve | 8f76817 | awaits of time from the serve |
| the end of the time (Saque, Sequencia); the rest that ran out; the warning of the 30 seconds | d68d072 | an event, `:placar`, emitted by what changes the score; `:seq.placar` within a sequence |
| the event `:quadro` | d68d072 | gone: no one awaited it |

The goldens moved by one frame where a warning or the end now comes at the
instant of its cause (06-quedas in 2f0873d; 03-tempo, 06-quedas and
08-radar-auto in f52cee0, which made 08-radar-auto pass again).
