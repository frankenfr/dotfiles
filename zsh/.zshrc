
if test -f /usr/share/cachyos-zsh-config/cachyos-config.zsh
    source /usr/share/cachyos-zsh-config/cachyos-config.zsh
else
   test -f /usr/share/cachyos-fish-config/cachyos-config.fish
    source /usr/share/cachyos-fish-config/cachyos-config.fish
end

# org - source /usr/share/cachyos-zsh-config/cachyos-config.zsh
# Citrix Workspace - ICAClient
set -gx ICAROOT ~/ICAClient/linuxx64/# export SSH_AUTH_SOCK=$HOME/.bitwarden-ssh-agent.sock



# eval "$(zoxide init zsh)"
eval "$(zoxide init --cmd cd zsh)"

# eval starship prompt / fonts
eval "$(starship init zsh)"

# stow (th stands for target=home)
stowth() {
  stow -vSt ~ $1
}

unstowth() {
  stow -vDt ~ $1
}
