---
name: project-company-lock-rule
description: "Company rule since 2026-10-30 - 1 min idle lock; GNOME locks at 1 min, niri (Hao's choice 2026-11-21) black cover at 1 min + lock at 2 min"
metadata:
  node_type: memory
  type: project
  originSessionId: 8b995bf6-e0d7-4118-9f58-5d7a8b67fb0e
  modified: 2026-11-21T01:34:45.455Z
---

Company rule (new on 2026-10-30, was 5 min): the screen locks after **1 minute** idle.

On 2026-11-21 Hao Tran chose, for **niri only**: black cover (no password) at 1 min, real lock at 2 min. Hao was told this likely does not meet a strict "lock after 1 min" wording; it is their call. GNOME stays at a 1 min lock.

**Why:** company security rule; niri split is a deliberate trade-off by the user, not a bug to "fix" back.

**How to apply:** niri timers live in `niri/.config/systemd/user/niri-swayidle.service` (cover 60, lock 120). Don't raise the niri lock above 120 s or GNOME above 60 s without asking. GNOME: `gsettings org.gnome.desktop.session idle-delay 60` (+ screensaver lock-delay 0); this lives in dconf, not in the repo, so a new machine needs it set again. A logind "idle" inhibitor (`systemd-inhibit --what=idle`) turns the niri lock off too, so use only "shutdown" inhibitors.
