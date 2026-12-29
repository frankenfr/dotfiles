function mydig2 --description "Check DNS with server selection"
    set -l host $argv[1]
    set -l type $argv[2]
    if not set -q type[1]
        set type A
    end

    if test -z "$host"
        printf "Usage: mydig2 <host> [type]\n"
        return 1
    end

    # Set local_dns and vpn_dns in ~/.config/fish/secrets.fish
    set -q local_dns; or set -l local_dns 192.168.1.1

    # DNS server selection
    printf "Select DNS server:\n"
    printf "  1) $local_dns  (Local)\n"
    if set -q vpn_dns
        printf "  2) $vpn_dns  (VPN)\n"
    else
        printf "  2) not set       (VPN, set vpn_dns first)\n"
    end
    printf "  3) 9.9.9.9       (Quad9)\n"
    read --prompt-str "Choice [1-3, default 1]: " choice

    switch $choice
        case 2
            if not set -q vpn_dns
                printf "vpn_dns is not set\n" >&2
                return 1
            end
            set server $vpn_dns
        case 3
            set server 9.9.9.9
        case '*'
            set server $local_dns
    end

    printf "\nQuerying %s via @%s ...\n\n" "$host" "$server"
    dig @"$server" "$host" "$type"
end
