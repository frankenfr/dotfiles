function bwunlock --description "Unlock Bitwarden vault using OS keyring, export session key"
    if not type -q secret-tool
        echo "secret-tool not found. Install libsecret (sudo pacman -S libsecret) and ensure a keyring (gnome-keyring or kwallet) is running."
        return 1
    end

    set -l pw (secret-tool lookup service bitwarden object master-password)

    if test -z "$pw"
        echo "Could not retrieve master password from keyring."
        echo "Store it first with:"
        echo "  secret-tool store --label=\"Bitwarden Master Password\" service bitwarden object master-password"
        return 1
    end

    # Pass the password to bw via an env var, then immediately unset it
    # so it isn't sitting around any longer than needed.
    set -xg BW_TMP_PW $pw
    set -e pw

    set -xg BW_SESSION (bw unlock --raw --passwordenv BW_TMP_PW)
    set -e BW_TMP_PW

    if test -z "$BW_SESSION"
        echo "Unlock failed. Make sure you are logged in first (bwlogin) and the stored password is correct."
        return 1
    end

    echo "Vault unlocked. Session key exported to BW_SESSION."
end
