function bwgetnote --description "Get a secure note by item name"
    if test (count $argv) -lt 1
        echo "Usage: bwgetnote <item name>"
        return 1
    end
    if test -z "$BW_SESSION"
        echo "No active session. Run bwunlock first."
        return 1
    end

    bw get notes $argv[1] --session $BW_SESSION
end

