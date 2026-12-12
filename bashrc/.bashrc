#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
PS1='[\u@\h \W]\$ '

# Additonal 
# don't put duplicate lines or lines starting with space in the history.
# See bash(1) for more options
# HISTCONTROL=ignoreboth

# append to the history file, don't overwrite it
# shopt -s histappend

# for setting history length see HISTSIZE and HISTFILESIZE in bash(1)
# HISTSIZE=1000
# HISTFILESIZE=2000


# [ -f ~/.bash_aliases ] && . ~/.bash_aliases
# [ -f ~/.bash_functions ] && . ~/.bash_functions

# asciinema recording
# $HOME/.config/asciiinema
#
complete -cf sudo

# Bitwarden Secrets
# eval "$(bw completion --shell bash); compdef _bw bw;"
# export SSH_AUTH_SOCK=/home/frankefr/.bitwarden-ssh-agent.sock
#
# function y() {
  local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
  yazi "$@" --cwd-file="$tmp"
  if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
    builtin cd -- "$cwd"
  fi
  rm -f -- "$tmp"
}
