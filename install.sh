#!/usr/bin/env bash
# mqs4w installer
# ==============
# Installs this cloned repo on an Arch/Hyprland system:
#
#   1. Shell      Quickshell config (shell.qml + every dependent .qml)
#                 -> ~/.config/quickshell/mqs4w/, battery notification
#                 component -> ~/.config/quickshell/notifications/
#   1.b Dunst     themed dunstrc -> ~/.config/dunst/dunstrc
#   2. Hyprland   Fragment (binds/general/animations) -> ~/.config/hypr/mqs4w/
#                 and the main ~/.config/hypr/hyprland.lua is edited to
#                 autostart the shell and require the fragment.
#   3. Apps       kitty (conf replaced), fastfetch (conf replaced),
#                 VS Code (+ Gruvbox theme extension), Neovim/LazyVim
#                 (whole ~/.config/nvim tree replaced), and the repo's
#                 default wallpaper -> ~/Pictures/Wallpapers/ (created
#                 if missing; applied via awww when the daemon runs).
#   4. Shell      fish (new default shell) + Oh My Posh with the custom
#                 theme from ohmyposh/theme.omp.json, wired into fish's
#                 config.fish.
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
NOTIF_SRC="$REPO_DIR/notifications"
NOTIF_DIR="$HOME/.config/quickshell/notifications"

DUNST_SRC="$REPO_DIR/dunst/dunstrc"
DUNST_DST="$HOME/.config/dunst/dunstrc"

HYPR_SRC="$REPO_DIR/hypr"
HYPR_DIR="$HOME/.config/hypr/mqs4w"
MAIN_HYPR="$HOME/.config/hypr/hyprland.lua"

FISH_SRC="$REPO_DIR/fish"
FISH_DIR="$HOME/.config/fish"
POSH_THEME_SRC="$REPO_DIR/ohmyposh/theme.omp.json"
POSH_THEME_DIR="$HOME/.config/ohmyposh"
POSH_BIN_DIR="$HOME/.local/bin"

WP_SRC="$REPO_DIR/wallpapers"
WP_DIR="$HOME/Pictures/Wallpapers"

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
    awk 'NR>=2 && /^set -euo/{exit} NR>=2{print}' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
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
# Packages first: the apps below (incl. quickshell + oh-my-posh) are installed
# before any quickshell files are copied, plus everything the shell and the
# other configs depend on at runtime.
# --------------------------------------------------------------------------

