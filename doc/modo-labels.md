# The modes of the program: presentation and warm-up (main, `frescogo.atm`)

The review of 2026-12-19 (PORTS.md section 0, rule 3A suspended: written
and done, for the author to read at the end).

## Before

`var modo` held the next task to run (dbc0654 had replaced a `match` on a
tag by it); a `watching` of CTRL-R or CTRL-E ended the task, and the key
chose the next one: a variable that says "what to do next" (rule 3).

## Transitions

| From | Event | To |
|---|---|---|
| start | | `::apresentacao::` |
| `::apresentacao::` | CTRL-R | `::apresentacao::`, a new one |
| `::apresentacao::` | CTRL-E | `::esquenta::` |
| `::esquenta::` | CTRL-E | `::esquenta::`, a new one |
| `::esquenta::` | CTRL-R | `::apresentacao::` |

## Skeleton

```
loop {
    ::apresentacao::
    watching CTRL-E {
        loop {
            watching CTRL-R { await Apresentacao() }
        }
    }
    ::esquenta::
    watching CTRL-R {
        loop {
            watching CTRL-E { await Esquenta() }
        }
    }
}
```

The key that leaves a mode is watched around it; the key that restarts it
is watched inside its loop. No variable.
