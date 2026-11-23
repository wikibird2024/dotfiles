# niri desktop

Scrollable-tiling Wayland compositor ([niri](https://github.com/niri-wm/niri)) with the
[Noctalia](https://docs.noctalia.dev/) shell (bar, launcher, notifications, lock, wallpaper).
Where Noctalia is not installed (Ubuntu 24.04: no package) the same keys use waybar, fuzzel,
swaync and swaylock instead, see "Ubuntu (no Noctalia)".
Built for a terminal-first embedded workflow: kitty + tmux + nvim, datasheets, KiCad, browser.

```
niri/.config/niri/
├── config.kdl              # everything: input, layout, workspaces, rules, Noctalia, binds
└── scripts/
    ├── shell               # bar, launcher, panels, lock, media keys: Noctalia or apt tools
    ├── waybar-workspaces   # workspace list for waybar (Ubuntu)
    ├── waybar-notifications # the bar's bell: swaync state and unread count
    ├── scratchpad          # Mod+`  toggle the serial console
    ├── serial-console      # what runs inside it (picocom, auto-reconnect)
    ├── focus-or-launch     # Mod+B / Mod+P  jump to an app or start it
    ├── screenshot          # Print (copy) / Ctrl+Print: Flameshot (satty fallback)
    └── flameshot-bin/grim  # grim for Flameshot (fixes the zoom at scale 1.25)
niri/.config/waybar/        # bar when Noctalia is missing (Ubuntu)
niri/.config/swaync/        # notifications, their panel and the volume/brightness OSD when Noctalia is missing
niri/.config/rudo/          # dock on the left edge when Noctalia is missing: settings, pins, dock.css
niri/.local/share/          # dock launchers (All apps, Settings) + its fallback app icon
niri/.config/satty/         # screenshot editor settings (Print without Flameshot 13)
niri/.config/systemd/user/{app.slice.d,tmux-spawn-.scope.d}/memory-limit.conf
                            # out of memory: the kernel kills one process, the desktop stays
                            # (see who: journalctl -k -g oom-kill); oomd's pressure watch on the
                            # login is off and the kernel thrashing guard (lru_gen min_ttl_ms=1000)
                            # is on, both set by steps/04_stow.sh (sudo). cargo and cmake builds
                            # use 4 jobs (bash/.bashrc) to fit in one pane's limit
niri/.config/systemd/user/niri.service.d/needs-dbus.conf
                            # niri stops with the session bus, so it can't block the next login
niri/.config/systemd/user/niri-{waybar,swayidle}.service
                            # bar and idle timer (5-min lock) when Noctalia is missing; started by
                            # scripts/shell, restarted after a crash
noctalia/.config/noctalia/
└── bar.toml                # bar tweaks (workspace names as labels)
```

`Mod` = Super (Windows key). Full list of niri keys any time: **Mod + Shift + /**.

## The layers

Each layer has its own modifier and all of them use `h j k l`:

| Layer | Handles | Keys |
|---|---|---|
| niri | GUI windows and workspaces | `Mod + …` |
| tmux | terminal sessions, windows, panes (survive closing kitty) | prefix `Ctrl + a`, panes `Alt + hjkl` |
| nvim | editing | leader `Space` |
| tmux ↔ nvim | one grid across nvim splits and tmux panes | `Ctrl + hjkl` (vim-tmux-navigator) |

Rule of thumb: terminal things (build, flash, gdb, logs) go in a **tmux pane**; graphical
things (datasheet, browser, KiCad) are **niri windows**.

## Workspaces

| Key | Name | Opens there automatically |
|---|---|---|
| Mod + 1 | `1 Browser` | Firefox (maximized) |
| Mod + 2 | `2 Dev` | – (kitty/tmux/nvim; PDFs open here beside the code) |
| Mod + 3 | `3 design` | KiCad (eeschema, pcbnew, gerbview) |
| Mod + 4 | `4 Work Apps` | VS Code, Teams |
| Mod + 5 | `5 scratchpad` | where the hidden serial console is parked – don't use |

niri always keeps one extra empty workspace at the end. The number is part of the
name so the bar shows `1 Browser · 2 Dev …` (Noctalia can show either id or name, not both).

## Keys

**Windows and workspaces**

| Key | Action |
|---|---|
| Mod + H / L | focus column left / right |
| Mod + J / K | focus window down / up in the column, else workspace down / up |
| Mod + Shift + H J K L | move window (J/K: into the next workspace at the end) |
| Mod + 1…9 | go to workspace |
| Mod + Shift + 1…9 | move column to workspace |
| Mod + R | cycle column width (1/3, 1/2, 2/3) |
| Mod + F / Mod + Shift + F | maximize column / fullscreen |
| Mod + W | tabbed column (stack datasheets, flip with J/K) |
| Mod + [ / ] | pull neighbour window into this column / push out |
| Mod + C | center column |
| Mod + Ctrl + W / M | screen share: show this window / this monitor. In Teams/Meet share "niri Dynamic Cast Target" once, then switch with these keys without stopping the share; Mod + Ctrl + Shift + W shows nothing |
| Mod + Shift + T | toggle floating |
| Mod + O / Mod + Tab | overview (zoomed out) |
| mouse into top-left corner | overview (hot corner) |
| scroll on the bar's workspace list | previous / next workspace (also Mod + wheel anywhere) |
| Mod + N | notification panel under the bell, with Clear all and Do not disturb (bell: click) |
| Mod + Shift + N | clear all notifications (bell: middle click) |
| Mod + Ctrl + N | do not disturb on/off, bell shows 󰂛; critical alerts still show (bell: right click) |
| Mod + Q | close window |

**Apps**

| Key | Action |
|---|---|
| Mod + Enter | kitty attached to tmux session `main` (created if missing; every window shows that same session) |
| Mod + T | plain kitty (no tmux) |
| Mod + E | file manager (Thunar, same as Super+E in GNOME), a normal tiled window; its pop-ups (copy progress, Properties) float |
| Mod + D | app launcher |
| Mod + Space | input method: English ↔ Vietnamese (fcitx5 + Bamboo), same key as GNOME |
| **Mod + B** | Firefox: jump to it (again = next window) or start it |
| **Mod + P** | datasheet (Sioyek/zathura): jump to it or start Sioyek |
| **Mod + `** | serial console scratchpad (show / hide) |

**Panels and tools** (Noctalia, or the apt tools in "Ubuntu (no Noctalia)")

| Key | Action |
|---|---|
| Mod + S | control center (Wi-Fi, Bluetooth, sound, media) |
| Mod + , | settings |
| Mod + V | clipboard history |
| Mod + Y | wallpaper picker |
| Mod + X | power menu |
| Mod + Alt + L | lock (closing the lid locks; the laptop then suspends by itself) |
| Alt + Tab | window switcher with previews (niri's own); Alt + \` = only windows of the same app |
| Print | **Flameshot**: select an area, draw on it; `Enter` **copies** it, `Esc` cancels |
| Insert / Mod + Shift + S | same as Print. Insert is what this keyboard's PrtSc key sends without Fn (GNOME uses Insert too) |
| Mod + Insert / Mod + Print | **save**: niri's own screenshot tool, drag an area, `Space`/`Enter` saves to `~/Pictures/Screenshots` (and copies), `Esc` cancels |
| Ctrl + Print | full screen, saved to `~/Pictures/Screenshots` and copied |
| Alt + Print | niri's own window screenshot |
| Mod + Shift + D | GTK apps (Thunar, file dialogs) dark ↔ light (`theme gtk`) |
| Mod + Shift + C | pick a color on screen → its `#rrggbb` is copied (niri `pick-color`) |
| volume, brightness, media keys | work, with OSD |

**tmux project switching** ([tms](https://github.com/jrmoulton/tmux-sessionizer), config in `tmux/.config/tms/`)

| Key | Action |
|---|---|
| Ctrl + a, F | pick a git repo → switch to its session (created if missing) |
| Ctrl + a, f | switch between open sessions |

## Workflows

**Coding with a datasheet** – on `2 Dev`: `sioyek datasheet.pdf &` from a tmux pane. It
opens beside kitty at half width. `Mod + H / L` switches, `/REG_NAME` searches in Sioyek,
`t` = table of contents, `Backspace` = jump back.

**Quick look at the web or datasheet** – `Mod + B` (or `Mod + P`), look, `Mod + 1` back.

**Schematic next to the code** – on `3 design` focus KiCad, `Mod + Shift + 1` brings it
beside kitty; `Mod + Shift + 3` sends it back. Or plot the schematic to PDF and open it in
Sioyek, which can search net names.

**Serial output** – `Mod + \``. Connects picocom to the first `/dev/ttyACM*` or
`/dev/ttyUSB*` at 115200 (waits if none). Hiding does not disconnect.
Inside: `Ctrl + a`, `Ctrl + x` quits picocom, then Enter reconnects or `s` gives a shell;
`Ctrl + c` while waiting gives a shell. Other speed: `BAUD=9600 ~/.config/niri/scripts/serial-console`.

**Another project** – `Ctrl + a`, `F` in tmux, type part of the repo name.

## Changing things

- Edit `config.kdl`; niri reloads it on save. Check first with `niri validate`.
  A mistake keeps the old config and shows a red notice.
- App id of a window (for rules): `niri msg windows` while it is open.
- Noctalia: the Settings window (`Mod + ,`) writes `~/.local/state/noctalia/settings.toml`,
  which is **not** tracked and **overrides** `noctalia/.config/noctalia/*.toml`.
- Renaming a workspace while niri runs creates a new empty one; move windows with
  `Mod + Shift + <n>`, or log out and back in.

## Gotchas (why some lines exist)

- **Flameshot on niri:** four things break with a plain `flameshot gui`, and
  `scripts/screenshot` works around each (Flameshot 13.3; GNOME and i3 use it on X11 as is):
  - Capture: the desktop portal fails on niri. Flameshot 13.x can run grim itself
    (`useGrimAdapter=true`); Ubuntu's 12.1 was built without that and 14.0+ removed it, so
    bootstrap installs the 13.3.0 deb and holds it (`apt-mark hold flameshot`).
  - Copy: Flameshot's own copy (Ctrl+C) never reaches the clipboard — its background
    process has no focused window (flameshot #2848, #3556; tested here with
    `flameshot full -c`). So Print runs `flameshot gui --raw` and passes the picture to
    `wl-copy`, the usual community fix. With `--raw` Flameshot drops its Copy and Save
    buttons and only `Enter` is left, so saving is a separate key: niri's own screenshot
    tool (Mod+Insert), which writes to `screenshot-path`.
  - The overlay asks for fullscreen, which made niri open a column and scroll there and
    back (niri discussion #3751); the `flameshot` window rule opens it floating instead
    (flameshot #4948).
  - 13.3 shows grim's picture without the screen scale (zoomed in at 1.25);
    `scripts/flameshot-bin/grim` adds `-s 1`.
  The script writes the grim keys into `~/.config/flameshot/flameshot.ini` on each run
  (Flameshot rewrites that file). Without Flameshot 13.x (e.g. Arch) it uses slurp + grim +
  satty (niri discussion #1737); satty is built with `cargo install satty --locked` because
  its release binary needs a newer glibc than Ubuntu 24.04.

- **Clipboard keeper:** on Wayland the copied data lives in the app you copied from, so
  closing it emptied the clipboard (copy in Thunar, close Thunar, paste gives nothing).
  `wl-clip-persist --clipboard regular` (started in `config.kdl`, both shells) copies it
  into itself so it stays. `cliphist` is only the history (Mod+V); it does not keep the
  clipboard alive. Built with `cargo install --git` (not on crates.io; Arch has a package).

- The scratchpad runs in **foot**, not kitty: kitty sets its app id after the window
  opens, so the floating rule never matched.
- Sioyek restores its last window state (maximized); the PDF rule has
  `open-maximized false` and `open-maximized-to-edges false` to keep it at half width.
- Sioyek opens a new PDF in its existing window; `sioyek --new-window file.pdf` for more.
- Scaling: niri uses 1.25 on the laptop screen; the i3 session gets the same from
  `Xft.dpi: 120` in `Xresources/.Xresources`.

## Ubuntu (no Noctalia)

Noctalia's apt repo only has Ubuntu 26.04 packages and a source build needs newer
sdbus-c++ / WirePlumber than 24.04 has, so on 24.04 `scripts/shell` uses apt tools.
Every key in `config.kdl` calls `scripts/shell <command>`; it runs Noctalia when
`noctalia` is on `PATH`, so installing Noctalia later (e.g. after a 26.04 upgrade) needs
no config change.

The same tools work on Arch: `~/.config/niri/scripts/shell use waybar` switches this
machine to them even with Noctalia installed (`shell use noctalia` goes back). The choice
is saved in `~/.local/state/niri/shell` (not in the repo), so each machine keeps its own.

| Key | Without Noctalia |
|---|---|
| bar | waybar: workspaces left; clock + notification bell (+ auto-shutdown when on) in the middle; tray, status pill (sound, network, RAM, battery) and power right. Click the network for Wi-Fi/VPN (GNOME Settings), RAM for htop, the bell for the notification panel (swaync; the number = unread), the clock for a month calendar like GNOME's (gsimplecal; double-click a day or right-click the clock = GNOME Calendar with events) |
| left screen edge | dock ([rudo](https://github.com/skorotkiewicz/rudo)), always shown; windows open to the right of it, never over it. Pinned apps (All apps, Files, Browser, Terminal, Settings), then other open apps, Power menu, and the grid button to pin an app. A pill under an icon = it is open (accent = focused). Click = go to it or start it; right click = its windows, **Pin to Dock** / **Unpin from Dock**; drag a pinned icon to reorder. Pins are saved in `rudo/pins.json` (in the repo), size and position in `rudo/settings.json` (`icon_size`, rudo reloads it live) |
| Mod + D | fuzzel |
| Mod + S | GNOME Settings (Wi-Fi, Bluetooth, sound) |
| Mod + , | `config.kdl` in nvim |
| Mod + V | clipboard history (cliphist + fuzzel) |
| Mod + Y | pick a wallpaper from `~/Pictures/wallpaper` (swaybg) |
| Mod + X | power menu (fuzzel): lock, log out, suspend, reboot, power off, auto shutdown on/off |
| Mod + Alt + L | swaylock; black cover after 2 min (any input closes it, no password), auto-lock after 1 min (company rule), screens off after 6 min (swayidle) |
| volume / brightness / media keys | wpctl / brightnessctl / playerctl, OSD with a bar from swaync (top middle, not kept in the panel) |

Colors follow the `theme` profile (`theme <name>` recolors the bar, launcher,
notifications, lock screen and niri's focus ring live): `scripts/shell` builds
each tool's config from its repo file (`waybar/style.css`, `fuzzel/fuzzel.ini`, `rudo/dock.css`,
`swaync/notifications.css`) plus the palette, in `~/.cache/niri-shell/` (the dock's and
swaync's go to `style.css` next to their repo file, not tracked, as they read only that); the focus
ring comes from `colors.kdl` there, which `config.kdl` includes (niri reloads it by itself).
Edit the repo files, never the generated ones.

Look: the wallpaper (swaybg) stays still behind the workspaces in the overview; the
launcher has a shadow and a blurred background.
Notifications and their panel are hidden from screen shares (`block-out-from "screencast"`:
Teams, OBS through the desktop portal); a direct capture (grim, wf-recorder) still shows them.

**Auto shutdown** (`~/.local/bin/auto-shutdown`, from `niri/.local/bin/`): powers the PC off
when you have been away and nothing is busy. **Off by default, and off again after every
reboot**, so it only runs on the evenings you turn it on. Switch it in the **power menu
(Mod+X)**: "Auto shutdown: turn on (after 30 min idle)" / "turn off". While it is on the bar
shows a yellow `󰐥 30m`; clicking it opens the power menu.

```
auto-shutdown on [minutes]    # other idle time than the menu's 30 min
auto-shutdown off
auto-shutdown status          # on/off and what keeps the PC busy
auto-shutdown busy make -j8   # the PC stays on until this command ends
```

- Idle = no keyboard/mouse (swayidle calls it after 1 min). A playing video blocks idle.
- Busy = any `systemd-inhibit` block lock on shutdown: `auto-shutdown busy`, every Claude Code session
  that is working (hooks `UserPromptSubmit` / `Stop` / `SessionEnd` in `~/.claude/settings.json`,
  the lock also ends when that Claude exits), or a remote (ssh) login. Busy → check again every 5 min.
  Not an idle lock: that turns off all swayidle timers, so the 1 min screen lock would stop too.
- Then a notification "Shutting down in 2 min"; any key or mouse move cancels it.
- Only under niri with the waybar set (swayidle runs from `scripts/shell start`).

Ubuntu's waybar package turns `waybar.service` on for every graphical session. It
crash-loops under GNOME/X11 and would give niri a second bar, so mask it for your user:
`systemctl --user mask waybar.service mako.service` (`scripts/shell` starts waybar itself, as
the unit `niri-waybar`; mako ignored its config when started that way and swaync replaces it).
swaync is started through its own `swaync.service` (D-Bus starts the same unit), which reads
`~/.config/swaync/` and restarts after a crash; the drop-in `swaync.service.d/niri-only.conf`
keeps it out of GNOME sessions (GNOME Shell owns notifications there).
**Never `apt remove mako-notifier`:** if it was picked as an optional package in
`pacstall -I niri`, the niri package depends on it and apt removes niri too (happened
2026-10-09: the next login had no niri). Leave mako installed; `mako.service` is masked. swayidle runs as `niri-swayidle`, also restarted after a crash,
so the 5-min lock never silently stops: `journalctl --user -u niri-swayidle`. The same
script also starts the polkit agent (`policykit-1-gnome`), since its autostart entry only
runs under XFCE/Unity/Cinnamon.

**GNOME and niri side by side.** GDM shows every installed session under the ⚙ button on
the login screen, but it hides Wayland sessions (niri) while `/etc/gdm3/custom.conf` has
`WaylandEnable=false`. Comment that line out. To keep GNOME on X11 as before, set the
default session to `ubuntu-xorg` ("Ubuntu on Xorg"); with Wayland on, plain `ubuntu`
means GNOME on Wayland. Autologin always starts the last session, so turn it off
(`AutomaticLoginEnable=False`) to choose at every login.

## Install on a new machine

`./bootstrap.sh` installs `niri noctalia xwayland-satellite foot picocom jq` (Arch), or on
Ubuntu the tools in the table above plus `foot picocom jq` (niri and xwayland-satellite come
from [pacstall](https://pacstall.dev): `pacstall -I niri xwayland-satellite`), and stows `niri` and
`noctalia`. If niri already created `~/.config/niri`, `04_stow.sh` moves it to
`~/.config/niri.bak.*` first. Serial access needs the `uucp` group
(`sudo usermod -aG uucp $USER`).
