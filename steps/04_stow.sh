#!/usr/bin/env bash
# Step 4 — Symlink configs using GNU Stow
# Re-stows every package with -R (restow) so new files are picked up.

set -euo pipefail
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$DOTFILES_DIR/lib/log.sh"

log_step "04 — Stow configs"

cd "$DOTFILES_DIR"

# ── Packages to stow ─────────────────────────────────────────
# neovim is the active config; neovim_light (lighter variant) is not stowed.
STOW_PKGS=(
    neovim
    bash
    tmux
    alacritty
    kitty
    starship
    i3_wm_endervour
    picom
    zathura
    flameshot
    thunar
    fontconfig
    mods
    clang
    claude
    vim
    niri
    noctalia
    theme
    git
    kanata
)

# ~/.claude must be a real folder before stowing `claude`: if it is missing,
# stow would link the whole folder into this repo and Claude Code would write
# credentials, history and sessions into git. Same for skills/ (the app adds
# its own synced skills there) and rules/ (personal rules stay out of git).
mkdir -p "$HOME/.claude/skills" "$HOME/.claude-personal/skills" \
    "$HOME/.claude/agents" "$HOME/.claude-personal/agents" \
    "$HOME/.claude/rules" "$HOME/.claude-personal/rules"

# settings.json is linked from claude/ (both accounts share it). A real one,
# from Claude Code or an older bootstrap, makes stow refuse: keep it as a backup.
for dir in "$HOME/.claude" "$HOME/.claude-personal"; do
    if [ -f "$dir/settings.json" ] && [ ! -L "$dir/settings.json" ]; then
        mkdir -p "$dir/backups"
        mv "$dir/settings.json" "$dir/backups/settings.json.bak.$(date +%s)"
        log_warn "Existing $dir/settings.json moved to $dir/backups/"
    fi
done

# Same for ~/.config/systemd/user (kanata ships a unit there): systemd and
# `systemctl --user enable` write into it, so it must not be a link into the repo.
# Drop-in folders (*.service.d) must be real folders too: systemd skips a
# drop-in folder that is a symlink, so stow must link the files inside instead.
# A folder stow already linked must go first: `mkdir -p` on it does nothing
# (app.slice.d was a link from 2026-11-19 to 11-23, so its limits never loaded).
SYSTEMD_USER_DIR="$HOME/.config/systemd/user"
for dropin_dir in niri.service.d swaync.service.d app.slice.d tmux-spawn-.scope.d; do
    if [ -L "$SYSTEMD_USER_DIR/$dropin_dir" ]; then
        rm "$SYSTEMD_USER_DIR/$dropin_dir"
        log_warn "~/.config/systemd/user/$dropin_dir was a folder link (systemd skips it); now a real folder."
    fi
    mkdir -p "$SYSTEMD_USER_DIR/$dropin_dir"
done

# ── Memory: no mass kills by systemd-oomd ────────────────────
# Ubuntu makes oomd watch memory pressure on the whole login. Past its limit it
# killed nearly every app and service, dbus too, which ended the session
# (2026-11-05, three times). Memory limits replace it: niri/ sets them on each
# tmux pane and on app.slice, so the kernel kills one process and the desktop
# stays. This runs before stow: if sudo fails, niri keeps its current settings.
OOMD_DEFAULTS=/usr/lib/systemd/system/user@.service.d/10-oomd-user-service-defaults.conf
OOMD_OVERRIDE_FILE=/etc/systemd/system/user@.service.d/90-no-oomd-pressure.conf
OOMD_OVERRIDE=$'[Service]\nManagedOOMMemoryPressure=auto'
if [ -f "$OOMD_DEFAULTS" ] && [ "$(cat "$OOMD_OVERRIDE_FILE" 2>/dev/null)" != "$OOMD_OVERRIDE" ]; then
    sudo mkdir -p "$(dirname "$OOMD_OVERRIDE_FILE")"
    echo "$OOMD_OVERRIDE" | sudo tee "$OOMD_OVERRIDE_FILE" >/dev/null
    sudo systemctl daemon-reload
    log_ok "systemd-oomd no longer watches memory pressure on the login."
fi

# Without oomd, the kernel's MGLRU guards against thrashing (the desktop
# freezing while RAM is full): pages used in the last 1000 ms are never
# evicted, so the kernel kills one process early instead. 1000 is the value
# the kernel docs give (admin-guide/mm/multigen_lru). Set at every boot.
MIN_TTL_RULE_FILE=/etc/tmpfiles.d/mglru-min-ttl.conf
MIN_TTL_RULE='w /sys/kernel/mm/lru_gen/min_ttl_ms - - - - 1000'
if [ -f /sys/kernel/mm/lru_gen/min_ttl_ms ] && [ "$(cat "$MIN_TTL_RULE_FILE" 2>/dev/null)" != "$MIN_TTL_RULE" ]; then
    echo "$MIN_TTL_RULE" | sudo tee "$MIN_TTL_RULE_FILE" >/dev/null
    sudo systemd-tmpfiles --create "$MIN_TTL_RULE_FILE"
    log_ok "Kernel thrashing guard on (lru_gen min_ttl_ms=1000)."
