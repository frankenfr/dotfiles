function bwget --description "Get a password by item name"
    if test (count $argv) -lt 1
        echo "Usage: bwget <item name>"
        return 1
    end
    if test -z "$BW_SESSION"
        echo "No active session. Run bwunlock first."
        return 1
    end

    bw get password $argv[1] --session $BW_SESSION
end

