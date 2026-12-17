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
| `G.radar` read to clear the radar and to draw it | dbc0654 | `Leitor.Radar` clears it when it starts; `Centro` is spawned only with a radar |

## Left

| Variable | Where | What would remove it | Status |
|---|---|---|---|
| `var saque` | `Jogo` | a command once per press, if key events told a repeat from a press (38dc43d tried it with an `await :key.up` in `Teclas`, and broke 10-crono: the held key of the serve is taken by the pre-game's `Teclas`, and its repeats reach the global one; reverted in 4bfcd7e) | kept (the author, 2026-12-17: "2"): it tells the next sequence that the key of its serve may still be held |
| `R.proximo`, `R.t`, `R.kmh` | the radar filter, `radar.atm` | the filter as a task, the gap after a hit as a `watching` | asked to the author (timing may move) |
| `var resta` | `Esquenta` | each phase gives the value of its clock when CTRL-S ends it | asked to the author |
| `G.radar` read to choose the reader and the pre-game warning | `Sequencia`, `Esquenta`, `PreJogo` | the reader chosen once at the start | a resource fixed at the start, not a state; kept |
| `G.zer`, `G.one` | the sides | data: which athlete is on each side | kept (data) |

## Data, not state

`j` (the record of a presentation), `NOMES`, `recorde`, `SOM`, `CONF`,
`R.leituras` (the window of readings), `crono.t` and `crono.arbitro` (part
of the report).
