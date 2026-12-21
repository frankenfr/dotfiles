if test -f /usr/share/cachyos-fish-config/cachyos-config.fish
    source /usr/share/cachyos-fish-config/cachyos-config.fish
end

# overwrite greeting
# potentially disabling fastfetch
function fish_greeting
#    # smth smth
end

# GPG can ask for passphrase
set -gx GPG_TTY (tty)

# CachyOS aliases ps to "ps auxf", which breaks scripts calling ps -o (e.g. done.fish)
functions -e ps
abbr -a psf 'ps auxf'

# in config.fish
test -f ~/.config/fish/secrets.fish; and source ~/.config/fish/secrets.fish

# Better general-purpose defaults
alias rgd 'rg --hidden --follow --smart-case'

# Like rgd, but only show matching lines (less noisy in some cases)
alias rgs 'rgd --line-number'

# Search only tracked/code files in git repo (ignores .gitignore + vendor-y stuff via git)
# (rg still respects .gitignore; this just scopes to the repo)
alias rgg 'rgd --glob "!{node_modules,target,.venv,dist,build}/*"'

# Search whole repo but ignore binary files (rg already skips many, this is explicit)
alias rgb 'rgd --text'

# Fast “find where it’s used” (JS/TS-ish examples; adjust globs as you like)
alias rguse 'rgd --type-add "src:*.{js,jsx,ts,tsx}" --type src'

# Show filenames only (useful for quick triage)
alias rgf 'rgd --files-with-matches'

# Quick TODO/FIXME hunt
alias rgt 'rgd "(TODO|FIXME|BUG):"'

# Case-insensitive search except when the query has uppercase (smart-case already does this)
# (This alias is mostly here if you want *force* ignore-case behavior.)
alias rgi 'rg --hidden --follow --ignore-case'

# If you want “all files including gitignored” but still skip binaries
alias rgal 'rg --hidden --follow --no-ignore-vcs --text'

# zoxide initialization for Fish
zoxide init --cmd cd fish | source

### Setting the Starship PROMPT ###
starship init fish | source

# For Citrix application
set -gx ICAROOT ~/ICAClient/linuxx64

# Tmux startup default shell
#if type -q tmux
#     if not test -n "$TMUX"
#        tmux attach-session -t default; or tmux new-session -s default
#    end
#end
