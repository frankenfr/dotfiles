source /usr/share/cachyos-zsh-config/cachyos-config.zsh
# Citrix Workspace - ICAClient
set -gx ICAROOT ~/ICAClient/linuxx64/# export SSH_AUTH_SOCK=$HOME/.bitwarden-ssh-agent.sock

# Yazi browser integratiop
function y() {
	local tmp cwd; tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
	command yazi "$@" --cwd-file="$tmp"
	IFS= read -r -d '' cwd < "$tmp"
	[ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd" || builtin true
	command rm -f -- "$tmp"
}


# eval "$(zoxide init zsh)"
eval "$(zoxide init --cmd cd zsh)"

# eval starship prompt / fonts
eval "$(starship init zsh)"

# stow (th stands for target-home)
stow() {
  stow -vSt ~ $1  
}

unstow() {
  stow -vDt ~ $1
}
