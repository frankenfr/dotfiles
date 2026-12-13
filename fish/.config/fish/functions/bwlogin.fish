function bwlogin --description "Log in to Bitwarden EU using API key credentials"
    # Ensure server is set to EU
    bw config server https://vault.bitwarden.eu

    # Check if API key env vars are already set, otherwise prompt
    if not test -n "$BW_CLIENTID"
        read -P "Client ID (from Account Settings > API Key): " -l input_id
        set -xg BW_CLIENTID $input_id
    end

    if not test -n "$BW_CLIENTSECRET"
        read -s -P "Client Secret: " -l input_secret
        set -xg BW_CLIENTSECRET $input_secret
        echo ""
    end
  
    # Log in using API key — uses BW_CLIENTID and BW_CLIENTSECRET automatically
    bw login --apikey

    if test $status -ne 0
        echo "API key login failed. Check your Client ID and Client Secret."
        return 1
    end

    echo "Logged in via API key. Now run: bwunlock"
end
