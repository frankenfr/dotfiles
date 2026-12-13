# ============================================================
# Bitwarden EU — Fish Shell Bootstrap
# ============================================================

# Auto-start ssh-agent if not already running
if not set -q SSH_AUTH_SOCK
    eval (ssh-agent -c) > /dev/null
end

# Ensure Bitwarden CLI always points to EU server
bw config server https://vault.bitwarden.eu > /dev/null 2>&1

function load_env_file -d "Load KEY=value pairs from file"
    set -f envfile "$argv[1]"
    if not test -f "$envfile"
        return 1
    end
    while read -l line
        if test -n "$line"
            and not string match -qr '^#' "$line"
            set -l pair (string split -m 1 '=' "$line")
            if test (count $pair) -eq 2
                set -gx $pair[1] $pair[2]
            end
        end
    end < "$envfile"
end

# Load Bitwarden credentials
if test -f ~/.bitwAuthentication
    load_env_file ~/.bitwAuthentication
end
