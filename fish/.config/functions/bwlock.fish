function bwlock --description "Lock Bitwarden vault and clear session key"
    bw lock
    set -e BW_SESSION
    echo "Vault locked and session key cleared."
end