install_packages() {
    command -v pacman >/dev/null 2>&1 \
        || die "pacman not found: this installer targets Arch-based systems."

    # These apps are installed first, before any quickshell files are copied
    # (oh-my-posh follows in install_oh_my_posh, still before install_shell).
    local pkgs=(
        git                     # clone/tooling + LazyVim fallback (3.d)
        curl                    # oh-my-posh installer download (4.)
        quickshell              # the shell itself (1.)
        awww                    # wallpaper daemon (lockscreen/wall switcher)
        fastfetch               # 3.b
        btop                    # system monitor
        fish                    # 4. default shell
        brightnessctl           # brightness pill
        power-profiles-daemon   # battery profile menu
        kitty                   # 3.a
        neovim                  # 3.d
        code                    # 3.c (VS Code)
        eza                     # fish config.fish aliases ls -> eza
        grim slurp              # screenshot capture + selection
        dunst                   # desktop notifications
        python-gobject gtk3     # wall_switcher/folder_picker.py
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
# 1.b Dunst + its Quickshell notification component:
#     dunst/dunstrc            -> ~/.config/dunst/dunstrc
#     notifications/notification.qml -> ~/.config/quickshell/notifications/
# --------------------------------------------------------------------------

install_dunst() {
    if [[ -f $DUNST_SRC ]]; then
        log "installing dunst config -> $DUNST_DST"
        backup "$DUNST_DST"
        mkdir -p "$(dirname -- "$DUNST_DST")"
        cp -a "$DUNST_SRC" "$DUNST_DST"

        if command -v dunstctl >/dev/null 2>&1 && pgrep -x dunst >/dev/null 2>&1; then
            dunstctl reload >/dev/null 2>&1 \
                || warn "dunst is running; restart it to apply the new config"
        fi
    else
        warn "dunst/dunstrc missing in repo; skipping dunst config"
    fi

    # Battery notification component (loaded by shell.qml via ../notifications).
    if [[ -d $NOTIF_SRC ]]; then
        log "installing notifications -> $NOTIF_DIR"
        backup "$NOTIF_DIR"
        rm -rf "$NOTIF_DIR"
        mkdir -p "$NOTIF_DIR"
        cp -a "$NOTIF_SRC/." "$NOTIF_DIR/"
        rewrite_paths "$NOTIF_DIR"
    else
        warn "notifications/ missing in repo; skipping battery notifications"
    fi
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
    hl.exec_cmd("dunst")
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
        log "adding autostart (awww-daemon + dunst + qs) to $MAIN_HYPR"
        cat >> "$MAIN_HYPR" <<EOF

-- mqs4w autostart
hl.on("hyprland.start", function ()
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd("dunst")
    hl.exec_cmd("qs -p $QS_DIR")
end)
EOF
    fi

    # The repo fragment (hypr/binds.lua) owns SUPER + Q/W/F/B/E. Comment out
    # any matching binds in the main config so the actions do not run twice.
    sed -i -E \
        '/^[[:space:]]*(local [A-Za-z_][A-Za-z0-9_]* = )?hl\.bind\(.*" \+ [WQFBE]"/ s|^|-- disabled by mqs4w (bound in hypr/binds.lua): |' \
        "$MAIN_HYPR"

    # Dunst autostart, if it is not already part of the autostart block.
    if ! grep -q 'hl.exec_cmd("dunst")' "$MAIN_HYPR"; then
        log "adding dunst autostart to $MAIN_HYPR"
        cat >> "$MAIN_HYPR" <<'EOF'

-- mqs4w notification daemon
hl.on("hyprland.start", function ()
    hl.exec_cmd("dunst")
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
# 3.e Wallpapers: copy the repo's default wallpaper(s) into
# ~/Pictures/Wallpapers (creating it if needed) and apply the first one
# with awww when the daemon is already running.
# --------------------------------------------------------------------------

install_wallpapers() {
    if [[ ! -d $WP_SRC ]] || [[ -z $(find "$WP_SRC" -maxdepth 1 -type f | head -1) ]]; then
        warn "no default wallpaper in $WP_SRC; skipping"
        return 0
    fi

    log "installing default wallpaper(s) -> $WP_DIR"
    mkdir -p "$WP_DIR"

    local copied=() file name
    while IFS= read -r file; do
        name=$(basename -- "$file")
        backup "$WP_DIR/$name"    # keep any same-name file already there
        cp -a "$file" "$WP_DIR/$name"
        copied+=("$WP_DIR/$name")
        log "wallpaper: $WP_DIR/$name"
    done < <(find "$WP_SRC" -maxdepth 1 -type f | sort)

    local default_wp=${copied[0]}
    if command -v awww >/dev/null 2>&1 && awww query >/dev/null 2>&1; then
        if confirm "Set $default_wp as the current wallpaper (awww)?"; then
            if awww img "$default_wp"; then
                log "wallpaper set: $default_wp"
            else
                warn "failed to set wallpaper via awww (is awww-daemon running?)"
            fi
        fi
    else
        log "awww daemon not running; $default_wp is in place for the wallpaper switcher"
    fi
}

# --------------------------------------------------------------------------
# 4. Oh My Posh binary (part of the pre-install app step, before the
# quickshell files). Not in the official repos, so use the official
# installer script into ~/.local/bin (skipped if already present).
# Requires curl, which install_packages installs first.
# --------------------------------------------------------------------------

install_oh_my_posh() {
    if command -v oh-my-posh >/dev/null 2>&1 || [[ -x $POSH_BIN_DIR/oh-my-posh ]]; then
        log "oh-my-posh already installed; skipping"
        return 0
    fi

    confirm "Install Oh My Posh into $POSH_BIN_DIR via the official installer?" || {
        warn "skipping oh-my-posh binary (theme/config will still be installed)"
        return 0
    }

    log "installing Oh My Posh -> $POSH_BIN_DIR/oh-my-posh"
    mkdir -p "$POSH_BIN_DIR"
    if curl -fsSL https://ohmyposh.dev/install.sh | bash -s -- -d "$POSH_BIN_DIR"; then
        log "oh-my-posh installed: $(~/.local/bin/oh-my-posh version 2>/dev/null || echo unknown version)"
    else
        warn "oh-my-posh installer failed (offline?). Install manually later:"
        warn "  curl -s https://ohmyposh.dev/install.sh | bash -s -- -d ~/.local/bin"
        warn "  # or from the AUR: yay -S oh-my-posh-bin"
    fi
}

# --------------------------------------------------------------------------
# 4. Fish config + the custom Oh My Posh theme.
#    config.fish  -> ~/.config/fish/config.fish (+ functions/)
#    theme.omp.json -> ~/.config/ohmyposh/theme.omp.json
# --------------------------------------------------------------------------

install_fish_and_posh() {
    # Oh My Posh theme.
    if [[ -f $POSH_THEME_SRC ]]; then
        log "installing Oh My Posh theme -> $POSH_THEME_DIR/theme.omp.json"
        backup "$POSH_THEME_DIR/theme.omp.json"
        mkdir -p "$POSH_THEME_DIR"
        cp -a "$POSH_THEME_SRC" "$POSH_THEME_DIR/theme.omp.json"
    else
        warn "ohmyposh/theme.omp.json missing in repo; skipping theme install"
    fi

    # Fish config.
    log "installing fish config -> $FISH_DIR/config.fish"
    backup "$FISH_DIR/config.fish"
    backup "$FISH_DIR/functions"
    mkdir -p "$FISH_DIR/functions"

    if [[ -f $FISH_SRC/config.fish ]]; then
        cp -a "$FISH_SRC/config.fish" "$FISH_DIR/config.fish"
        if [[ -d $FISH_SRC/functions ]]; then
            cp -a "$FISH_SRC/functions/." "$FISH_DIR/functions/"
        fi
    else
        warn "fish/config.fish missing in repo; generating a minimal one"
        cat > "$FISH_DIR/config.fish" <<'EOF'
# Disable default greeting
set -g fish_greeting ""

# Oh My Posh
fish_add_path $HOME/.local/bin
oh-my-posh init fish --config ~/.config/ohmyposh/theme.omp.json | source
EOF
    fi

    # oh-my-posh lives in ~/.local/bin, which a fresh fish may not have on
    # PATH yet: make sure it is added before the `oh-my-posh init` line.
    if ! grep -q 'fish_add_path.*\.local/bin' "$FISH_DIR/config.fish"; then
        if grep -q '^oh-my-posh init' "$FISH_DIR/config.fish"; then
            sed -i 's|^oh-my-posh init|fish_add_path $HOME/.local/bin\n&|' "$FISH_DIR/config.fish"
            log "added ~/.local/bin to fish PATH in config.fish"
        else
            cat >> "$FISH_DIR/config.fish" <<'EOF'

# Oh My Posh
fish_add_path $HOME/.local/bin
oh-my-posh init fish --config ~/.config/ohmyposh/theme.omp.json | source
EOF
            log "appended Oh My Posh init to config.fish"
        fi
    fi

    if ! command -v oh-my-posh >/dev/null 2>&1 && [[ ! -x $POSH_BIN_DIR/oh-my-posh ]]; then
        warn "oh-my-posh binary not found; the prompt will not render until it is installed"
    fi
}

# --------------------------------------------------------------------------
# 4. Make fish the user's default shell (chsh).
# --------------------------------------------------------------------------

make_fish_default() {
    local fish_bin
    fish_bin=$(command -v fish || true)
    if [[ -z $fish_bin ]]; then
        warn "fish not found; skipping default-shell change (install fish first, e.g. without --no-packages)"
        return 0
    fi

    local target_user=${SUDO_USER:-$USER}
    local current
    current=$(getent passwd "$target_user" | cut -d: -f7)

    if [[ $current == "$fish_bin" ]]; then
        log "default shell is already fish ($fish_bin)"
        return 0
    fi

    # chsh refuses shells that are not listed in /etc/shells.
    if ! grep -qxF "$fish_bin" /etc/shells; then
        log "registering $fish_bin in /etc/shells"
        echo "$fish_bin" | sudo tee -a /etc/shells >/dev/null
    fi

    confirm "Set fish ($fish_bin) as the default shell for $target_user?" || {
        warn "keeping current default shell: $current"
        return 0
    }

    log "setting default shell to fish for $target_user"
    sudo chsh -s "$fish_bin" "$target_user"

    current=$(getent passwd "$target_user" | cut -d: -f7)
    if [[ $current == "$fish_bin" ]]; then
        log "default shell is now fish (applies to new terminal/login sessions)"
    else
        warn "default shell is still $current; run manually: sudo chsh -s $fish_bin $target_user"
    fi
}

# --------------------------------------------------------------------------
# Main
# --------------------------------------------------------------------------

log "mqs4w installer"
log "repo:  $REPO_DIR"
log "shell: $QS_DIR"
log "hypr:  $HYPR_DIR (fragment), $MAIN_HYPR (main)"
log "fish:  $FISH_DIR/config.fish + Oh My Posh theme $POSH_THEME_DIR/theme.omp.json (fish becomes the default shell)"

confirm "Install mqs4w from $REPO_DIR?" || { log "aborted"; exit 0; }

if [[ $SKIP_PACKAGES -eq 1 ]]; then
    log "skipping package installation (--no-packages)"
else
    # Apps first (git, curl, quickshell, awww, fastfetch, btop, fish,
    # oh-my-posh, ...), then the quickshell files.
    install_packages
    install_oh_my_posh
fi

install_shell
install_dunst
install_hypr_fragment
hook_into_main_config
install_kitty
install_fastfetch
install_neovim
install_wallpapers
install_fish_and_posh
make_fish_default

log "done."
log "backups (if any): $BACKUP_DIR"
log "next steps:"
log "  1. reload Hyprland config:  hyprctl reload"
log "  2. (re)start the shell:     qs -p $QS_DIR"
log "  3. log out and back in for the autostart + fish default shell to take over"
log "  4. open a new terminal to get the fish + Oh My Posh prompt"
