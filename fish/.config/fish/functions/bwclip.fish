function bwclip --description "Copy a password to clipboard by item name"
    if test (count $argv) -lt 1
        echo "Usage: bwclip <item name>"
        return 1
    end
    if test -z "$BW_SESSION"
        echo "No active session. Run bwunlock first."
        return 1
    end

    # Wayland: replace xclip line with:  wl-copy
    # X11 (default below):
    bw get password $argv[1] --session $BW_SESSION | xclip -selection clipboard
    echo "Password for '$argv[1]' copied to clipboard."
end

