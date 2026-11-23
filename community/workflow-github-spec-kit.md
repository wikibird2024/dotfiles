# github/spec-kit

<https://github.com/github/spec-kit> · Python · MIT · fit 🟢

GitHub's spec-driven development kit: a CLI that adds agent commands for a
fixed order: constitution (project rules) → specify → clarify → plan →
tasks → analyze → implement. Works with Claude Code and other agents.

## When we would use it

- Borrow the step order into our own `/design-plan` skill, not install it.
- "Clarify" step: list the open questions before any plan.
- "Analyze" step: check the plan and tasks against the spec before code.

## Watch-outs

- The constitution overlaps our global `CLAUDE.md` and project rules.
- Adds its own folders and scripts to a repo; heavy for one small change.
- Details above come from earlier reading, not a code read (⚪ until a
  `/scout check`).

## Snapshot

| Date | Stars | Version | Open issues |
|---|---|---|---|
| 2026-11-23 | 151k | v1.4.3 | 113 |
