# Disable default greeting
set -g fish_greeting ""

# Default editor
# set -gx EDITOR nvim
# set -gx VISUAL nvim

# Enable vi keybindings (optional)
# fish_vi_key_bindings

# Aliases
alias ls="eza -lh"
alias ff="clear && fastfetch"
# alias update="sudo pacman -Syu"
# alias cls="clear"S


# starship init fish | source
# Oh My Posh
oh-my-posh init fish --config ~/.config/ohmyposh/theme.omp.json | source