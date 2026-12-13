function bwsync --description "Sync vault from Bitwarden EU server"
    if test -z "$BW_SESSION"
        echo "No active session. Run bwunlock first."
        return 1
    end

    bw sync --session $BW_SESSION
    echo "Vault synced."
end

