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


# ──────────────────────────────────────────────────────────────────────
# ripgrep (rg) – handy aliases for everyday searches
# ──────────────────────────────────────────────────────────────────────

# 1. Default “smart” ripgrep – case‑insensitive unless the pattern has caps
alias rg='rg --smart-case -n -w -i'

# 2. Search all files but show file names only (no line numbers)
alias rga='rg --no-line-number'

# 3. Use PCRE2 (full Perl‑compatible regex) syntax
alias rgp='rg --pcre2'

# 4. General‑purpose defaults (hidden files, follow symlinks, smart‑case)
alias rgd='rg --hidden --follow --smart-case'

# 5. Same as rgd, but show line numbers for each match
alias rgs='rgd --line-number'

# 6. Search only tracked/code files in a git repo
#    (rg still respects .gitignore; this just scopes to the repo)
alias rgg='rgd --glob "!{node_modules,target,.venv,dist,build}/*"'

# 7. Search whole repo but ignore binary files (rg already skips many, this is explicit)
alias rgb='rgd --text'

# 8. Fast “find where it’s used” (JS/TS examples – tweak globs to your stack)
alias rguse='rgd --type-add "src:*.{js,jsx,ts,tsx}" --type src'

# 9. Show filenames only (useful for quick triage)
alias rgf='rgd --files-with-matches'

#10. Quick TODO/FIXME/BUG hunt
alias rgt='rgd "(TODO|FIXME|BUG):"'

#11. Force ignore‑case (overrides smart‑case if you really want it)
alias rgi='rg --hidden --follow --ignore-case'

#12. “All files, including git‑ignored ones, but skip binaries”
alias rgal='rg --hidden --follow --no-ignore-vcs --text'

# zoxide initialization for Fish
zoxide init --cmd cd fish | source

### Setting the Starship PROMPT ###
starship init fish | source

# For Citrix application
set -gx ICAROOT ~/ICAClient/linuxx64

