# Tab-completion for tmuxdaily
# Install as ~/.config/fish/completions/tmuxdaily.fish
# Only the first argument is completed: project folders in ~/Projects, or a
# directory path as soon as you type . / ~ or a / (same rule as tmuxdaily itself).
complete -c tmuxdaily -f
complete -c tmuxdaily -n 'test (count (commandline -opc)) -eq 1; and not string match -qr "^[./~]|/" -- (commandline -ct)' \
    -a '(path basename ~/Projects/*/)' -d Project
complete -c tmuxdaily -n 'test (count (commandline -opc)) -eq 1; and string match -qr "^[./~]|/" -- (commandline -ct)' \
    -a '(__fish_complete_directories (commandline -ct))'