fi

# A real (non-symlink) ~/.vimrc makes stow refuse the vim package; keep it
# as a backup instead.
if [ -f "$HOME/.vimrc" ] && [ ! -L "$HOME/.vimrc" ]; then
    mv "$HOME/.vimrc" "$HOME/.vimrc.bak.$(date +%s)"
    log_warn "Existing ~/.vimrc moved to ~/.vimrc.bak.*"
fi

# A new machine ships its own ~/.bashrc (and maybe aliases/functions), which
# makes stow refuse the bash package; keep them as backups instead.
for f in .bashrc .aliases .bash_functions; do
    if [ -f "$HOME/$f" ] && [ ! -L "$HOME/$f" ]; then
        mv "$HOME/$f" "$HOME/$f.bak.$(date +%s)"
        log_warn "Existing ~/$f moved to ~/$f.bak.*"
    fi
done

# A real ~/.gitconfig holds this machine's name and email: it becomes
# ~/.gitconfig.local (included by git/.gitconfig) so nothing is lost.
if [ -f "$HOME/.gitconfig" ] && [ ! -L "$HOME/.gitconfig" ]; then
    if [ ! -e "$HOME/.gitconfig.local" ]; then
        mv "$HOME/.gitconfig" "$HOME/.gitconfig.local"
        log_warn "Existing ~/.gitconfig moved to ~/.gitconfig.local (name, email kept)."
    else
        mv "$HOME/.gitconfig" "$HOME/.gitconfig.bak.$(date +%s)"
        log_warn "Existing ~/.gitconfig moved to ~/.gitconfig.bak.*"
    fi
fi
if [ -f "$HOME/.config/git/ignore" ] && [ ! -L "$HOME/.config/git/ignore" ]; then
    mv "$HOME/.config/git/ignore" "$HOME/.config/git/ignore.bak.$(date +%s)"
    log_warn "Existing ~/.config/git/ignore moved to ~/.config/git/ignore.bak.*"
fi

# Thunar writes its own uca.xml (right-click actions) on first start, which makes
# stow refuse the thunar package; keep it as a backup instead.
if [ -f "$HOME/.config/Thunar/uca.xml" ] && [ ! -L "$HOME/.config/Thunar/uca.xml" ]; then
    mv "$HOME/.config/Thunar/uca.xml" "$HOME/.config/Thunar/uca.xml.bak.$(date +%s)"
    log_warn "Existing ~/.config/Thunar/uca.xml moved to ~/.config/Thunar/uca.xml.bak.*"
fi

# niri writes a default ~/.config/niri on first start, which makes stow refuse
# the niri package; keep it as a backup instead.
if [ -d "$HOME/.config/niri" ] && [ ! -L "$HOME/.config/niri" ]; then
    mv "$HOME/.config/niri" "$HOME/.config/niri.bak.$(date +%s)"
    log_warn "Existing ~/.config/niri moved to ~/.config/niri.bak.*"
fi

for pkg in "${STOW_PKGS[@]}"; do
    if [ -d "$DOTFILES_DIR/$pkg" ]; then
        log_info "Stowing $pkg..."
        stow -R -t "$HOME" "$pkg" && log_ok "$pkg stowed." || log_warn "$pkg had conflicts — check manually."
    else
        log_warn "Package '$pkg' directory not found, skipping."
    fi
done

# ── niri: mask Ubuntu's waybar.service ───────────────────────
# It crash-loops under GNOME/X11 and gives niri a second bar; niri's
# scripts/shell starts waybar itself. A /dev/null link is what
# `systemctl --user mask` makes, and it needs no running user session.
if [ -f /usr/lib/systemd/user/waybar.service ]; then
    mkdir -p "$HOME/.config/systemd/user"
    ln -sfn /dev/null "$HOME/.config/systemd/user/waybar.service"
    log_ok "waybar.service masked (niri starts waybar itself)."
fi

