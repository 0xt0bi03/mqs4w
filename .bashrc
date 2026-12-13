#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return
# Fastfetch greeting

# if [[ $- == *i* ]]; then
#   fastfetch -c ~/.config/fastfetch/minimal.jsonc
# fi

alias ff='clear && fastfetch'
alias ls='eza -h -l --color=auto --icons=auto'
alias grep='grep --icons=auto --color=auto'
PS1='[\u@\h \W]\$ '

#if [[ $- == *i* ]]; then
#  ls
#fi

# eval "$(oh-my-posh init bash --config ~/.config/ohmyposh/theme.omp.json)"

# opencode
# export PATH=/home/tobi/.opencode/bin:$PATH
export PATH=/home/tharunn/.opencode/bin:$PATH
