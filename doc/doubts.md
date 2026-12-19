# Doubts of the general review (2026-12-19)

The review that `atmos` relayed on 2026-12-19: migrate (MIGRATE.md), then
PORTS.md section 0, then IDIOMS.md, with no questions to the author.
Each doubt was decided on the conservative side; he reads them at the end.

## D1. `Saque(j, queda)`: a parameter that selects a branch

- What: `Saque` takes `queda`, whether a fall came before it, and its
  branch of the automatic serve awaits forever (`await false`) when it is
  false. Rule 3 of PORTS.md section 0 forbids a field that says what to
  do next; this is a value given at the spawn, read once.
- Options: A. keep it; B. move the branch of the automatic serve to
  `Jogo`, which knows how the sequence ended (`fim == :queda`).
- Choice: A.
- Why: it is an argument read once at the start, not a state that changes
  or is polled; B would only move the same test to the caller.

## D2. A label may not follow a declaration in its block (language)

- What: a phase that comes after the setup of a task cannot have a label:
  `invalid label : unexpected declaration before it` (manual, Goto: "no
  `goto` reaches it"). `Sequencia` declares its sequence, screen and
  reader, then has two phases, `saque` and `golpes`; neither can be
  `::saque::` or `::golpes::`.
- Options: A. no labels in `Sequencia`, the phases named in comments;
  B. a `do { ... }` around each phase, whose first statement is the
  label (the `val` of its result then goes inside, which changes the
  shape); C. move the setup out to a caller.
- Choice: A, and the question goes to `atmos`: PORTS.md section 0 says a
  phase has a label, which no one reads with `??` here, and the rule of
  the declarations was meant for `goto`, not for a label that is only a
  name.
- Why: nothing reads these phases from outside; the labels would only
  name them, and the comments do that without changing the code.

## D3. `Automatico`, `Esquenta`, `Jogo`: phases with no labels

- What: these tasks have phases (off and on; pre-game and after the
  serve; pre-game and the sequences) written as sequences and nestings
  already, with no variable; their outcome values (`ok`, `fim`, `saque`)
  are read once, right after the phase that gave them.
- Options: A. leave them; B. add labels to name the phases.
- Choice: A.
- Why: no state variable, no polling and no one outside reads them; the
  labels would hit D2 in `Esquenta` and `Jogo`.

## D4. `Leitor.Teclado`: `pub.pendente`

- What: a field of the reader read by `Sequencia` at its end.
- Choice: kept: it is data (a hit, its time and athlete), not a phase;
  the author chose it (27b7859).

## D5. `Teclas`: one loop for all the commands (IDIOMS `task-per-key`, SHOULD, uncertain)

- What: the commands are any key with CTRL, held for `tempos.segurar`
  seconds but for the arrows and the keys of `livres`; one loop takes
  them all, with a `watching :key.up` while one is held.
- Options: A. keep the loop; B. one task per key of a command.
- Choice: A.
- Why: the rule came from keys held for movement, where one loop lost a
  release; here a command is any key of the keyboard, and the loop awaits
  each release before the next command, so none is lost (pico does not
  repeat a held key).

## D6. `tela.ROTULOS`: a pool of three labels (IDIOMS `named-tasks-table`, SHOULD)

- What: the two names and the referee are three tasks in a pool;
  `tela.Digita` finds the one to mute by its `pub.idx`.
- Options: A. keep the pool; B. a table `[r0, r1, arbitro]`, indexed by
  `idx`, with no `pub.idx` and no search.
- Choice: A.
- Why: B needs the table pinned where `Digita` sees it: the labels are
  spawned by `Rotulos` for the whole program, and `Digita` is spawned by
  the pre-game, two levels down; a pinned table in a global, or a new
  parameter through `PreJogo` and `Nome`, is more change than the rule
  asks. To be done if the author wants it.

## D7. Sides as numbers (IDIOMS `side-tag-match`, SHOULD)

- What: a side is 0 or 1 (`G.zer`, `G.one`, `CONF.radar.lado`, `jog`), and
  a direction of the radar is 1 or -1.
- Choice: kept.
- Why: they index `NOMES`, come from `frescogo.cfg` and from the bytes of
  the radar, and are written in the report and in the goldens as numbers.
