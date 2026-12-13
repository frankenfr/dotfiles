function vk --description 'Vertaal klembord NL <-> EN'
    # Klembord lezen, vertalen, tonen in de terminal en terug op het klembord zetten
    wl-paste | docker exec -i ollama-rocm ollama run vertaler | tee /dev/tty | wl-copy
end
