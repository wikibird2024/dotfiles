# ============================================================================
# UNIVERSAL • FAST • IDEMPOTENT BASH CONFIG (FIXED)
# ============================================================================

# 1. INTERACTIVE ONLY (MUST FIRST)
[[ $- != *i* ]] && return

# 2. CORE SHELL OPTIONS & HISTORY
shopt -s checkwinsize autocd cmdhist histappend

HISTCONTROL=ignoreboth:erasedups
HISTSIZE=5000
HISTFILESIZE=10000

# PROMPT_COMMAND SAFE
__history_append_cmd="history -a"
case "$PROMPT_COMMAND" in
*"$__history_append_cmd"*) ;;
*) PROMPT_COMMAND="${__history_append_cmd}${PROMPT_COMMAND:+; $PROMPT_COMMAND}" ;;
esac

# Mouse reporting off at every prompt. A program that dies without cleaning up
# (nvim crash, dropped ssh) leaves it on, and then every scroll or mouse move
# prints codes like "65;49;30M" at the prompt. The shell never uses the mouse.
__mouse_reporting_off='printf "\e[?1000l\e[?1002l\e[?1003l\e[?1006l\e[?1015l"'
case "$PROMPT_COMMAND" in
*"$__mouse_reporting_off"*) ;;
*) PROMPT_COMMAND="${__mouse_reporting_off}; ${PROMPT_COMMAND}" ;;
esac

# 3. PATH MANAGEMENT
path_prepend() {
    case ":$PATH:" in
    *":$1:"*) ;;
    *) [ -d "$1" ] && PATH="$1:$PATH" ;;
    esac
}

path_prepend "$HOME/.cargo/bin"
path_prepend "$HOME/.local/bin"
path_prepend "$HOME/bin"
path_prepend "/mnt/storage/texlive/2026/bin/x86_64-linux" # TeX Live on the data HDD (root disk is small)
path_prepend "$HOME/.dotnet"       # .NET SDK installed by dotnet-install.sh
path_prepend "$HOME/.dotnet/tools" # dotnet tools (dotnet tool install -g)
export PATH
[ -d "$HOME/.dotnet" ] && export DOTNET_ROOT="$HOME/.dotnet"

# 4. ENVIRONMENT
export EDITOR=nvim
export VISUAL=$EDITOR

if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS=$ID
fi

# Wayland (safe)
if [[ "$XDG_SESSION_TYPE" == "wayland" ]]; then
    export MOZ_ENABLE_WAYLAND=1
    export QT_QPA_PLATFORM=wayland
    export SDL_VIDEODRIVER=wayland
    # Claude Code pastes images with xclip first; on niri the xwayland-satellite
    # bridge hands it an empty PNG (exit 0), so wl-paste never runs. No DISPLAY = xclip fails.
    alias claude='env -u DISPLAY claude'
fi

# 5. COMPLETION
if ! shopt -oq posix; then
    for f in /usr/share/bash-completion/bash_completion /etc/bash_completion; do
        [[ -f $f ]] && . "$f" && break
    done
fi

# 6. TOOLING
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init bash)"
# worktrunk: lets `wt switch` change this shell's folder
command -v wt >/dev/null 2>&1 && eval "$(wt config shell init bash)"

# 7. NVM (SAFE LAZY)
export NVM_DIR="$HOME/.nvm"
nvm() {
    unset -f nvm node npm npx
    if [ -s "$NVM_DIR/nvm.sh" ]; then
        . "$NVM_DIR/nvm.sh"
        command nvm "$@"
    else
        echo "nvm not installed" >&2
        return 1
    fi
}

# 8. RUST & FZF
[[ -s "$HOME/.cargo/env" ]] && . "$HOME/.cargo/env"

fzf_paths=(
    "/usr/share/fzf/key-bindings.bash"
    "/usr/share/doc/fzf/examples/key-bindings.bash"
    "$HOME/.fzf.bash"
)
for f in "${fzf_paths[@]}"; do
    [ -f "$f" ] && . "$f" && break
done

# Ctrl+T (insert paths) and Alt+C (cd) list with fd: faster, shows dotfiles,
# skips .git and what .gitignore lists
if command -v fd >/dev/null 2>&1; then
    export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
    export FZF_CTRL_T_COMMAND=$FZF_DEFAULT_COMMAND
    export FZF_ALT_C_COMMAND='fd --type d --hidden --exclude .git'
fi

# 9. ALIASES
[[ -f ~/.aliases ]] && . ~/.aliases

case "$OS" in
arch) alias pacs='sudo pacman -S' ;;
linuxmint | ubuntu | debian) alias apts='sudo apt install' ;;
esac

if command -v dircolors >/dev/null 2>&1; then
    eval "$(dircolors -b ~/.dircolors 2>/dev/null || dircolors -b)"
    alias ls='ls --color=auto'
fi

# 10. MODULAR EXTENSIONS
[[ -f ~/.bash_functions ]] && . ~/.bash_functions
[[ -f ~/.bash_local ]] && . ~/.bash_local

# 11. STARSHIP (MUST BE LAST)
if command -v starship >/dev/null 2>&1; then
    eval "$(starship init bash)"
fi

# 12 NAVI

[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion" # This loads nvm bash_completion

eval "$(navi widget bash)"

[ -f ~/.fzf.bash ] && source ~/.fzf.bash

# export GEMINI_MODEL="gemini-2.5-flash"
export STM32_PRG_PATH=/mnt/storage/STM32cube/bin

# ~/.bashrc  (safe to push to github)
if [ -f ~/.secrets ]; then
  source ~/.secrets
fi


# -------------------------------------------------------------
# 1. Always prefer Ninja over Make
export CMAKE_GENERATOR="Ninja"

# 2. Always export compile_commands.json for clangd/LSP
export CMAKE_EXPORT_COMPILE_COMMANDS="ON"

# 3. Build jobs fit in one tmux pane's memory limit (6G slow, 8G kill; see
#    niri/.config/systemd/user/tmux-spawn-.scope.d). About 1.5 GB per job.
#    cargo and ninja run 16 jobs by default (one per core), which fills the RAM;
#    plain make runs 1, so it is left alone.
#    More speed for one build: CARGO_BUILD_JOBS=8 cargo build (the pane limit still holds).
#    `cmake --build` reads CMAKE_BUILD_PARALLEL_LEVEL; plain `ninja` does not (use -j4).
export CARGO_BUILD_JOBS=4
export CMAKE_BUILD_PARALLEL_LEVEL=4


# Flutter + Android SDK (kept on /mnt/storage, home disk is small)
export FLUTTER_SDK_ROOT=/mnt/storage/HaoTran/sdk
export ANDROID_HOME=$FLUTTER_SDK_ROOT/android
export PUB_CACHE=$FLUTTER_SDK_ROOT/pub-cache
export GRADLE_USER_HOME=$FLUTTER_SDK_ROOT/gradle
export PATH="$FLUTTER_SDK_ROOT/flutter/bin:$PUB_CACHE/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"
