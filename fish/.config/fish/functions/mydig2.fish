function mydig2
    set -l host $argv[1]
    set -l type $argv[2]
    if not set -q type[1]
        set type A
    end

    if test -z "$host"
        printf "Usage: mydig2 <host> [type]\n"
        return 1
    end

    set -q local_dns; or set -l local_dns 192.168.1.1
    # DNS server selection
    printf "Select DNS server:\n"
    printf "  1) $local_dns  (Local)\n"
    printf "  2) 192.242.2.2   (Custom)\n"
    printf "  3) 9.9.9.9       (Quad9)\n"
    read --prompt-str "Choice [1-3, default 1]: " choice

    switch $choice
        case 2
            set server 192.242.2.2
        case 3
            set server 9.9.9.9
        case '*'
            set server $local_dns
    end

    printf "\nQuerying %s via @%s ...\n\n" "$host" "$server"
    dig @"$server" "$host" "$type"
end
