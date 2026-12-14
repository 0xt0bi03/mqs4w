#!/usr/bin/env bash
# mqs4w installer
# ==============
# Installs this cloned repo on an Arch/Hyprland system:
#
#   1. Shell      Quickshell config (shell.qml + every dependent .qml)
#                 -> ~/.config/quickshell/mqs4w/
#   2. Hyprland   Fragment (binds/general/animations) -> ~/.config/hypr/mqs4w/
#                 and the main ~/.config/hypr/hyprland.lua is edited to
#                 autostart the shell and require the fragment.
#   3. Apps       kitty (conf replaced), fastfetch (conf replaced),
#                 VS Code (+ Gruvbox theme extension), Neovim/LazyVim
#                 (whole ~/.config/nvim tree replaced).
#
# The copies in this repo hardcode the author's clone path
# (/home/tharunn/Projects/mqs4w/...). Because of that, paths are rewritten
# to the real install locations while copying, so the repo can be cloned
# anywhere, by anyone.
#
# Everything replaced is backed up first to:
#   ~/.local/share/mqs4w/backups/<timestamp>/
#
# Usage:
#   ./install.sh [--yes] [--no-packages]
#
#   --yes            never prompt (e.g. pacman --noconfirm)
#   --no-packages    skip package installation (configs only)

set -euo pipefail

# --------------------------------------------------------------------------
# Locations
# --------------------------------------------------------------------------

REPO_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

QS_SRC="$REPO_DIR/quickshell"
QS_DIR="$HOME/.config/quickshell/mqs4w"

HYPR_SRC="$REPO_DIR/hypr"
HYPR_DIR="$HOME/.config/hypr/mqs4w"
MAIN_HYPR="$HOME/.config/hypr/hyprland.lua"

LEGACY_PREFIX="/home/tharunn/Projects/mqs4w"   # hardcoded in the repo files

BACKUP_DIR="$HOME/.local/share/mqs4w/backups/$(date +%Y%m%d-%H%M%S)"

ASSUME_YES=0
SKIP_PACKAGES=0

