---
paths:
  - "**/*.{c,h,s,cpp,hpp}"
  - "**/*.{py,rs,lua,sh,cs,axaml,js,ts}"
---

# Naming and wording

Goal: a name should be clear to a new reader without asking. "Good enough and
clear" beats "clever and short". Applies to code names, UI text, log messages,
comments and docs. New code follows it; existing code is renamed only when
the user asks.

## Main rule

**A name tells the reader what it is and why it is there, at first read,
without opening the code.** Check every new name with these 5 questions.

This file is about the words in a name, not its casing. Casing comes from
the project: C firmware is snake_case (`rules/c-code-style.md`: `timeout_ms`,
`is_homed`), Qt C++ is camelCase. The examples below are camelCase only to
show the words.

| # | Question | Confusing | Clear |
|---|---|---|---|
| 1 | Can a reader guess it without reading the code? | `Cooling_Update()` | `Cooling_HoldTargetTemp()` |
| 2 | Could it mean two things? | `temp` (temperature? temporary?) | `chamberTempC` |
| 3 | Is it the reader's word (spec, UI, schematic), not a private one? | `conv1`, `jig` | `inputConveyor`, `tray` |
| 4 | Does it hide a surprise? | `GetStatus()` that also clears faults | a separate `ClearFault()` |
| 5 | Is the unit or the yes/no obvious? | `speed`, `notReady` | `speedMmPerS`, `isReady` |

- Say which one: `Stop()` stops the motor or the whole cycle? Write
  `Conveyor_StopMotor()`.
- No double negatives (`isNotEmpty`): use `hasTray`.
- A `Get` / `Is` / `Has` function never changes anything.

**Balance: clear, not long.** A name only has to be clear where it is used.

- Let the context carry words: inside `conveyor.c` write `speedMmPerS`,
  not `conveyorSpeedMmPerS`; the module prefix already says "conveyor".
- Aim for 2-4 words. Longer means the thing does too much or the name
  repeats its context.
- Small scope, short name (a loop `i`); wide scope (public, global),
  fuller name.
- Prefer the common word over a rare exact one: `tray`, not
  `phoneCarrierFixture`.

## Details

- **Plain words, little jargon.** Prefer the everyday word (`stop`, `start`,
  `end`, `find`) over a fancy one (`terminate`, `initiate`, `utilize`,
  `locate`). Use a technical term only when it is the normal name in the
  field (`encoder`, `checksum`, `debounce`, `payload`) - don't stack them.
- **Say what it is or does.** Avoid empty names: `data`, `info`, `value`,
  `handle`, `process`, `manage`, `flag`, `tmp`, `misc`.
- **Common short forms only.** `id`, `min`, `max`, `ms`, `usb`, `gpio`,
  `rx`/`tx` and similar are fine. Don't invent new ones (`op`, `req`, `tgt`,
  `spd`); write the word.
- **No one- or two-letter names** for pointers, locals or parameters (a
  mentor and senior found `a->motion`, `h->ch`, `p->...` hard to follow).
  Name a pointer to an item after the item: `SprayAxis_t *axis = &s_axis[id];`
  then `axis->motion`; `Conveyor_t *conveyor`, `Station_t *station`. A
  parameter that picks an item uses its typed id (`SprayAxisId_t id`), not a
  bare `uint32_t i`. Only plain loop counters keep `i` / `j` (BARR-C: names
  of 3+ characters that say what they hold).
- **Booleans read as yes/no**: `isHomed`, `hasTray`.
- **Units in the name** when a number has one: `timeoutMs`, `speedSps`.
- **One word per idea**, the same in firmware, PC tool, spec and UI.
- Names from outside the code (HAL, datasheets, registers) keep their own
  spelling.