# ── kanata: Caps Lock tap = Esc, hold = Ctrl (kanata/) ───────
# One-time root setup so kanata can run as a user service: a system group owns
# /dev/uinput (udevd ignores non-system groups), the module loads at boot, and
# the user can read keyboards (input) and write the virtual one (uinput).
# Each step runs sudo only when something is missing, so re-runs ask nothing.
KANATA_BIN="$HOME/.cargo/bin/kanata"
UINPUT_RULE='KERNEL=="uinput", MODE="0660", GROUP="uinput", OPTIONS+="static_node=uinput"'
if [ -x "$KANATA_BIN" ]; then
    getent group uinput >/dev/null || sudo groupadd --system uinput
    if [ "$(cat /etc/udev/rules.d/99-uinput.rules 2>/dev/null)" != "$UINPUT_RULE" ]; then
        echo "$UINPUT_RULE" | sudo tee /etc/udev/rules.d/99-uinput.rules >/dev/null
        sudo udevadm control --reload-rules
        sudo udevadm trigger --name-match=uinput
    fi
    if [ "$(cat /etc/modules-load.d/uinput.conf 2>/dev/null)" != "uinput" ]; then
        echo uinput | sudo tee /etc/modules-load.d/uinput.conf >/dev/null
        sudo modprobe uinput
    fi
    for group in input uinput; do
        [[ " $(id -nG "$USER") " == *" $group "* ]] || sudo usermod -aG "$group" "$USER"
    done
    # What `systemctl --user enable` makes; needs no running user session.
    mkdir -p "$HOME/.config/systemd/user/default.target.wants"
    ln -sfn ../kanata.service "$HOME/.config/systemd/user/default.target.wants/kanata.service"
    # Start now only if this login already has the groups; else at next login.
    if [[ " $(id -nG) " == *" input "* && " $(id -nG) " == *" uinput "* ]]; then
        systemctl --user daemon-reload 2>/dev/null &&
            systemctl --user start kanata 2>/dev/null &&
            log_ok "kanata running (Caps: tap Esc, hold Ctrl)." ||
            log_warn "kanata did not start — see: journalctl --user -u kanata"
    else
        log_warn "kanata enabled; log out and back in once so the input/uinput groups apply."
    fi
fi

# ── This repo's pre-commit hook (secret check, .githooks/) ────
git -C "$DOTFILES_DIR" config core.hooksPath .githooks && log_ok "Secret check before commit enabled."

# ── Color profile ────────────────────────────────────────────
# kitty, alacritty, tmux and Neovim read the active profile of the `theme`
# package; pick the default on a new machine, keep the user's choice after.
if [ ! -e "${XDG_STATE_HOME:-$HOME/.local/state}/theme/current" ] && [ -x "$HOME/.local/bin/theme" ]; then
    "$HOME/.local/bin/theme" ubuntu >/dev/null && log_ok "Color profile set to ubuntu (switch with: theme <name>)."
fi

# ── Xresources (single file, not a dir) ──────────────────────
if [ -d "$DOTFILES_DIR/Xresources" ]; then
    log_info "Stowing Xresources..."
    stow -R -t "$HOME" Xresources && log_ok "Xresources stowed."
fi

# ── Claude Personal profile (same files as ~/.claude) ────────
# The same claude/.claude tree is stowed into the second config folder, so
# both accounts get the same settings, rules, skills and output styles.
# Links made by hand or by an older bootstrap block stow: remove them first.
CLAUDE_PERSONAL_DIR="$HOME/.claude-personal"
find "$CLAUDE_PERSONAL_DIR" -maxdepth 2 -type l -lname "$DOTFILES_DIR/*" -delete
stow -R -d "$DOTFILES_DIR/claude" -t "$CLAUDE_PERSONAL_DIR" .claude &&
    log_ok "claude stowed into ~/.claude-personal." || log_warn "claude (personal) had conflicts — check manually."

# Skills cloned by 02_tools.sh (not plugins), linked into both accounts.
ARCHIFY_SKILL="$HOME/.local/share/claude-skills/archify/archify"
if [ -d "$ARCHIFY_SKILL" ]; then
    for dir in "$HOME/.claude" "$CLAUDE_PERSONAL_DIR"; do
        ln -sfn "$ARCHIFY_SKILL" "$dir/skills/archify"
    done
fi

# ── Vim plugins ──────────────────────────────────────────────
# Install every plugin in .vimrc now, so the first `vim` launch has no
# missing-plugin errors (vim-plug itself is fetched by .vimrc).
if command -v vim >/dev/null && [ -L "$HOME/.vimrc" ]; then
    log_info "Installing Vim plugins..."
    vim -Nu "$HOME/.vimrc" -es -c 'PlugInstall --sync' -c 'qa!' </dev/null >/dev/null 2>&1 &&
        log_ok "Vim plugins installed." || log_warn "PlugInstall failed — run :PlugInstall inside vim."
fi

log_ok "Stow complete."
