function ssh-proxy-chrome --description "Start een Chromium-sessie via een SSH SOCKS-proxy"

    # Controleer of er een host-argument is meegegeven

    if test (count $argv) -lt 1

        echo "Fout: Geef een SSH-host mee uit uw ~/.ssh/config"

        echo "Gebruik: ssh-proxy-chrome <host_naam> [optionele_url]"

        return 1

    end

 

    set -l ssh_host $argv[1]

    set -l target_url "about:blank"

 

    # Als er een tweede argument is (een URL), gebruik die dan

    if test (count $argv) -ge 2

        set target_url $argv[2]

    end

 

    echo "🔌 Tunnel opzetten naar $ssh_host..."

   

    # Start de SSH tunnel op de achtergrond (-f -N)

    # De poort (1080) wordt automatisch uit uw ~/.ssh/config gelezen via DynamicForward

    ssh -f -N $ssh_host

   

    # Geef SSH een fractie van een seconde om te binden

    sleep 0.5
 

    echo "🌐 Chromium opstarten via SOCKS5 proxy (Poort 1080)..."

    echo "🔒 Zodra u Chromium sluit, wordt de tunnel automatisch verbroken."

    # Start Chromium en WACHT tot deze wordt afgesloten (geen '&' aan het einde!)

    # --host-resolver-rules dwingt Chromium om ook DNS-aanvragen via de proxy (het andere VLAN) te doen

  # Verberg de Vulkan waarschuwing voor dit specifieke commando

env MESA_VK_IGNORE_CONFORMANCE_WARNING=true chromium \
          --proxy-server="socks5://localhost:1080" \

          --host-resolver-rules="MAP * ~NOTFOUND , EXCLUDE localhost" \

          --user-data-dir="/tmp/chrom_proxy_$ssh_host" \

          $target_url

 

    echo "🛑 Chromium gesloten. Tunnel naar $ssh_host wordt opgeruimd..."

   

    # Zoek het achtergrondproces van deze specifieke SSH-tunnel en sluit hem netjes af

    set -l ssh_pid (ps aux | grep "ssh -f -N $ssh_host" | grep -v grep | awk '{print $2}')

    if test -n "$ssh_pid"

        kill $ssh_pid

        echo "✅ Tunnel succesvol gesloten."

    else

        echo "⚠️ Kon de specifieke SSH-tunnel PID niet vinden. Mogelijk al gesloten."

    end

end