# --------------------------------------------------------------------------
# Helpers
# --------------------------------------------------------------------------

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33mWARN:\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31mERROR:\033[0m %s\n' "$*" >&2; exit 1; }

confirm() {
    local prompt=$1
    if [[ $ASSUME_YES -eq 1 || ! -t 0 ]]; then
        return 0
    fi
    local answer
    read -r -p "$prompt [y/N] " answer || answer=""
    [[ $answer == [yY]* ]]
}

# Copy $1 into the timestamped backup dir (preserving its path under $HOME).
backup() {
    local src=$1
    [[ -e $src ]] || return 0
    local rel=${src#"$HOME"/}
    local dest="$BACKUP_DIR/$rel"
    mkdir -p "$(dirname -- "$dest")"
    cp -a "$src" "$dest"
    log "backup: $src -> $dest"
}

# Replace every legacy absolute path inside the text files under $1 with the
# real install locations.
rewrite_paths() {
    local dir=$1
    local file
    while IFS= read -r file; do
        sed -i \
            -e "s|$LEGACY_PREFIX/quickshell|$QS_DIR|g" \
            -e "s|$LEGACY_PREFIX/hypr|$HYPR_DIR|g" \
            -e "s|$LEGACY_PREFIX|$REPO_DIR|g" \
            "$file"
    done < <(grep -rlI "$LEGACY_PREFIX" "$dir" 2>/dev/null || true)
}

usage() {
    sed -n '2,30p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

# --------------------------------------------------------------------------
# Arguments
# --------------------------------------------------------------------------

while [[ $# -gt 0 ]]; do
    case $1 in
        -y|--yes)         ASSUME_YES=1 ;;
        --no-packages)    SKIP_PACKAGES=1 ;;
        -h|--help)        usage; exit 0 ;;
        *)                die "unknown argument: $1 (try --help)" ;;
    esac
    shift
done

[[ -d $QS_SRC ]]  || die "quickshell/ not found under $REPO_DIR"
[[ -d $HYPR_SRC ]] || die "hypr/ not found under $REPO_DIR"

if [[ ${EUID:-$(id -u)} -eq 0 ]]; then
    warn "running as root: configs would be installed under /root. Re-run as your normal user."
fi

# --------------------------------------------------------------------------
# 3 (packages first). Apps + everything the shell depends on at runtime.
# --------------------------------------------------------------------------

install_packages() {
    command -v pacman >/dev/null 2>&1 \
        || die "pacman not found: this installer targets Arch-based systems."

    local pkgs=(
        quickshell              # the shell itself (1.)
        awww                    # wallpaper daemon (lockscreen/wall switcher)
        brightnessctl           # brightness pill
        power-profiles-daemon   # battery profile menu
        kitty                   # 3.a
        fastfetch               # 3.b
        neovim                  # 3.d
        code                    # 3.c (VS Code)
        python-gobject gtk3     # wall_switcher/folder_picker.py
        git                     # LazyVim fallback (3.d)
    )

    log "installing packages: ${pkgs[*]}"
    if [[ $ASSUME_YES -eq 1 ]]; then
        sudo pacman -Sy --needed --noconfirm "${pkgs[@]}"
    else
        sudo pacman -Sy --needed "${pkgs[@]}"
    fi

    # 3.c - Gruvbox theme for VS Code.
    if command -v code >/dev/null 2>&1; then
        log "installing VS Code Gruvbox theme (jdinhlife.gruvbox)"
        code --install-extension jdinhlife.gruvbox --force \
            || warn "could not install jdinhlife.gruvbox (no network? install it manually later)"
    else
        warn "code not found after package install; skipping Gruvbox theme extension"
    fi
}

# --------------------------------------------------------------------------
# 1. Shell: shell.qml + all dependent .qml files -> ~/.config/quickshell/mqs4w
# --------------------------------------------------------------------------

install_shell() {
    log "installing Quickshell config -> $QS_DIR"
    backup "$QS_DIR"
    rm -rf "$QS_DIR"
    mkdir -p "$QS_DIR"
    cp -a "$QS_SRC/." "$QS_DIR/"
    rewrite_paths "$QS_DIR"

    [[ -f $QS_DIR/shell.qml ]] || die "install failed: $QS_DIR/shell.qml missing"
}

# --------------------------------------------------------------------------
# 2. Hyprland: fragment -> ~/.config/hypr/mqs4w + edit the main config.
# --------------------------------------------------------------------------

install_hypr_fragment() {
    log "installing Hyprland fragment -> $HYPR_DIR"
    backup "$HYPR_DIR"
    rm -rf "$HYPR_DIR"
    mkdir -p "$HYPR_DIR"
    cp -a "$HYPR_SRC/." "$HYPR_DIR/"
    rewrite_paths "$HYPR_DIR"
}

# Make sure the main config autostarts awww + qs (pointing at $QS_DIR) and
# requires the fragment. Idempotent: safe to re-run.
hook_into_main_config() {
    mkdir -p "$(dirname -- "$MAIN_HYPR")"

    if [[ ! -f $MAIN_HYPR ]]; then
        warn "$MAIN_HYPR not found; creating a minimal one (add your own settings to it)"
        cat > "$MAIN_HYPR" <<EOF
-- mqs4w Hyprland config (generated by install.sh)
hl.on("hyprland.start", function ()
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd("qs -p $QS_DIR")
end)

require("$HYPR_DIR/hyprland.lua")
EOF
        return 0
    fi

    backup "$MAIN_HYPR"

    # Migrate pre-existing entries that still use the author's clone path.
    sed -i \
        -e "s|$LEGACY_PREFIX/quickshell|$QS_DIR|g" \
        -e "s|$LEGACY_PREFIX/hypr|$HYPR_DIR|g" \
        "$MAIN_HYPR"

    # Fix a bare autostart `qs` (would look for ~/.config/quickshell/shell.qml).
    sed -i 's|hl\.exec_cmd("qs")|hl.exec_cmd("qs -p '"$QS_DIR"'")|g' "$MAIN_HYPR"
    sed -i "s|hl\.exec_cmd('qs')|hl.exec_cmd(\"qs -p $QS_DIR\")|g" "$MAIN_HYPR"

    # Autostart, if the qs line is still missing entirely.
    if ! grep -q "qs -p $QS_DIR" "$MAIN_HYPR"; then
        log "adding autostart (awww-daemon + qs) to $MAIN_HYPR"
        cat >> "$MAIN_HYPR" <<EOF

-- mqs4w autostart
hl.on("hyprland.start", function ()
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd("qs -p $QS_DIR")
end)
EOF
    fi

    # Require the fragment, if not already present.
    if ! grep -q "require(\"$HYPR_DIR/hyprland.lua\")" "$MAIN_HYPR"; then
        log "adding require of the mqs4w fragment to $MAIN_HYPR"
        cat >> "$MAIN_HYPR" <<EOF

-- mqs4w
require("$HYPR_DIR/hyprland.lua")
EOF
    fi
}

# --------------------------------------------------------------------------
# 3.a Kitty: replace the conf with the repo's.
# --------------------------------------------------------------------------

install_kitty() {
    local src="$REPO_DIR/kitty/kitty.conf"
    local dst="$HOME/.config/kitty/kitty.conf"
    [[ -f $src ]] || { warn "kitty/kitty.conf missing in repo; skipping"; return 0; }

    log "installing kitty.conf -> $dst"
    backup "$dst"
    mkdir -p "$(dirname -- "$dst")"
    cp -a "$src" "$dst"
}

# --------------------------------------------------------------------------
# 3.b Fastfetch: replace the whole config dir with the repo's.
# --------------------------------------------------------------------------

install_fastfetch() {
    local src="$REPO_DIR/fastfetch"
    local dst="$HOME/.config/fastfetch"
    if [[ ! -f $src/config.jsonc ]]; then
        warn "fastfetch/config.jsonc missing in repo; skipping"
        return 0
    fi

    log "installing fastfetch config -> $dst"
    backup "$dst"
    rm -rf "$dst"
    mkdir -p "$dst"
    cp -a "$src/." "$dst/"
}

# --------------------------------------------------------------------------
# 3.d Neovim/LazyVim: replace the whole ~/.config/nvim tree with the repo's.
# Falls back to a fresh LazyVim starter clone if the repo tree is empty.
# --------------------------------------------------------------------------

install_neovim() {
    local src="$REPO_DIR/nvim"
    local dst="$HOME/.config/nvim"

    log "installing Neovim (LazyVim) config -> $dst"
    backup "$dst"
    rm -rf "$dst"
    mkdir -p "$dst"

    if [[ -f $src/init.lua ]]; then
        cp -a "$src/." "$dst/"
        rm -rf "$dst/.git"
    else
        warn "no nvim/init.lua in repo; cloning the LazyVim starter instead"
        command -v git >/dev/null 2>&1 || die "git not found and repo nvim/ is empty"
        local tmp
        tmp=$(mktemp -d)
        git clone --depth 1 https://github.com/LazyVim/starter "$tmp/starter"
        cp -a "$tmp/starter/." "$dst/"
        rm -rf "$dst/.git" "$tmp"
    fi
}

# --------------------------------------------------------------------------
# Main
# --------------------------------------------------------------------------

log "mqs4w installer"
log "repo:  $REPO_DIR"
log "shell: $QS_DIR"
log "hypr:  $HYPR_DIR (fragment), $MAIN_HYPR (main)"

confirm "Install mqs4w from $REPO_DIR?" || { log "aborted"; exit 0; }

if [[ $SKIP_PACKAGES -eq 1 ]]; then
    log "skipping package installation (--no-packages)"
else
    install_packages
fi

install_shell
install_hypr_fragment
hook_into_main_config
install_kitty
install_fastfetch
install_neovim

log "done."
log "backups (if any): $BACKUP_DIR"
log "next steps:"
log "  1. reload Hyprland config:  hyprctl reload"
log "  2. (re)start the shell:     qs -p $QS_DIR"
log "  3. log out and back in for the autostart to take over"
