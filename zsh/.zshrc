# eval "$(zoxide init zsh)"
eval "$(zoxide init --cmd cd zsh)"
# eval starship prompt / fonts
eval "$(starship init zsh)"

# set default editor
export EDITOR="nvim"
export SUDO_EDITOR="$EDITOR"

# alternative zsh configuration CashyOS
# source ~/.cachyos-config.zsh

# Citrix Workspace - ICAClient
export ICAROOT="$HOME/ICAClient/linuxx64"

# Yazi browser integratiop
function y() {
        local tmp cwd; tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
        command yazi "$@" --cwd-file="$tmp"
        IFS= read -r -d '' cwd < "$tmp"
        [ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd" || builtin true
        command rm -f -- "$tmp"
}
