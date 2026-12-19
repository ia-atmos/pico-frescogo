# The phases of a sequence (`Sequencia`, `frescogo.atm`)

The review of 2026-12-19 (PORTS.md section 0, rule 3A suspended: written
and done, for the author to read at the end).

## Before

One `par :any` held the end of the sequence (CTRL-DOWN, the time over), the
serve and then the hits, in its third branch. After it, the last hit of the
arrows was counted only if the serve had taken, which the code learned
from a field of the report: `crono.t != nil`. A field that is data (the
time the clock started) also said which phase the sequence had reached.

## Transitions

| From | Event | To |
|---|---|---|
| `saque` | CTRL-DOWN (`:comando` `:Arrow.Down`) | end, `:queda`; no last hit |
| `saque` | `:placar` with no time left | end, `:tempo`; no last hit |
| `saque` | CTRL-BACKSPACE | end, `:desfeita`; this sequence and the one before it are undone |
| `saque` | CTRL-UP (the referee) | `golpes`, the clock from now |
| `saque` | `:golpe` at the speed of a serve | `golpes`, the clock from the hit |
| `golpes` | `:golpe` | `golpes` (the hit counts) |
| `golpes` | CTRL-DOWN, or `:auto.queda` | end, `:queda`, then the last hit |
| `golpes` | `:placar` with no time left | end, `:tempo`, then the last hit |

CTRL-BACKSPACE in `golpes` is not watched, so it is ignored there, as
before (it undoes only between sequences, in `Saque`, or in the serve).

## Skeleton

```
task Fim (j) {                          ;; the end, in both phases
    par :any { await CTRL-DOWN ; :queda } with { await :placar, no time ; :tempo }
}

task Sequencia (j) {
    ...                                 ;; the sequence, its screen, its reader
    ;; saque
    val g = par :any {
        val f = await Fim(j)
        return f                        ;; ended before the serve: no last hit
    } with {
        await CTRL-BACKSPACE
        ... ; return :desfeita          ;; undone
    } with {
        await CTRL-UP ; :arbitro
    } with {
        await :golpe of a serve
    } with {
        ...                             ;; the rest runs while they serve
    }
    ;; golpes
    val fim = par :any {
        await Fim(j)
    } with {
        ...                             ;; the clock starts (g)
        par :any {
            loop h on :golpe { ... }
        } with {
            await :auto.queda ; :queda
        } with {
            ...                         ;; the clock runs
        }
    }
    ...                                 ;; the last hit of the arrows
    fim
}
```

The phases have no labels: a label may not follow a declaration in its
block (`invalid label : unexpected declaration before it`), and the phases
of a sequence come after its setup; see `doc/doubts.md`, D2. Their names
are comments.

The field `crono.t` is data again: only the report and the time read it.
