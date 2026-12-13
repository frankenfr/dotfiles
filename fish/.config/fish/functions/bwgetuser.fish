function bwgetuser --description "Get a username by item name"
    if test (count $argv) -lt 1
        echo "Usage: bwgetuser <item name>"
        return 1
    end
    if test -z "$BW_SESSION"
        echo "No active session. Run bwunlock first."
        return 1
    end

    bw get username $argv[1] --session $BW_SESSION
end

